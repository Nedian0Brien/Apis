import AppKit
import SwiftUI

/// 설정: 사이드바 「설정」이나 ⌘,를 누르면 본문 자리(칸반·대화가 놓이는 곳)에 펼쳐진다. 기준: design `works/2026-11-apis-logo/settings.html`.
/// 판을 겹치지 않고 화면 바탕 위에 묶음 제목과 줄만 둔다. 고르기는 커진 마크의 면 목록처럼 그 줄 아래로 한 줄씩 펼쳐진다.
/// 제목 줄, 묶음 제목, 줄 이름, 펼친 고를 것의 글자는 한 왼쪽 가장자리(56)에서 시작하고, 마크와 체크는 그 왼쪽 여백에 걸린다.
struct SettingsView: View {
    let model: ZoomModel
    @State private var tick = 0
    @Environment(\.openWindow) private var openWindow
    @Environment(\.colorScheme) private var scheme

    static let edge = 56.0

    var body: some View {
        let _ = tick
        VStack(spacing: 0) {
            HStack {
                Text("설정").font(.system(size: 14.5, weight: .semibold)).foregroundStyle(Tok.fg)
                Spacer()
            }
            .padding(.leading, Self.edge).padding(.top, PaperShape.inset).frame(height: WindowMetrics.top)
            .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
            ScrollView {
                VStack(alignment: .leading, spacing: 40) {
                    ticketGroup
                    worktreeGroup
                    connectionGroup
                    projectGroup
                    lookGroup
                    cliGroup
                }
                .frame(maxWidth: 600, alignment: .leading)
                .padding(.leading, Self.edge).padding(.trailing, 40).padding(.top, 36).padding(.bottom, 80)
                .frame(maxWidth: .infinity, alignment: .leading)
            }
        }
        .background(alignment: .top) {
            // 위쪽 200pt가 옅게 밝다(대화 칸의 .talk와 같은 바탕)
            VStack(spacing: 0) { LinearGradient(colors: [Tok.panelTop.color(scheme), Tok.panel.color(scheme)], startPoint: .top, endPoint: .bottom).frame(height: 200); Rectangle().fill(Tok.panel) }
        }
        .onExitCommand { model.settingsOpen = false }
    }

    // MARK: 묶음

    private var ticketGroup: some View {
        SettingsGroup(head: "새 티켓", note: "마크의 여섯 면이 처음 고르는 값", mark: true) {
            let provider = ZoomModel.providerIds[model.setting("provider")] ?? "claude"
            let modelId = model.optionId("model", model.setting("model"), provider: provider)
            pick("provider", "모델 프로바이더", ["Claude Code", "Codex", "OpenCode"].map { ($0, "") }, current: model.setting("provider")) { model.setDefault("provider", $0) }
            pick("model", "모델", model.options("model", provider: provider).map { ($0.label, "") }, current: model.setting("model")) { model.setDefault("model", $0) }
            let depths = model.options("effort", provider: provider, model: modelId).map(\.label)
            if depths.count > 1 {
                SettingsRow(name: "생각 깊이") {
                    StepSlider(steps: depths, value: model.setting("effort")) { model.setDefault("effort", $0) }
                }
            }
            if provider == "claude" {
                SettingsRow(name: "빠르게", note: "같은 모델을 더 빨리, 쓰는 양은 더 많이") {
                    SettingsSwitch(on: model.setting("speed") == "빠름") { model.setDefault("speed", $0 ? "빠름" : "표준") }
                }
            }
            let perms = provider == "claude" ? Self.perms : model.options("perm", provider: provider).map { ($0.label, "") }
            if !perms.isEmpty {
                pick("perm", "권한", perms, current: model.setting("perm")) { model.setDefault("perm", $0) }
            }
        }
    }

