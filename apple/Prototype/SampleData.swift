import Foundation

/// 칸반의 열. 열 구성은 아직 정하지 않았고, Paseo의 상태 묶음에서 가져온 가정이다.
enum BoardColumn: String, CaseIterable, Sendable {
    case needsInput = "답을 기다림"
    case working = "일하는 중"
    case attention = "끝남, 아직 안 봄"
    case done = "확인함"
}

struct ToolRecord: Identifiable, Sendable {
    let id: String
    let symbol: String
    let command: String
    let result: String
}

struct Turn: Identifiable, Sendable {
    let id: String
    let request: String
    let summary: String
    let detail: String
    let tools: [ToolRecord]
}

struct Ticket: Identifiable, Sendable {
    let id: String
    let title: String
    let repo: String
    let state: MarkState
    let column: BoardColumn
    let lastLine: String
    let turns: [Turn]
}

/// 전부 예시 데이터다. 실제 데몬이나 채팅과 이어져 있지 않다.
enum SampleData {
    static let tickets: [Ticket] = [
        single("billing-deps", "결제 모듈 의존성 올리기", "billing", .needsInput, .needsInput,
               "메이저 버전을 올려도 되는지 묻는 중",
               "결제 모듈의 의존성을 최신으로 올려 줘.",
               "결제 라이브러리의 다음 메이저 버전에 호환되지 않는 변경이 있습니다. 환불 API의 응답 형식이 바뀌어 코드 세 곳을 고쳐야 합니다. 메이저 버전까지 올릴지, 지금 버전의 최신 패치까지만 올릴지 정해 주세요.",
               [("magnifyingglass", "npm outdated", "오래된 패키지 6개"), ("doc.text", "CHANGELOG.md", "호환되지 않는 변경 2건")]),
        single("deploy-perm", "배포 스크립트 실행", "infra", .needsInput, .needsInput,
               "프로덕션 배포 명령의 실행 허가를 기다림",
               "스테이징에서 확인했으니 프로덕션에 배포해 줘.",
               "스테이징 배포와 확인을 마쳤습니다. 프로덕션 배포 명령을 실행하려면 허가가 필요합니다. 실행할 명령은 deploy.sh production이고, 되돌릴 때는 직전 릴리스 태그로 다시 배포합니다.",
               [("terminal", "deploy.sh staging", "배포 완료"), ("checkmark", "smoke-test.sh", "8개 통과")]),
        single("migration", "마이그레이션 스크립트", "server", .failed, .needsInput,
               "컬럼 이름이 달라 3단계에서 멈춤",
               "사용자 테이블 마이그레이션을 돌려 줘.",
               "마이그레이션의 3단계에서 멈췄습니다. 스크립트는 nickname 컬럼을 찾는데 실제 테이블에는 display_name으로 있습니다. 앞의 두 단계는 되돌렸고 데이터는 그대로입니다.",
               [("terminal", "migrate.py --step 3", "실패: 컬럼 없음"), ("arrow.uturn.backward", "migrate.py --rollback", "2단계 되돌림")]),
        Ticket(
            id: "summary-api", title: "요약 API 500 오류 수정", repo: "server", state: .executing, column: .working,
            lastLine: "PR을 열고 CI를 기다리는 중",
            turns: [
                Turn(id: "t1", request: "서버에서 요약 API가 500 오류를 내. 고쳐 줘.",
                     summary: "빈 본문을 요약할 때 나는 예외를 찾아 고쳤다. 테스트 14개 통과.",
                     detail: "요약 API의 코드를 살펴봤습니다. 본문이 비어 있는 글을 요약하면 토큰 수가 0이 되고, 길이를 나누는 계산에서 예외가 났습니다. 빈 본문은 요약을 건너뛰고 빈 결과를 돌려주게 고쳤습니다. 같은 경우를 확인하는 테스트를 하나 더했고, 테스트 14개가 모두 통과했습니다.",
                     tools: [
                        ToolRecord(id: "t1a", symbol: "arrow.triangle.branch", command: "git status", result: "작업 트리 깨끗함"),
                        ToolRecord(id: "t1b", symbol: "shippingbox", command: "docker compose up -d", result: "컨테이너 2개 실행"),
                        ToolRecord(id: "t1c", symbol: "pencil", command: "summary.py", result: "+9 −2"),
                        ToolRecord(id: "t1d", symbol: "checkmark", command: "pytest tests/test_summary.py", result: "14개 통과"),
                     ]),
                Turn(id: "t2", request: "공백만 있는 본문도 같이 처리해 줘.",
                     summary: "공백만 있는 본문도 빈 본문으로 다루게 했다. 테스트 2개 추가.",
                     detail: "본문의 앞뒤 공백을 걷어 낸 뒤에 비었는지 검사하도록 바꿨습니다. 공백과 줄바꿈만 있는 글, 탭만 있는 글 두 경우를 테스트에 더했고 16개가 모두 통과했습니다. 요약 길이를 구하는 계산은 건드리지 않았습니다.",
                     tools: [
                        ToolRecord(id: "t2a", symbol: "pencil", command: "summary.py", result: "+3 −1"),
                        ToolRecord(id: "t2b", symbol: "checkmark", command: "pytest tests/test_summary.py", result: "16개 통과"),
                     ]),
                Turn(id: "t3", request: "PR 올려 줘.",
                     summary: "브랜치를 푸시하고 PR을 열었다. CI가 실행되는 중.",
                     detail: "fix/empty-summary 브랜치를 푸시하고 PR을 열었습니다. 본문에는 원인, 바꾼 내용, 확인 방법을 적었습니다. CI의 린트와 테스트가 실행되고 있고, 끝나면 결과를 알려 드리겠습니다.",
                     tools: [
                        ToolRecord(id: "t3a", symbol: "arrow.triangle.branch", command: "git push -u origin fix/empty-summary", result: "브랜치 올림"),
                        ToolRecord(id: "t3b", symbol: "arrow.triangle.pull", command: "gh pr create", result: "PR 열림"),
                     ]),
            ]),
        single("onboarding-copy", "온보딩 화면 문구 정리", "app", .generating, .working,
               "세 번째 화면의 문구를 쓰는 중",
               "온보딩 세 화면의 문구를 짧게 다듬어 줘.",
               "첫 화면과 둘째 화면의 문구를 한 문장씩으로 줄였습니다. 지금은 셋째 화면의 권한 안내 문구를 쓰고 있습니다. 버튼 이름은 누르면 일어나는 일로 통일했습니다.",
               [("pencil", "Onboarding.strings", "+6 −11")]),
        single("search-index", "검색 색인 다시 만들기", "search", .preparing, .working,
               "세션을 불러오는 중",
               "검색 색인을 새 형식으로 다시 만들어 줘.",
               "이전 세션의 작업 내용을 불러오고 있습니다. 색인 형식 변환 스크립트는 지난번에 만들어 두었고, 이번에는 전체 문서에 실행할 차례입니다.",
               []),
        single("session-expiry", "로그인 세션 만료 버그", "web", .attention, .attention,
               "토큰을 갱신하는 순서를 고쳤다. 테스트 통과",
               "로그인한 지 한 시간이 지나면 튕기는 버그를 고쳐 줘.",
               "접근 토큰이 만료된 뒤에 갱신을 요청해서 그 사이의 요청이 실패하고 있었습니다. 만료 5분 전에 미리 갱신하도록 순서를 바꿨고, 갱신 중에 들어온 요청은 끝날 때까지 기다리게 했습니다. 관련 테스트 9개가 통과했습니다.",
               [("pencil", "auth/session.ts", "+24 −8"), ("checkmark", "vitest auth", "9개 통과")]),
        single("readme-install", "README 설치 안내", "docs", .attention, .attention,
               "설치 절차를 다시 썼다",
               "README의 설치 안내가 오래됐어. 지금 절차로 고쳐 줘.",
               "설치 절차를 지금의 스크립트에 맞춰 다시 썼습니다. 필요한 런타임 버전을 맨 위에 적고, 단계마다 실행할 명령을 하나씩만 두었습니다. 더 쓰지 않는 수동 설정 절은 지웠습니다.",
               [("pencil", "README.md", "+31 −47")]),
        single("ci-cache", "CI 캐시 설정", "infra", .done, .done,
               "캐시 키를 고쳐 빌드 시간이 줄었다",
               "CI가 매번 의존성을 처음부터 받아. 캐시를 고쳐 줘.",
               "캐시 키에 잠금 파일의 해시가 빠져 있어 캐시가 매번 빗나갔습니다. 키를 고친 뒤 빌드 시간이 9분에서 4분으로 줄었습니다.",
               [("pencil", ".github/workflows/ci.yml", "+4 −2")]),
        single("image-compress", "이미지 압축 스크립트", "tools", .done, .done,
               "폴더를 통째로 받는 옵션을 더했다",
               "이미지 압축 스크립트가 폴더도 받게 해 줘.",
               "폴더를 주면 그 안의 이미지를 모두 처리하도록 옵션을 더했습니다. 이미 압축한 파일은 건너뜁니다.",
               [("pencil", "compress.py", "+18 −3")]),
    ]

    private static func single(
        _ id: String, _ title: String, _ repo: String, _ state: MarkState, _ column: BoardColumn,
        _ lastLine: String, _ request: String, _ detail: String, _ tools: [(String, String, String)]
    ) -> Ticket {
        let records = tools.enumerated().map { index, tool in
            ToolRecord(id: "\(id)-\(index)", symbol: tool.0, command: tool.1, result: tool.2)
        }
        let turn = Turn(id: "\(id)-turn", request: request, summary: lastLine + ".", detail: detail, tools: records)
        return Ticket(id: id, title: title, repo: repo, state: state, column: column, lastLine: lastLine, turns: [turn])
    }
}
