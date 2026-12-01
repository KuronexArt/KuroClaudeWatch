# KuroClaudeWatch

애플워치 단독(Watch-only) Claude 채팅 앱. SwiftUI, Anthropic Messages API 스트리밍.

## 설치 (맥 없이)
main에 푸시하면 GitHub Actions가 서명 안 된 IPA를 빌드해서 Releases의 `latest`에 올림.
`KuroClaude-unsigned.ipa`를 받아 Sideloadly 등으로 서명·설치 → 아이폰 Watch 앱에서 워치에 설치.

## 사용
- 처음 실행하면 설정 화면이 뜸 → API 키 입력 (워치 키체인에 저장, 코드/깃엔 안 남음)
- 입력칸을 탭하면 아이폰에 키보드 입력 알림이 떠서 아이폰에서 붙여넣기 가능
- 왼쪽 위 톱니바퀴: 키 변경/삭제, 모델 선택 (Haiku / Sonnet / Opus)