    private var worktreeGroup: some View {
        let d = UserDefaults.standard
        return SettingsGroup(head: "워크트리") {
            pick("wt", "같은 레포의 티켓", [("동시에 일할 때만 워크트리", "다른 티켓이 일하는 중이면 새 티켓은 워크트리에서"), ("늘 워크트리", "새 티켓은 늘 자기 워크트리에서")],
                 current: d.bool(forKey: "ticketWorktreeAlways") ? "늘 워크트리" : "동시에 일할 때만 워크트리") {
                d.set($0 == "늘 워크트리", forKey: "ticketWorktreeAlways"); tick += 1
            }
            pick("merge", "합칠 때", [("커밋 그대로", "티켓의 커밋을 그대로 둔 채 합친다"), ("하나로 묶기", "티켓의 커밋을 하나로 묶어 합친다")],
                 current: d.string(forKey: "mergeStrategy") == "squash" ? "하나로 묶기" : "커밋 그대로") {
                d.set($0 == "하나로 묶기" ? "squash" : "merge", forKey: "mergeStrategy"); tick += 1
            }
        }
    }

    private var connectionGroup: some View {
        let remote = AppTools.remoteHost
        let relay = DaemonHost.relaySettings
        return SettingsGroup(head: "연결") {
            SettingsRow(name: "에이전트가 일하는 곳", note: remote == nil ? "포트 \(DaemonHost.shared.config.port) · \(model.connectionLabel)" : "SSH 터널 · \(model.connectionLabel)") {
                HStack(spacing: 14) {
                    StateDot(text: remote ?? "이 Mac", good: model.connectionLabel == "연결됨")
                    LinkButton(text: "바꾸기…") { AppTools.chooseHost() }
                }
            }
            SettingsRow(name: "밖에서 접속", note: relay.endpoint.replacingOccurrences(of: ":443", with: ""), mono: true) {
                SettingsSwitch(on: relay.enabled) { on in
                    Task { @MainActor in await DaemonHost.shared.setRelay(on); tick += 1 }
                }
                .disabled(remote != nil)
            }
            SettingsRow(name: "휴대폰 연결", note: "iPhone의 Apis로 QR을 찍어 이 Mac에 붙는다") {
                SettingsButton(text: "QR 보기") { openWindow(id: "pair") }.disabled(remote != nil)
            }
        }
    }

    private var projectGroup: some View {
        let list = UserDefaults.standard.stringArray(forKey: "projects") ?? []
        let home = LiveLink.homeRepo
        let all = list + (home.map { h in list.contains(h) ? [] : [h] } ?? [])
        return VStack(alignment: .leading, spacing: 0) {
            SettingsGroup(head: "프로젝트") {
                ForEach(all, id: \.self) { path in
                    SettingsRow(name: URL(fileURLWithPath: path).lastPathComponent, tag: path == home ? "홈 레포" : nil,
                                note: (path as NSString).abbreviatingWithTildeInPath, mono: true) {
                        if list.contains(path) {
                            LinkButton(text: "빼기") {
                                UserDefaults.standard.set(list.filter { $0 != path }, forKey: "projects"); model.reloadProjects(); tick += 1
                            }
                        }
                    }
                }
            }
            HStack(spacing: 18) {
                LinkButton(text: "프로젝트 추가…") { if let p = AppTools.chooseFolder("이 폴더에서 일하기", "새 티켓이 일할 프로젝트 폴더를 고르세요") { model.live.addProject(p); tick += 1 } }
                LinkButton(text: "홈 레포 바꾸기…") { if let p = AppTools.chooseFolder("홈 레포로", "프로젝트를 고르지 않은 새 티켓이 일할 곳을 찾는 레포") { UserDefaults.standard.set(p, forKey: "homeRepo"); tick += 1 } }
            }
            .padding(.top, 12)
        }
    }

    private var lookGroup: some View {
        SettingsGroup(head: "모양") {
            pick("theme", "테마", [("시스템", ""), ("라이트", ""), ("다크", "")], current: ["light": "라이트", "dark": "다크"][AppTheme.current] ?? "시스템") {
                AppTheme.set(["라이트": "light", "다크": "dark"][$0] ?? "system"); tick += 1
            }
        }
    }

