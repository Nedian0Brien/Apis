import ApisSync
import Foundation

/// 커진 마크와 설정에서 고르는 값(프로바이더, 모델, 생각 깊이, 권한, 속도).
/// - 고를 수 있는 것은 프로바이더마다 다르다: 데몬의 공급자 목록(모델, 모델마다의 생각 깊이, 권한 모드)에서 받는다.
/// - 대화 화면에서 연 티켓이 있으면 그 티켓의 실제 값을 보이고 바꾼다. 칸반에서는 새 티켓의 값을 보이고 바꾼다.
extension ZoomModel {
    struct Option: Equatable {
        let label: String
        let id: String
    }

    static let providerIds = ["Claude Code": "claude", "Codex": "codex", "OpenCode": "opencode"]
    static func providerLabel(_ id: String) -> String { ["claude": "Claude Code", "codex": "Codex", "opencode": "OpenCode"][id] ?? id }

    /// 권한 모드의 우리말 이름(모르는 모드는 데몬의 이름을 쓴다)
    static let modeNames = ["default": "매번 묻기", "acceptEdits": "고칠 때 묻지 않음", "plan": "계획만", "bypassPermissions": "묻지 않음",
                            "auto": "필요할 때 묻기", "auto-review": "자동 검토", "full-access": "묻지 않음", "build": "만들기"]
    /// 생각 깊이의 우리말 이름
    static let effortNames = ["none": "끔", "off": "끔", "minimal": "최소", "low": "낮음", "medium": "보통", "high": "높음", "xhigh": "아주 높음", "max": "최대", "ultra": "울트라"]
    /// 데몬이 아직 답하지 않았을 때 Codex의 권한(데몬의 CODEX_MODES와 같다)
    static let codexModes = [Option(label: "필요할 때 묻기", id: "auto"), Option(label: "자동 검토", id: "auto-review"), Option(label: "묻지 않음", id: "full-access")]

    /// 지금 고르는 대상 티켓: 대화 화면에서 연 티켓. 칸반이면 nil(새 티켓의 값)
    var pickTicket: AgentStore.Agent? {
        guard zoom >= 0.5, !ticketID.isEmpty else { return nil }
        return live.store.agents[ticketID]
    }

    /// 고르는 대상의 프로바이더 id
    var pickProvider: String {
        if let t = pickTicket { return t.snapshot.provider }
        return Self.providerIds[setting("provider")] ?? "claude"
    }

    /// 고를 수 있는 것
    func options(_ key: String, provider: String? = nil, model modelId: String? = nil) -> [Option] {
        let p = provider ?? pickProvider
        let store = live.store
        switch key {
        case "provider":
            return ["Claude Code", "Codex", "OpenCode"].map { Option(label: $0, id: Self.providerIds[$0]!) }
        case "model":
            if let list = store.models[p], !list.isEmpty {
                if p == "claude" {
                    // 계열(Opus, Sonnet 등)마다 맨 앞(최신)의 것만. 지금 값이 빠지면 함께 둔다
                    var seen: Set<String> = []
                    var out = list.filter { seen.insert(String($0.label.split(separator: " ").first ?? "")).inserted }
                    let cur = shown("model")
                    if let extra = list.first(where: { $0.label == cur }), !out.contains(extra) { out.append(extra) }
                    return out.map { Option(label: $0.label, id: $0.id) }
                }
                return list.map { Option(label: $0.label, id: $0.id) }
            }
            if p == "claude" { return ["Fable 5.2", "Opus 5.5", "Sonnet 5.5", "Haiku 5.5"].map { Option(label: $0, id: LiveLink.modelId($0) ?? "") } }
            return [Option(label: "기본 모델", id: "")]
        case "effort":
            let mid = modelId ?? optionId("model", shown("model"), provider: p)
            let list = store.models[p] ?? []
            let m = list.first { $0.id == mid } ?? list.first { $0.isDefault } ?? list.first
            if let m, !m.thinking.isEmpty {
                return m.thinking.map { Option(label: Self.effortNames[$0.id] ?? $0.label, id: $0.id) }
            }
            if p == "claude" { return SettingsView.depths.map { Option(label: $0, id: LiveLink.effortIds[$0] ?? "") } }
            return []
        case "perm":
            if p == "claude" { return SettingsView.perms.map { Option(label: $0.0, id: LiveLink.modeIds[$0.0] ?? "") } }
            let modes = pickTicket?.snapshot.availableModes.map { Option(label: Self.modeNames[$0.id] ?? $0.label, id: $0.id) }
                ?? store.providers[p]?.modes.map { Option(label: Self.modeNames[$0.id] ?? $0.label, id: $0.id) } ?? []
            if !modes.isEmpty { return modes }
            return p == "codex" ? Self.codexModes : []
        case "speed":
            return p == "claude" ? [Option(label: "표준", id: "off"), Option(label: "빠름", id: "on")] : []
        default:
            return []
        }
    }

