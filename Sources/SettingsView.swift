import SwiftUI

enum ClaudeModel: String, CaseIterable, Identifiable {
    case haiku = "claude-haiku-5-5"
    case sonnet = "claude-sonnet-5-5"
    case opus = "claude-opus-5-5"
    var id: String { rawValue }
    var label: String {
        switch self {
        case .haiku: return "Haiku (빠름)"
        case .sonnet: return "Sonnet"
        case .opus: return "Opus (느림)"
        }
    }
}

struct SettingsView: View {
    @Environment(\.dismiss) private var dismiss
    @AppStorage("model") private var model = ClaudeModel.haiku.rawValue
    @State private var keyInput = ""
    @State private var hasKey = KeychainStore.apiKey != nil

    var body: some View {
        Form {
            Section {
                // 탭하면 아이폰에 "Apple Watch 키보드 입력" 알림이 떠서 아이폰에서 붙여넣기 가능
                SecureField(hasKey ? "새 키로 바꾸기" : "sk-ant-…", text: $keyInput)
                Button("저장") {
                    let k = keyInput.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !k.isEmpty else { return }
                    KeychainStore.apiKey = k
                    keyInput = ""
                    hasKey = true
                    dismiss()
                }
                .disabled(keyInput.trimmingCharacters(in: .whitespaces).isEmpty)

                if hasKey {
                    Button("키 삭제", role: .destructive) {
                        KeychainStore.apiKey = nil
                        hasKey = false
                    }
                }
            } header: {
                Text(hasKey ? "API 키 ✓ 저장됨" : "API 키 없음")
            } footer: {
                Text("입력칸을 탭하면 아이폰에서 붙여넣을 수 있어요.")
            }

            Section("모델") {
                Picker("모델", selection: $model) {
                    ForEach(ClaudeModel.allCases) { m in
                        Text(m.label).tag(m.rawValue)
                    }
                }
            }
        }
        .navigationTitle("설정")
    }
}