    private var cliGroup: some View {
        let path = NSHomeDirectory() + "/.local/bin/apis"
        let installed = FileManager.default.isExecutableFile(atPath: path)
        return SettingsGroup(head: "터미널 명령") {
            SettingsRow(name: "apis", nameMono: true, note: "~/.local/bin/apis → Apis.app", mono: true) {
                HStack(spacing: 14) {
                    StateDot(text: installed ? "설치됨" : "설치 안 됨", good: installed)
                    LinkButton(text: installed ? "다시 설치" : "설치") { model.liveError(AppTools.installCLI()); tick += 1 }
                }
            }
        }
    }

    // MARK: 부품

    private func pick(_ key: String, _ name: String, _ options: [(String, String)], current: String, _ choose: @escaping (String) -> Void) -> some View {
        PickRow(name: name, options: options, current: current, open: model.settingsPick == key,
                toggle: { withAnimation(.timingCurve(0.25, 0.46, 0.45, 0.94, duration: 0.18)) { model.settingsPick = model.settingsPick == key ? nil : key } },
                choose: { v in choose(v); withAnimation(.timingCurve(0.25, 0.46, 0.45, 0.94, duration: 0.18)) { model.settingsPick = nil } })
    }

    static let depths = ["낮음", "보통", "높음", "아주 높음", "최대"]
    static let perms = [("매번 묻기", "도구를 쓸 때마다"), ("고칠 때 묻지 않음", "파일 고치기는 바로, 명령은 묻는다"), ("계획만", "고치지 않고 계획을 세운다"), ("묻지 않음", "모든 도구를 바로 쓴다")]
}

/// 묶음: 제목(28 높이, 마크는 왼쪽 여백에)과 줄들
private struct SettingsGroup<Content: View>: View {
    let head: String
    var note = ""
    var mark = false
    @ViewBuilder let content: Content

    init(head: String, note: String = "", mark: Bool = false, @ViewBuilder content: () -> Content) {
        self.head = head; self.note = note; self.mark = mark; self.content = content()
    }

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 10) {
                Text(head).font(.system(size: 15.5, weight: .semibold)).foregroundStyle(Tok.fg)
                if !note.isEmpty { Text(note).font(.system(size: 12.5)).foregroundStyle(Tok.muted) }
            }
            .frame(height: 28)
            .overlay(alignment: .leading) {
                if mark { CreatureView(mood: .awake, seed: 7, quiet: true).frame(width: 28, height: 28).offset(x: -38) }
            }
            .padding(.bottom, 4)
            content
        }
    }
}

/// 줄 하나: 왼쪽 이름(과 덧말), 오른쪽 조작. 아래에 가는 선.
struct SettingsRow<Control: View>: View {
    let name: String
    var tag: String?
    var nameMono = false
    var note = ""
    var mono = false
    @ViewBuilder let control: Control

    init(name: String, tag: String? = nil, nameMono: Bool = false, note: String = "", mono: Bool = false, @ViewBuilder control: () -> Control) {
        self.name = name; self.tag = tag; self.nameMono = nameMono; self.note = note; self.mono = mono; self.control = control()
    }

    var body: some View {
        HStack(spacing: 16) {
            VStack(alignment: .leading, spacing: 1) {
                HStack(spacing: 6) {
                    Text(name).font(nameMono ? .system(size: 14, design: .monospaced) : .system(size: 14.5)).foregroundStyle(Tok.fg)
                    if let tag { Text(tag).font(.system(size: 12.5)).foregroundStyle(Tok.muted) }
                }
                if !note.isEmpty {
                    Text(note).font(mono ? .system(size: 12.5, design: .monospaced) : .system(size: 12.5)).foregroundStyle(Tok.muted).lineLimit(1).truncationMode(.middle)
                }
            }
            Spacer(minLength: 12)
            control
        }
        .padding(.vertical, 8)
        .frame(minHeight: 52)
        .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
    }
}