    /// 이름 → 데몬 id(목록에 없으면 nil)
    func optionId(_ key: String, _ label: String, provider: String? = nil) -> String? {
        let p = provider ?? pickProvider
        if key == "model" {
            if let m = live.store.models[p]?.first(where: { $0.label == label }) { return m.id }
            return p == "claude" ? LiveLink.modelId(label) : nil
        }
        return options(key, provider: p).first { $0.label == label }.flatMap { $0.id.isEmpty ? nil : $0.id }
    }

    /// 지금 보일 값: 연 티켓이면 그 티켓의 값, 칸반이면 새 티켓의 값
    func shown(_ key: String) -> String {
        guard let t = pickTicket else { return setting(key) }
        if let picked = ticketPicks[t.id]?[key] { return picked }
        let s = t.snapshot
        switch key {
        case "provider": return Self.providerLabel(s.provider)
        case "model":
            let id = s.model ?? s.runtimeInfo?.model ?? nil
            guard let id else { return "기본 모델" }
            return live.store.models[s.provider]?.first { $0.id == id }?.label ?? Self.modelLabel(id)
        case "effort":
            guard let id = s.thinkingOptionId ?? s.effectiveThinkingOptionId else { return options("effort").first?.label ?? "" }
            return Self.effortNames[id] ?? id
        case "perm":
            guard let id = s.currentModeId else { return "" }
            return Self.modeNames[id] ?? s.availableModes.first { $0.id == id }?.label ?? id
        default: return setting(key)
        }
    }

    /// 프로바이더를 바꾸면 그 프로바이더가 고를 수 있는 값으로 맞춘다(모델은 기본 모델, 깊이·권한은 같은 이름이 있으면 그대로)
    func conformSettings(to provider: String) {
        let models = options("model", provider: provider)
        let defaultModel = live.store.models[provider]?.first { $0.isDefault }?.label ?? models.first?.label ?? ""
        if !models.contains(where: { $0.label == settings["model"] }) { settings["model"] = defaultModel }
        for key in ["effort", "perm"] {
            let list = options(key, provider: provider, model: optionId("model", settings["model"] ?? "", provider: provider))
            if list.isEmpty { settings[key] = ""; continue }
            if !list.contains(where: { $0.label == settings[key] }) {
                let def = key == "perm" ? live.store.providers[provider]?.defaultMode.flatMap { d in list.first { $0.id == d } }?.label : nil
                settings[key] = def ?? list.first!.label
            }
        }
        if provider != "claude" { settings["speed"] = "표준" }
    }

    // MARK: 프리셋 (커진 마크 6번째 면 단일 슬라이더)

    static let presets: [(id: String, name: String)] = [
        ("fast", "빠름"),
        ("balanced", "균형"),
        ("deep", "깊음"),
        ("auto", "자율"),
    ]

