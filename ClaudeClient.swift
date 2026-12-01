import Foundation

struct ChatMessage: Identifiable, Equatable {
    let id = UUID()
    let role: String   // "user" | "assistant"
    var text: String
}

enum ClaudeError: LocalizedError {
    case http(Int, String)
    case api(String)
    case badResponse

    var errorDescription: String? {
        switch self {
        case .http(let code, let body): return "HTTP \(code)\n\(body.prefix(200))"
        case .api(let msg): return msg
        case .badResponse: return "응답이 이상해요"
        }
    }
}

/// Anthropic Messages API 스트리밍 클라이언트 (SSE)
struct ClaudeClient {
    let apiKey: String
    let model: String
    var maxTokens = 600
    var endpoint = URL(string: "https://api.anthropic.com/v1/messages")!

    func stream(messages: [ChatMessage], system: String) -> AsyncThrowingStream<String, Error> {
        AsyncThrowingStream { continuation in
            let task = Task {
                do {
                    var req = URLRequest(url: endpoint)
                    req.httpMethod = "POST"
                    req.timeoutInterval = 60
                    req.setValue(apiKey, forHTTPHeaderField: "x-api-key")
                    req.setValue("2023-06-01", forHTTPHeaderField: "anthropic-version")
                    req.setValue("application/json", forHTTPHeaderField: "content-type")

                    let body: [String: Any] = [
                        "model": model,
                        "max_tokens": maxTokens,
                        "stream": true,
                        "system": system,
                        "messages": messages
                            .filter { !$0.text.isEmpty }
                            .map { ["role": $0.role, "content": $0.text] }
                    ]
                    req.httpBody = try JSONSerialization.data(withJSONObject: body)

                    let (bytes, response) = try await URLSession.shared.bytes(for: req)
                    guard let http = response as? HTTPURLResponse else { throw ClaudeError.badResponse }

                    if http.statusCode != 200 {
                        var data = Data()
                        for try await b in bytes { data.append(b) }
                        throw ClaudeError.http(http.statusCode, String(decoding: data, as: UTF8.self))
                    }

                    for try await line in bytes.lines {
                        guard line.hasPrefix("data: ") else { continue }
                        let payload = Data(line.dropFirst(6).utf8)
                        guard let obj = try? JSONSerialization.jsonObject(with: payload) as? [String: Any],
                              let type = obj["type"] as? String else { continue }

                        switch type {
                        case "content_block_delta":
                            if let delta = obj["delta"] as? [String: Any],
                               delta["type"] as? String == "text_delta",
                               let text = delta["text"] as? String {
                                continuation.yield(text)
                            }
                        case "error":
                            let err = obj["error"] as? [String: Any]
                            throw ClaudeError.api(err?["message"] as? String ?? "알 수 없는 오류")
                        case "message_stop":
                            continuation.finish()
                            return
                        default:
                            continue
                        }
                    }
                    continuation.finish()
                } catch {
                    continuation.finish(throwing: error)
                }
            }
            continuation.onTermination = { _ in task.cancel() }
        }
    }
}
