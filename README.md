# KuroClaudeWatch

애플워치 단독(Watch-only) Claude 채팅 앱. SwiftUI, Anthropic Messages API 스트리밍.

## 설정
1. Xcode → 새 프로젝트 → watchOS → App (Watch-only), Deployment Target watchOS 10+
2. 자동 생성된 `...App.swift`, `ContentView.swift` 삭제 후 이 저장소의 `.swift` 파일 추가
3. `Secrets.example.swift`를 복사해서 `Secrets.swift`로 이름 바꾸고 API 키 입력 (깃에는 안 올라감)
4. 서명 후 설치

모델은 `ChatViewModel.swift`에서 변경 (기본 `claude-haiku-5-5`).
