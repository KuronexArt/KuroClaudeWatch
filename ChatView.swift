import SwiftUI

@main
struct KuroClaudeWatchApp: App {
    var body: some Scene {
        WindowGroup { ChatView() }
    }
}

struct ChatView: View {
    @StateObject private var vm = ChatViewModel()

    var body: some View {
        NavigationStack {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 8) {
                        ForEach(vm.messages) { m in
                            MessageBubble(message: m).id(m.id)
                        }

                        if let e = vm.errorText {
                            Text(e)
                                .font(.footnote)
                                .foregroundStyle(.red)
                        }

                        // 탭하면 받아쓰기 / 스크리블 / 키보드
                        TextField("말하거나 입력", text: $vm.draft)
                            .onSubmit { vm.send() }
                            .disabled(vm.isSending)
                            .id("input")
                    }
                    .padding(.horizontal, 2)
                }
                // 새 메시지가 생기면 그 메시지 머리로 스크롤 (스트리밍 중엔 안 흔들림)
                .onChange(of: vm.messages.count) { _, _ in
                    if let last = vm.messages.last {
                        withAnimation { proxy.scrollTo(last.id, anchor: .top) }
                    }
                }
            }
            .navigationTitle("Claude")
            .onAppear { vm.needsKey = KeychainStore.apiKey == nil }
            .sheet(isPresented: $vm.needsKey) {
                NavigationStack { SettingsView() }
            }
            .toolbar {
                ToolbarItem(placement: .topBarLeading) {
                    NavigationLink { SettingsView() } label: { Image(systemName: "gearshape") }
                }
                ToolbarItem(placement: .topBarTrailing) {
                    Button { vm.reset() } label: { Image(systemName: "trash") }
                        .disabled(vm.messages.isEmpty)
                }
            }
        }
    }
}

struct MessageBubble: View {
    let message: ChatMessage
    private var isUser: Bool { message.role == "user" }

    var body: some View {
        HStack {
            if isUser { Spacer(minLength: 16) }
            Group {
                if message.text.isEmpty {
                    ProgressView()
                } else {
                    Text(message.text)
                        .font(.system(size: 15))
                }
            }
            .padding(8)
            .background(isUser ? Color.purple.opacity(0.45) : Color.gray.opacity(0.25),
                        in: RoundedRectangle(cornerRadius: 12))
            if !isUser { Spacer(minLength: 0) }
        }
    }
}
