// ⚠️ 이 파일은 깃에 올리지 말 것 (.gitignore에 Secrets.swift 추가)
// 키가 앱 바이너리에 그대로 들어가니까 개인 사이드로딩 전용.
// console.anthropic.com 에서 이 앱 전용 키를 따로 만들고 월 사용 한도를 걸어두세요.
enum Secrets {
    static let anthropicAPIKey = "sk-ant-여기에_키"
}
