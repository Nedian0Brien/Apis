import Foundation

/// 칸반의 열. 열 구성은 아직 정하지 않았고, Paseo의 상태 묶음에서 가져온 가정이다.
enum BoardColumn: String, CaseIterable, Sendable {
    case needsInput = "답을 기다림"
    case working = "일하는 중"
    case attention = "끝남, 아직 안 봄"
    case done = "확인함"
}

/// 도구의 종류. 채팅에서 육각형 안에 그릴 아이콘을 정한다.
enum ToolKind: String, Sendable {
    case git, docker, edit, test, pullRequest, terminal, search, read, undo
}

struct ToolRecord: Identifiable, Sendable {
    let id: String
    let kind: ToolKind
    let command: String
    let result: String
    var added = 0
    var removed = 0
}

/// 턴 안에서 에이전트가 지나온 한 걸음. 메시지이거나 도구 사용이다.
enum Step: Identifiable, Sendable {
    case message(id: String, text: String)
    case tool(ToolRecord)

    var id: String {
        switch self {
        case .message(let id, _): id
        case .tool(let record): record.id
        }
    }
    var tool: ToolRecord? { if case .tool(let record) = self { record } else { nil } }
    var text: String? { if case .message(_, let text) = self { text } else { nil } }
}

/// 예시 데이터를 짧게 쓰기 위한 걸음의 초안. 턴이 번호를 붙여 `Step`으로 바꾼다.
enum Draft: Sendable {
    case say(String)
    case run(ToolKind, String, String)
    case edit(String, Int, Int)
}

struct Turn: Identifiable, Sendable {
    let id: String
    let request: String
    /// 마지막 걸음이 메시지이면 그것이 턴의 답이다.
    let steps: [Step]
    let seconds: Int
    let tokens: Int

    init(id: String, request: String, seconds: Int, tokens: Int, _ drafts: [Draft]) {
        self.id = id
        self.request = request
        self.seconds = seconds
        self.tokens = tokens
        steps = drafts.enumerated().map { index, draft in
            let stepID = "\(id)-\(index)"
            switch draft {
            case .say(let text):
                return .message(id: stepID, text: text)
            case .run(let kind, let command, let result):
                return .tool(ToolRecord(id: stepID, kind: kind, command: command, result: result))
            case .edit(let file, let added, let removed):
                return .tool(ToolRecord(id: stepID, kind: .edit, command: file, result: "+\(added) −\(removed)", added: added, removed: removed))
            }
        }
    }

