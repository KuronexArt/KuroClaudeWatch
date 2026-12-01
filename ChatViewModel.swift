import Foundation
import WatchKit

@MainActor
final class ChatViewModel: ObservableObject {
    @Published var messages: [ChatMessage] = []
    @Published var draft = ""
    @Published var isSending = false
    @Published var errorText: String?

    // 워치는 속도가 중요해서 Haiku 기본. 필요하면 "claude-sonnet-5-5"로.
    private let client = ClaudeClient(apiKey: Secrets.anthropicAPIKey,
                                      model: "claude-haiku-5-5")

    private let systemPrompt = """
    너는 애플워치 작은 화면에서 읽히는 비서야. 한국어로 2~4문장 이내로 짧게 답해. \
    마크다운, 표, 코드블록은 쓰지 마. 핵심부터 말해.
    """

    private var currentTask: Task<Void, Never>?

    func send() {
        let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
        guard !text.isEmpty, !isSending else { return }

        draft = ""
        errorText = nil
        let userMsg = ChatMessage(role: "user", text: text)
        messages.append(userMsg)
        let history = messages
        let reply = ChatMessage(role: "assistant", text: "")
        messages.append(reply)
        isSending = true

        currentTask = Task {
            defer { isSending = false }
            do {
                for try await chunk in client.stream(messages: history, system: systemPrompt) {
                    if let i = messages.firstIndex(where: { $0.id == reply.id }) {
                        messages[i].text += chunk
                    }
                }
                WKInterfaceDevice.current().play(.success)
            } catch is CancellationError {
                // 사용자가 지움
            } catch {
                // 답이 하나도 안 왔으면 이번 턴을 되돌리고 입력을 다시 채워줌
                if let i = messages.firstIndex(where: { $0.id == reply.id }), messages[i].text.isEmpty {
                    messages.removeAll { $0.id == reply.id || $0.id == userMsg.id }
                    draft = text
                }
                errorText = error.localizedDescription
                WKInterfaceDevice.current().play(.failure)
            }
        }
    }

    func reset() {
        currentTask?.cancel()
        messages.removeAll()
        errorText = nil
        draft = ""
    }
}