/// 고르는 줄: 오른쪽에 지금 값(글자 + 꺾쇠). 누르면 그 줄 아래로 고를 것들이 한 줄씩 펼쳐진다(커진 마크의 면 목록과 같은 모양).
private struct PickRow: View {
    let name: String
    let options: [(String, String)]
    let current: String
    let open: Bool
    let toggle: () -> Void
    let choose: (String) -> Void
    @State private var over: String?

    var body: some View {
        VStack(alignment: .leading, spacing: 0) {
            HStack(spacing: 16) {
                Text(name).font(.system(size: 14.5)).foregroundStyle(Tok.fg)
                Spacer(minLength: 12)
                Button(action: toggle) {
                    HStack(spacing: 6) {
                        if ProviderLogo.has(current) { ProviderLogo(name: current, size: 16).padding(.trailing, 1) }
                        Text(current).font(.system(size: 14.5)).foregroundStyle(Tok.fg)
                        Image(systemName: "chevron.down").font(.system(size: 9, weight: .semibold)).foregroundStyle(Tok.muted)
                            .rotationEffect(.degrees(open ? 180 : 0))
                    }
                    .padding(.horizontal, 8).frame(height: 30)
                    .background(Tok.hover.opacity(over == "#value" ? 1 : 0), in: RoundedRectangle(cornerRadius: 8))
                    .contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .onHover { over = $0 ? "#value" : nil }
                .padding(.trailing, -8)
            }
            .padding(.vertical, 8).frame(minHeight: 52)
            if open {
                VStack(alignment: .leading, spacing: 2) {
                    ForEach(Array(options.enumerated()), id: \.offset) { _, o in
                        let on = o.0 == current
                        Button { choose(o.0) } label: {
                            HStack(alignment: .firstTextBaseline, spacing: 8) {
                                // 프로바이더는 로고를 앞에 둔다(첫 실행 안내의 에이전트 고르기와 같은 로고)
                                HStack(spacing: 7) {
                                    if ProviderLogo.has(o.0) { ProviderLogo(name: o.0, size: 16) }
                                    Text(o.0).font(.system(size: 14.5, weight: on ? .semibold : .regular)).foregroundStyle(on ? Tok.fg : Tok.sub)
                                }
                                if !o.1.isEmpty { Text(o.1).font(.system(size: 12.5)).foregroundStyle(Tok.muted) }
                                Spacer(minLength: 0)
                            }
                            .padding(.horizontal, 10).frame(height: 32)
                            .background(Tok.hover.opacity(over == o.0 ? 1 : 0), in: RoundedRectangle(cornerRadius: 9))
                            .overlay(alignment: .leading) {
                                if on { Image(systemName: "checkmark").font(.system(size: 11, weight: .bold)).foregroundStyle(Tok.accentText).offset(x: -18) }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                        .onHover { over = $0 ? o.0 : (over == o.0 ? nil : over) }
                        .padding(.leading, -10)
                    }
                }
                .padding(.bottom, 14)
                .transition(.opacity.combined(with: .offset(y: -6)))
            }
        }
        .overlay(alignment: .bottom) { Rectangle().fill(Tok.line).frame(height: 1) }
    }
}

/// 켜고 끄기(입력창 시안의 .sw): 36×20, 켜면 포인트 색, 동그라미는 튕기며 옮긴다
struct SettingsSwitch: View {
    let on: Bool
    let set: (Bool) -> Void
    @Environment(\.isEnabled) private var enabled

    var body: some View {
        Button { set(!on) } label: {
            Capsule().fill(on ? Tok.accent : ThemeColor(light: Color.black.opacity(0.2), dark: Color.white.opacity(0.2)))
                .frame(width: 36, height: 20)
                .overlay(alignment: on ? .trailing : .leading) {
                    Circle().fill(.white).frame(width: 16, height: 16).shadow(color: .black.opacity(0.3), radius: 1, y: 1).padding(2)
                }
                .animation(.timingCurve(0.34, 1.36, 0.64, 1, duration: 0.24), value: on)
                .opacity(enabled ? 1 : 0.4)
        }
        .buttonStyle(.plain)
    }
}

/// 다섯 칸 깊이: 가는 길(4)과 흰 손잡이(16), 오른쪽에 지금 값
private struct StepSlider: View {
    let steps: [String]
    let value: String
    let set: (String) -> Void
    @State private var drag: Int?

    var body: some View {
        let index = drag ?? steps.firstIndex(of: value) ?? 0
        let width = 170.0, k = Double(index) / Double(steps.count - 1)
        HStack(spacing: 14) {
            ZStack(alignment: .leading) {
                Capsule().fill(ThemeColor(light: Color.black.opacity(0.18), dark: Color.white.opacity(0.18))).frame(height: 4)
                Capsule().fill(Tok.accent).frame(width: max(4, width * k), height: 4)
                Circle().fill(.white).frame(width: 16, height: 16)
                    .overlay(Circle().strokeBorder(Tok.accent, lineWidth: 1.5))
                    .shadow(color: .black.opacity(0.28), radius: 1.5, y: 1)
                    .offset(x: (width - 16) * k)
            }
            .frame(width: width, height: 20)
            .contentShape(Rectangle())
            .gesture(DragGesture(minimumDistance: 0)
                .onChanged { g in drag = max(0, min(steps.count - 1, Int((g.location.x / width * Double(steps.count - 1)).rounded()))) }
                .onEnded { _ in if let d = drag { set(steps[d]) }; drag = nil })
            Text(steps[index]).font(.system(size: 14.5)).foregroundStyle(Tok.fg).frame(minWidth: 64, alignment: .trailing)
        }
    }
}

private struct LinkButton: View {
    let text: String
    let action: () -> Void
    var body: some View {
        Button(action: action) { Text(text).font(.system(size: 13)).foregroundStyle(Tok.accentText) }.buttonStyle(.plain)
    }
}

private struct SettingsButton: View {
    let text: String
    let action: () -> Void
    @Environment(\.isEnabled) private var enabled
    var body: some View {
        Button(action: action) {
            Text(text).font(.system(size: 13)).foregroundStyle(Tok.fg).padding(.horizontal, 12).frame(height: 30)
                .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.line, lineWidth: 1)).contentShape(Rectangle())
                .opacity(enabled ? 1 : 0.4)
        }.buttonStyle(.plain)
    }
}

private struct StateDot: View {
    let text: String
    let good: Bool
    var body: some View {
        HStack(spacing: 6) {
            Circle().fill(good ? Tok.plus : Tok.dim).frame(width: 7, height: 7)
            Text(text).font(.system(size: 14)).foregroundStyle(Tok.fg)
        }
    }
}

/// 테마: 시스템·라이트·다크. 앱 전체의 모양을 바로 바꾼다(`-theme` 실행 인자도 같은 값을 쓴다).
@MainActor
enum AppTheme {
    static var current: String { UserDefaults.standard.string(forKey: "theme") ?? "system" }
    static func set(_ value: String) {
        UserDefaults.standard.set(value, forKey: "theme")
        apply()
    }
    static func apply() {
        switch current {
        case "light": NSApp.appearance = NSAppearance(named: .aqua)
        case "dark": NSApp.appearance = NSAppearance(named: .darkAqua)
        default: NSApp.appearance = nil
        }
    }
}

extension ZoomModel {
    /// 새 티켓의 기본값을 바꾼다(앱을 다시 열어도 남는다). 지금 보는 티켓은 그대로다.
    func setDefault(_ key: String, _ value: String) {
        settings[key] = value
        if key == "provider" || key == "model" { conformSettings(to: Self.providerIds[setting("provider")] ?? "claude") }
        var saved = UserDefaults.standard.dictionary(forKey: "ticketDefaults") as? [String: String] ?? [:]
        for k in ["provider", "model", "effort", "speed", "perm"] { saved[k] = settings[k] }
        UserDefaults.standard.set(saved, forKey: "ticketDefaults")
    }
}