    /// 턴을 끝내는 답. 채팅에서 항상 보인다.
    var answer: String? { steps.last?.text }
    /// 답까지 간 과정: 사이에 한 말과 쓴 도구. 채팅에서 접히는 부분이다.
    var process: [Step] { answer == nil ? steps : Array(steps.dropLast()) }
    var tools: [ToolRecord] { steps.compactMap(\.tool) }
    /// 쓴 도구의 종류. 처음 쓴 순서대로 한 번씩.
    var kinds: [ToolKind] {
        var seen: [ToolKind] = []
        for tool in tools where !seen.contains(tool.kind) { seen.append(tool.kind) }
        return seen
    }
    var added: Int { tools.reduce(0) { $0 + $1.added } }
    var removed: Int { tools.reduce(0) { $0 + $1.removed } }
    var duration: String { seconds >= 60 ? "\(seconds / 60)분 \(seconds % 60)초" : "\(seconds)초" }
    var tokenCount: String { tokens >= 1000 ? String(format: "%.1fk 토큰", Double(tokens) / 1000) : "\(tokens) 토큰" }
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
               "메이저 버전 업그레이드 승인 대기",
               "결제 모듈의 의존성을 최신으로 올려 줘.",
               "결제 라이브러리의 다음 메이저 버전에 호환되지 않는 변경이 있습니다. 환불 API의 응답 형식이 바뀌어 코드 세 곳을 고쳐야 합니다. 메이저 버전까지 올릴지, 지금 버전의 최신 패치까지만 올릴지 정해 주세요.",
               [(.search, "npm outdated", "오래된 패키지 6개"), (.read, "CHANGELOG.md", "호환되지 않는 변경 2건")]),
        single("deploy-perm", "배포 스크립트 실행", "infra", .needsInput, .needsInput,
               "프로덕션 배포 명령의 실행 허가 대기",
               "스테이징에서 확인했으니 프로덕션에 배포해 줘.",
               "스테이징 배포와 확인을 마쳤습니다. 프로덕션 배포 명령을 실행하려면 허가가 필요합니다. 실행할 명령은 deploy.sh production이고, 되돌릴 때는 직전 릴리스 태그로 다시 배포합니다.",
               [(.terminal, "deploy.sh staging", "배포 완료"), (.test, "smoke-test.sh", "8개 통과")]),
        single("migration", "마이그레이션 스크립트", "server", .failed, .needsInput,
               "컬럼 이름 불일치로 3단계에서 중단",
               "사용자 테이블 마이그레이션을 돌려 줘.",
               "마이그레이션의 3단계에서 멈췄습니다. 스크립트는 nickname 컬럼을 찾는데 실제 테이블에는 display_name으로 있습니다. 앞의 두 단계는 되돌렸고 데이터는 그대로입니다.",
               [(.terminal, "migrate.py --step 3", "실패: 컬럼 없음"), (.undo, "migrate.py --rollback", "2단계 되돌림")]),
        Ticket(
            id: "summary-api", title: "요약 API 500 오류 수정", repo: "server", state: .executing, column: .working,
            lastLine: "PR 생성 후 CI 대기",
            turns: [
                // 세 턴의 걸음과 수치는 design 레포 `works/2026-11-apis-logo/chat-fold.html`의 예시와 같다.
                Turn(id: "t1", request: "서버에서 요약 API가 500 오류를 내. 고쳐 줘.",
                     seconds: 102, tokens: 18_200, [
                        .say("요약 API의 코드를 살펴보겠습니다."),
                        .run(.git, "git status", "작업 트리 깨끗함"),
                        .run(.docker, "docker compose up -d", "컨테이너 2개 실행"),
                        .say("본문이 비어 있는 글을 요약할 때 예외가 납니다. 빈 본문을 먼저 걸러 내도록 고치겠습니다."),
                        .edit("summary.py", 9, 2),
                        .run(.test, "pytest tests/test_summary.py", "14개 통과"),
                        .say("빈 본문은 요약을 건너뛰고 빈 결과를 돌려주게 했습니다. 테스트 14개가 통과했습니다."),
                     ]),
                Turn(id: "t2", request: "공백만 있는 본문도 같이 처리해 줘.",
                     seconds: 41, tokens: 6_900, [
                        .say("본문의 앞뒤 공백을 걷어 낸 뒤에 비었는지 검사하도록 바꾸겠습니다."),
                        .edit("summary.py", 3, 1),
                        .run(.test, "pytest tests/test_summary.py", "16개 통과"),
                        .say("공백과 줄바꿈만 있는 글, 탭만 있는 글 두 경우를 테스트에 더했고 16개가 모두 통과했습니다. 요약 길이를 구하는 계산은 건드리지 않았습니다."),
                     ]),
                Turn(id: "t3", request: "PR 올려 줘.",
                     seconds: 28, tokens: 5_300, [
                        .say("브랜치를 올리고 PR을 열겠습니다."),
                        .run(.git, "git push -u origin fix/empty-summary", "브랜치 올림"),
                        .run(.pullRequest, "gh pr create", "PR 열림"),
                        .say("fix/empty-summary 브랜치를 푸시하고 PR을 열었습니다. 본문에는 원인, 바꾼 내용, 확인 방법을 적었습니다. CI의 린트와 테스트가 실행되고 있고, 끝나면 결과를 알려 드리겠습니다."),
                     ]),
            ]),
        single("onboarding-copy", "온보딩 화면 문구 정리", "app", .generating, .working,
               "세 번째 화면 문구 작성 중",
               "온보딩 세 화면의 문구를 짧게 다듬어 줘.",
               "첫 화면과 둘째 화면의 문구를 한 문장씩으로 줄였습니다. 지금은 셋째 화면의 권한 안내 문구를 쓰고 있습니다. 버튼 이름은 누르면 일어나는 일로 통일했습니다.",
               [(.edit, "Onboarding.strings", "+6 −11")]),
        single("search-index", "검색 색인 다시 만들기", "search", .preparing, .working,
               "이전 세션 복원 중",
               "검색 색인을 새 형식으로 다시 만들어 줘.",
               "이전 세션의 작업 내용을 불러오고 있습니다. 색인 형식 변환 스크립트는 지난번에 만들어 두었고, 이번에는 전체 문서에 실행할 차례입니다.",
               []),
        single("session-expiry", "로그인 세션 만료 버그", "web", .attention, .attention,
               "토큰 갱신 순서 수정. 테스트 통과",
               "로그인한 지 한 시간이 지나면 튕기는 버그를 고쳐 줘.",
               "접근 토큰이 만료된 뒤에 갱신을 요청해서 그 사이의 요청이 실패하고 있었습니다. 만료 5분 전에 미리 갱신하도록 순서를 바꿨고, 갱신 중에 들어온 요청은 끝날 때까지 기다리게 했습니다. 관련 테스트 9개가 통과했습니다.",
               [(.edit, "auth/session.ts", "+24 −8"), (.test, "vitest auth", "9개 통과")]),
        single("readme-install", "README 설치 안내", "docs", .attention, .attention,
               "설치 절차 재작성",
               "README의 설치 안내가 오래됐어. 지금 절차로 고쳐 줘.",
               "설치 절차를 지금의 스크립트에 맞춰 다시 썼습니다. 필요한 런타임 버전을 맨 위에 적고, 단계마다 실행할 명령을 하나씩만 두었습니다. 더 쓰지 않는 수동 설정 절은 지웠습니다.",
               [(.edit, "README.md", "+31 −47")]),
        single("ci-cache", "CI 캐시 설정", "infra", .done, .done,
               "캐시 키 수정으로 빌드 시간 단축",
               "CI가 매번 의존성을 처음부터 받아. 캐시를 고쳐 줘.",
               "캐시 키에 잠금 파일의 해시가 빠져 있어 캐시가 매번 빗나갔습니다. 키를 고친 뒤 빌드 시간이 9분에서 4분으로 줄었습니다.",
               [(.edit, ".github/workflows/ci.yml", "+4 −2")]),
        single("image-compress", "이미지 압축 스크립트", "tools", .done, .done,
               "폴더 단위 입력 옵션 추가",
               "이미지 압축 스크립트가 폴더도 받게 해 줘.",
               "폴더를 주면 그 안의 이미지를 모두 처리하도록 옵션을 더했습니다. 이미 압축한 파일은 건너뜁니다.",
               [(.edit, "compress.py", "+18 −3")]),
    ]

    private static func single(
        _ id: String, _ title: String, _ repo: String, _ state: MarkState, _ column: BoardColumn,
        _ lastLine: String, _ request: String, _ detail: String, _ tools: [(ToolKind, String, String)]
    ) -> Ticket {
        var drafts: [Draft] = tools.map { tool in
            guard tool.0 == .edit else { return .run(tool.0, tool.1, tool.2) }
            // "+6 −11" 같은 결과에서 줄 수를 읽는다.
            let numbers = tool.2.split(separator: " ").map { Int($0.dropFirst()) ?? 0 }
            return .edit(tool.1, numbers.first ?? 0, numbers.count > 1 ? numbers[1] : 0)
        }
        drafts.append(.say(detail))
        let seconds = 20 + tools.count * 17 + detail.count / 6
        let turn = Turn(
            id: "\(id)-turn", request: request,
            seconds: seconds, tokens: 2_400 + detail.count * 31, drafts
        )
        return Ticket(id: id, title: title, repo: repo, state: state, column: column, lastLine: lastLine, turns: [turn])
    }
}
