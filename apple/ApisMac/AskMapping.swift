import ApisProtocol
import ApisSync
import Foundation

/// 데몬의 허가 요청(실행 허가, 계획 승인, 결정 요청)을 받침의 물음으로 바꾸고, 받침에서 고른 답을 데몬에 보낸다.
/// Mac(`LiveLink`)과 iPhone·iPad가 함께 쓴다.
enum AskMapping {
    struct Question { let header: String; let spec: AskSpec }

    static let alwaysLabel = "이런 작업은 늘 허락"

    static func questions(for p: PermissionRequest, cwd: String) -> [Question] {
        var questions: [Question] = []
        if p.kind == "question", let qs = p.input?["questions"]?.arrayValue {
            for q in qs {
                guard let text = q["question"]?.stringValue else { continue }
                let header = q["header"]?.stringValue ?? text
                let opts = (q["options"]?.arrayValue ?? []).map { ($0["label"]?.stringValue ?? "", $0["description"]?.stringValue ?? "") }
                questions.append(Question(header: header, spec: AskSpec(kind: "pick", question: text, options: opts, multi: q["multiSelect"]?.boolValue ?? false)))
            }
        }
        guard questions.isEmpty else { return questions }
        var code = p.description ?? ""
        var question = "이 작업을 해도 될까요?"
        switch p.detail {
        case .shell(let d)?: code = d.command; question = "이 명령을 실행해도 될까요?"
        case .read(let d)?: code = TimelineMapper.relative(d.filePath, cwd: cwd); question = "이 파일을 읽어도 될까요?"
        case .edit(let d)?: code = TimelineMapper.relative(d.filePath, cwd: cwd); question = "이 파일을 고쳐도 될까요?"
        case .write(let d)?: code = TimelineMapper.relative(d.filePath, cwd: cwd); question = "이 파일을 써도 될까요?"
        case .fetch(let d)?: code = d.url; question = "이 주소를 열어도 될까요?"
        case .plan(let d)?: code = TimelineMapper.firstLine(d.text, limit: 200); question = "이 계획대로 진행할까요?"
        default:
            if code.isEmpty { code = p.title ?? p.name }
        }
        if p.kind == "plan" { question = "이 계획대로 진행할까요?" }
        let always = (p.actions ?? []).first { $0.behavior == "allow" && $0.id != (p.actions ?? []).first(where: { $0.behavior == "allow" })?.id }?.label
        return [Question(header: "", spec: AskSpec(kind: "perm", question: question, place: TimelineMapper.relative(cwd, cwd: ""),
                                                    code: TimelineMapper.firstLine(code, limit: 200), always: always.map { _ in alwaysLabel } ?? ""))]
    }

    /// 받침에서 고른 답을 데몬에 보낸다. 결정 요청이면 모은 답(`collected`: 물음의 header → 고른 것)을 한 번에 보낸다.
    @MainActor
    static func respond(store: AgentStore, agent: String, request: PermissionRequest, collected: [String: String], label: String, typed: String) async throws {
        if request.kind == "question" {
            var input = request.input ?? [:]
            input["answers"] = .object(collected.mapValues { .string($0) })
            try await store.answer(agent, request: request, allow: true, updatedInput: input)
        } else if label == "허락" {
            // 계획 승인은 데몬이 준 선택지(implement)로, 도구 허가는 그냥 허락
            let first = (request.actions ?? []).first { $0.behavior == "allow" }
            try await store.answer(agent, request: request, allow: true, actionId: first?.id)
        } else if label == alwaysLabel || label == "이런 명령은 늘 허락" {
            // 늘 허락: 데몬이 준 권한 제안(suggestions)을 그대로 돌려준다(Claude Code의 「다시 묻지 않기」)
            try await store.answer(agent, request: request, allow: true, updatedPermissions: request.suggestions)
        } else {
            // 「거절」이나 받침에 적은 글: 거절하고 적은 글을 이유로 보낸다
            let reason = typed.isEmpty ? (label == "거절" ? nil : label) : typed
            let deny = (request.actions ?? []).first { $0.behavior == "deny" }
            try await store.answer(agent, request: request, allow: false, actionId: deny?.id, message: reason ?? "사용자가 거절했다")
        }
    }
}

extension TimelineMapper {
    /// 사이드바·칸반·폰 목록의 티켓 한 줄. 결정 요청은 질문을, 허가는 「… 허가 대기」를, 아니면 하는 일이나 마지막 답을 보인다.
    static func ticketLine(_ a: AgentStore.Agent, permission p: PermissionRequest?, turns: [Turn]) -> String {
        if let p {
            if p.kind == "question", let q = p.input?["questions"]?.arrayValue?.first?["question"]?.stringValue { return firstLine(q) }
            if p.kind == "plan" { return "계획 승인 대기" }
            return (p.title ?? p.name) + " 허가 대기"
        }
        if let err = a.snapshot.lastError, a.snapshot.status == "error" { return err }
        guard let last = turns.last else { return a.snapshot.status == "running" ? "시작하는 중" : "" }
        if !last.done, let tool = last.tools.last { return tool.name + " " + tool.target }
        if let answer = last.answer { return firstLine(answer) }
        if let said = last.steps.last?.said { return firstLine(said) }
        return firstLine(last.request)
    }
}
