import Foundation

// Lightweight JSON value enum to decode arbitrary nested JSON returned by the assistant
enum JSONValue: Codable {
    case string(String)
    case number(Double)
    case object([String: JSONValue])
    case array([JSONValue])
    case bool(Bool)
    case null

    init(from decoder: Decoder) throws {
        let container = try decoder.singleValueContainer()
        if container.decodeNil() {
            self = .null
            return
        }
        if let b = try? container.decode(Bool.self) {
            self = .bool(b); return
        }
        if let n = try? container.decode(Double.self) {
            self = .number(n); return
        }
        if let s = try? container.decode(String.self) {
            self = .string(s); return
        }
        if let arr = try? container.decode([JSONValue].self) {
            self = .array(arr); return
        }
        if let obj = try? container.decode([String: JSONValue].self) {
            self = .object(obj); return
        }
        throw DecodingError.dataCorruptedError(in: container, debugDescription: "Cannot decode JSONValue")
    }

    func encode(to encoder: Encoder) throws {
        var container = encoder.singleValueContainer()
        switch self {
        case .string(let s): try container.encode(s)
        case .number(let n): try container.encode(n)
        case .bool(let b): try container.encode(b)
        case .array(let a): try container.encode(a)
        case .object(let o): try container.encode(o)
        case .null: try container.encodeNil()
        }
    }

    // Pretty print helper
    func prettyPrinted(indent: String = "") -> String {
        switch self {
        case .string(let s): return "\"\(s)\""
        case .number(let n): return "\(n)"
        case .bool(let b): return "\(b)"
        case .null: return "null"
        case .array(let arr):
            let items = arr.map { $0.prettyPrinted(indent: indent + "  ") }
            return "[\n\(items.map { indent + "  " + $0 }.joined(separator: ",\n"))\n\(indent)]"
        case .object(let obj):
            let items = obj.map { key, val in
                "\(indent)  \"\(key)\": \(val.prettyPrinted(indent: indent + "  "))"
            }
            return "{\n\(items.joined(separator: ",\n"))\n\(indent)}"
        }
    }
}

struct AssistantResponse: Codable {
    let answer: String
    let data: [String: JSONValue]?
    let session_id: String?
}

final class AssistantService {
    static let shared = AssistantService()

    // REPLACE WITH YOUR REAL API KEY or reuse the same key as WeatherService
    private let apiKey = "33b3a20109c445db17309148be1e9012"
    private let baseURL = "https://api.openweathermap.org/assistant/session"

    private init() {}

    func createSession(prompt: String) async throws -> AssistantResponse {
        guard let url = URL(string: baseURL) else {
            throw URLError(.badURL)
        }

        var request = URLRequest(url: url)
        request.httpMethod = "POST"
        request.setValue("application/json", forHTTPHeaderField: "Content-Type")
        request.setValue(apiKey, forHTTPHeaderField: "X-Api-Key")

        let body = ["prompt": prompt]
        request.httpBody = try JSONEncoder().encode(body)

        let (data, response): (Data, URLResponse)
        do {
            (data, response) = try await URLSession.shared.data(for: request)
        } catch {
            throw error
        }

        guard let http = response as? HTTPURLResponse else {
            throw URLError(.badServerResponse)
        }
        guard (200...299).contains(http.statusCode) else {
            // try to decode message for debugging
            let str = String(data: data, encoding: .utf8) ?? ""
            throw NSError(domain: "AssistantService", code: http.statusCode, userInfo: [NSLocalizedDescriptionKey: str])
        }

        do {
            let decoded = try JSONDecoder().decode(AssistantResponse.self, from: data)
            return decoded
        } catch {
            // Attempt fallback parse via JSONSerialization for debugging
            throw error
        }
    }
}
