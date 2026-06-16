import SwiftUI

struct AssistantView: View {
    @StateObject private var chatVM = ChatViewModel()

    var body: some View {
        VStack(spacing: 0) {
            // Header
            HStack(spacing: 12) {
                Image(systemName: "message.fill")
                    .foregroundColor(.white)
                    .padding(8)
                    .background(Color.green)
                    .clipShape(Circle())

                VStack(alignment: .leading) {
                    Text("Assistant")
                        .font(.headline)
                    Text("AI Weather Assistant")
                        .font(.caption)
                        .foregroundColor(.secondary)
                }

                Spacer()
            }
            .padding()
            .background(Color(.systemGroupedBackground))

            // Messages
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(spacing: 0) {
                        ForEach(chatVM.messages) { msg in
                            ChatBubble(message: msg.text, isUser: msg.isUser)
                                .id(msg.id)
                        }
                    }
                    .padding(.vertical, 8)
                }
                .onChange(of: chatVM.messages.count) { _ in
                    if let last = chatVM.messages.last {
                        withAnimation(.easeOut(duration: 0.25)) {
                            proxy.scrollTo(last.id, anchor: .bottom)
                        }
                    }
                }
            }

            // Input bar like WhatsApp
            HStack(spacing: 8) {
                TextField("Type a message", text: $chatVM.inputText)
                    .textFieldStyle(PlainTextFieldStyle())
                    .padding(12)
                    .background(Color(.secondarySystemBackground))
                    .cornerRadius(20)

                Button(action: { Task { await chatVM.sendMessage() } }) {
                    Image(systemName: chatVM.isSending ? "hourglass" : "paperplane.fill")
                        .foregroundColor(.white)
                        .padding(12)
                        .background(chatVM.isSending ? Color.gray : Color.green)
                        .clipShape(Circle())
                }
                .disabled(chatVM.inputText.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty || chatVM.isSending)
            }
            .padding(.all, 12)
            .background(Color(.systemBackground))
        }
    }


}

#Preview {
    AssistantView()
}
