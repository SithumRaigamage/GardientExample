import SwiftUI

struct ChatBubble: View {
    let message: String
    let isUser: Bool

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 40) }

            VStack(alignment: isUser ? .trailing : .leading, spacing: 4) {
                Text(message)
                    .padding(12)
                    .foregroundColor(isUser ? .white : .primary)
                    .background(isUser ? Color(.systemGreen) : Color(.secondarySystemBackground))
                    .cornerRadius(18)
                    .fixedSize(horizontal: false, vertical: true)

                Text(relativeTime)
                    .font(.caption2)
                    .foregroundColor(.secondary)
                    .padding(isUser ? .trailing : .leading, 6)
            }

            if !isUser { Spacer(minLength: 40) }
        }
        .padding(.horizontal, 12)
        .padding(.vertical, 4)
    }

    private var relativeTime: String {
        let formatter = RelativeDateTimeFormatter()
        formatter.unitsStyle = .short
        return formatter.localizedString(for: Date(), relativeTo: Date())
    }
}

struct ChatBubble_Previews: PreviewProvider {
    static var previews: some View {
        VStack {
            ChatBubble(message: "Hello, how can I help you today?", isUser: false)
            ChatBubble(message: "What is the weather like in Colombo today?", isUser: true)
        }
        .padding()
        .previewLayout(.sizeThatFits)
    }
}
