import SwiftUI

// 워치 앱을 담아 설치하기 위한 아이폰 껍데기 앱
@main
struct KuroClaudeHostApp: App {
    var body: some Scene {
        WindowGroup {
            VStack(spacing: 12) {
                Image(systemName: "applewatch")
                    .font(.system(size: 48))
                Text("Claude는 애플워치에서 쓰세요")
                    .font(.headline)
                Text("워치 앱이 안 보이면 아이폰 Watch 앱 → 사용 가능한 앱에서 설치")
                    .font(.footnote)
                    .foregroundStyle(.secondary)
                    .multilineTextAlignment(.center)
            }
            .padding()
        }
    }
}
