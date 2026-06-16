import Foundation
import SwiftUI
import Combine

@MainActor
class ChatViewModel: ObservableObject {
    @Published var inputText: String = ""
    @Published var messages: [AssistantMessage] = [
        AssistantMessage(text: "Hi! Ask me about the weather in any city.", isUser: false)
    ]
    @Published var isSending: Bool = false

    func sendMessage() async {
        let trimmed = inputText.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !trimmed.isEmpty else { return }

        // Add user message
        let userMsg = AssistantMessage(text: trimmed, isUser: true)
        messages.append(userMsg)
        inputText = ""
        isSending = true

        do {
            let res = try await AssistantService.shared.createSession(prompt: trimmed)
            let assistantText = res.answer
            let assistantMsg = AssistantMessage(text: assistantText, isUser: false)
            messages.append(assistantMsg)
        } catch {
            let errMsg = AssistantMessage(text: "Failed to get response: \(error.localizedDescription)", isUser: false)
            messages.append(errMsg)
        }

        isSending = false
    }
}
