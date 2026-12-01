# KuroClaudeWatch

애플워치 단독(Watch-only) Claude 채팅 앱. SwiftUI, Anthropic Messages API 스트리밍.

## 설치
1. Xcode → 새 프로젝트 → watchOS → App (Watch-only), Deployment Target watchOS 10+
2. 자동 생성된 `...App.swift`, `ContentView.swift` 삭제 후 이 저장소의 `.swift` 파일 전부 추가
3. 서명 후 설치

## 사용
- 처음 실행하면 설정 화면이 뜸 → API 키 입력 (워치 키체인에 저장, 코드/깃엔 안 남음)
- 입력칸을 탭하면 아이폰에 키보드 입력 알림이 떠서 아이폰에서 붙여넣기 가능
- 왼쪽 위 톱니바퀴: 키 변경/삭제, 모델 선택 (Haiku / Sonnet / Opus)