    /// 프리셋 이름에 맞춰 현재 프로바이더에서 고를 (모델, 생각 깊이, 권한) 조합을 계산한다.
    func presetTarget(_ name: String) -> (model: String?, effort: String?, perm: String?) {
        let p = pickProvider
        let models = options("model", provider: p)
        let model: Option? = {
            guard !models.isEmpty else { return nil }
            switch name {
            case "빠름":
                return models.first { $0.label.localizedCaseInsensitiveContains("haiku") } ?? models.last
            case "균형":
                return models.first { $0.label.localizedCaseInsensitiveContains("sonnet") }
                    ?? live.store.models[p]?.first { $0.isDefault }.flatMap { d in models.first { $0.id == d.id } }
                    ?? models[models.count / 2]
            default:
                return models.first { $0.label.localizedCaseInsensitiveContains("opus") }
                    ?? models.first { !$0.label.localizedCaseInsensitiveContains("fable") }
                    ?? models.first
            }
        }()
        let modelId = model.flatMap { $0.id.isEmpty ? optionId("model", $0.label, provider: p) : $0.id }
        let efforts = options("effort", provider: p, model: modelId)
        let effort: String? = {
            guard !efforts.isEmpty else { return nil }
            switch name {
            case "빠름":
                return efforts.first { $0.label == "낮음" }?.label ?? efforts.first?.label
            case "균형":
                return efforts.first { $0.label == "보통" }?.label ?? efforts[efforts.count / 2].label
            case "깊음":
                return efforts.first { $0.label == "높음" }?.label ?? efforts[max(0, efforts.count - 2)].label
            default:
                return efforts.first { $0.label == "최대" }?.label
                    ?? efforts.first { $0.label == "아주 높음" }?.label
                    ?? efforts.last?.label
            }
        }()
        let perms = options("perm", provider: p)
        let perm: String? = {
            guard !perms.isEmpty else { return nil }
            if name == "자율" {
                return perms.first { $0.label == "묻지 않음" }?.label ?? perms.last?.label
            }
            return perms.first { $0.label == "고칠 때 묻지 않음" }?.label
                ?? perms.first { $0.label == "자동 검토" }?.label
                ?? perms.first { $0.label == "필요할 때 묻기" }?.label
                ?? perms.first?.label
        }()
        return (model?.label, effort, perm)
    }

    /// 현재 값과 정확히 맞는 프리셋 이름. 수동으로 따로 바꾼 상태면 "직접".
    var activePreset: String {
        for preset in Self.presets {
            let t = presetTarget(preset.name)
            if let m = t.model, shown("model") != m { continue }
            if let e = t.effort, shown("effort") != e { continue }
            if let pm = t.perm, shown("perm") != pm { continue }
            return preset.name
        }
        return "직접"
    }

    /// 현재 프로바이더에서 서로 다른 조합을 만드는 프리셋만 돌려준다(선택지가 적은 프로바이더에서 앞 단계로 튀는 현상을 막는다).
    var availablePresets: [(id: String, name: String)] {
        var seen: Set<String> = []
        var out: [(id: String, name: String)] = []
        for preset in Self.presets {
            let t = presetTarget(preset.name)
            let sig = "\(t.model ?? "")|\(t.effort ?? "")|\(t.perm ?? "")"
            if seen.insert(sig).inserted { out.append(preset) }
        }
        return out.isEmpty ? Self.presets : out
    }

    /// 프리셋 한 줄 요약(슬라이더 아래 설명). "직접"이면 현재 조합을 그대로 보여 준다.
    func presetSummary(_ name: String) -> String {
        if name == "직접" {
            let parts = [shown("model"), shown("effort"), shown("perm")].filter { !$0.isEmpty }
            return parts.isEmpty ? "개별 설정 사용 중" : parts.joined(separator: " · ")
        }
        let t = presetTarget(name)
        return [t.model, t.effort, t.perm].compactMap { $0 }.joined(separator: " · ")
    }

    /// 프리셋을 적용한다(드래그 중에는 PresetSlider 로컬 상태로 미리 보여 주고, 확정 시에만 한 번 호출한다).
    func applyPreset(_ name: String) {
        let t = presetTarget(name)
        if let agent = pickTicket {
            if let m = t.model {
                ticketPicks[agent.id, default: [:]]["model"] = m
                if let id = optionId("model", m, provider: agent.snapshot.provider) {
                    live.apply("model", id: id, to: agent.id)
                }
            }
            if let e = t.effort {
                ticketPicks[agent.id, default: [:]]["effort"] = e
                if let id = optionId("effort", e, provider: agent.snapshot.provider) {
                    live.apply("effort", id: id, to: agent.id)
                }
            }
            if let pm = t.perm {
                ticketPicks[agent.id, default: [:]]["perm"] = pm
                if let id = optionId("perm", pm, provider: agent.snapshot.provider) {
                    live.apply("perm", id: id, to: agent.id)
                }
            }
            return
        }
        if let m = t.model { choose("model", m) }
        if let e = t.effort { choose("effort", e) }
        if let pm = t.perm { choose("perm", pm) }
    }
}
