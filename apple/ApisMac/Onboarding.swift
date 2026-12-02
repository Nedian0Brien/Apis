import AppKit
import SwiftUI

// 첫 실행 안내. 기준: design `works/2026-11-apis-logo/onboarding.html`(src/onboarding.js, onboarding.css).
// 처음 연 창은 비어 있다. 마크는 면이 빈 채로 깨어나 벌처럼 날아다니며 묻고, 정할 때마다 그 면이 켜진다.
// 사이드바, 판, 받침의 자리는 마크가 테두리를 따라 날며 빛의 선으로 그린 뒤 그 안이 채워진다.

/// 안내가 숨겼다가 차례로 여는 창의 자리
enum GuideRegion: String { case side, board, dock }

@MainActor @Observable
final class Guide {
    @ObservationIgnored weak var model: ZoomModel?
    /// 아직 열지 않은 자리
    var hidden: Set<GuideRegion> = [.side, .board, .dock]
    /// 켜진 면과 가운데 셀(일할 곳), 묻는 면(-1은 가운데 셀)
    var lit: Set<Int> = []
    var coreLit = false
    var hot: Int?
    var mood: Mood = .sleep
    var gaze: CGSize?
    var hops = 0
    /// 날아다니는 마크가 보이는지(받침에 앉으면 받침의 마크가 대신 선다)
    var flyShown = true
    var flight = Flight.still(.zero, 1)
    var talk: Talk?
    var ring: Ring?
    var step = 0
    /// 휴대폰 연결 창을 연다(뷰가 넘겨준다)
    @ObservationIgnored var openPair: () -> Void = {}
    @ObservationIgnored private var run = 0
    @ObservationIgnored private var at = CGPoint.zero
    @ObservationIgnored private var atScale = 1.0

    static let R = 27.0
    /// 움직임을 줄이는 설정이면 움직임 없이 끝만 보인다
    let still = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion
    /// 확인용: `-onboardingAuto YES`면 고를 것의 첫 것(받침의 휴대폰 물음은 「나중에」)을 저절로 누르며 끝까지 간다(시안의 #auto)
    let auto = UserDefaults.standard.bool(forKey: "onboardingAuto")

    struct Talk: Identifiable {
        let id = UUID()
        var main: String
        var sub = ""
        var options: [(String, String)] = []
        var disabled: Set<Int> = []
        /// 고를 것 앞의 프로바이더 로고
        var logos: [String?] = []
        var recommend = false
        /// 확인용 저절로 진행에서 누를 것(없으면 처음 켜진 것)
        var autoPick: Int?
        var next: String?
        var small = false
        var anchor = CGPoint.zero
        var born = 0.0
        var onPick: (Int) -> Void = { _ in }
        var onNext: () -> Void = {}
    }
    struct Ring {
        var rect: CGRect
        var traced: Bool
        var born: Double
    }
    enum Flight {
        case still(CGPoint, Double)
        case fly(from: CGPoint, to: CGPoint, s0: Double, s1: Double, start: Double, dur: Double, bend: Double)
        case trace(rect: CGRect, s: Double, start: Double, dur: Double)
    }

    init(model: ZoomModel) { self.model = model }

    static var now: Double { Date().timeIntervalSinceReferenceDate }

    // MARK: 시작과 끝

    /// 처음 여는 사람인지: 안내를 마친 적이 없고, 고른 프로젝트·홈 레포가 없고, 이 Mac의 데몬에 붙는다. `-onboarding YES`면 늘 띄운다.
    static func shouldStart() -> Bool {
        let d = UserDefaults.standard
        if d.bool(forKey: "onboarding") { return true }
        guard AppTools.remoteHost == nil, !d.bool(forKey: "onboarded") else { return false }
        return (d.stringArray(forKey: "projects") ?? []).isEmpty && d.string(forKey: "homeRepo") == nil
    }

    func begin() {
        run += 1
        hidden = [.side, .board, .dock]
        lit = []; coreLit = false; hot = nil; talk = nil; ring = nil; flyShown = true
        model?.boardDock.trayShown = false
        hello()
    }

    private func end() {
        run += 1
        UserDefaults.standard.set(true, forKey: "onboarded")
        withAnimation(.easeOut(duration: 0.3)) { hidden = [] }
        model?.boardDock.trayShown = true
        model?.guide = nil
    }

    // MARK: 시간

    private func ms(_ d: Double) -> Double { still ? 0 : d }
    private func later(_ seconds: Double, _ fn: @escaping () -> Void) {
        let mine = run
        Task { @MainActor [weak self] in
            if seconds > 0 { try? await Task.sleep(for: .milliseconds(Int(seconds * 1000))) }
            guard let self, self.run == mine else { return }
            fn()
        }
    }

    // MARK: 날기

    private var winSize: CGSize { model?.guideRects["screen"]?.size ?? CGSize(width: 1240, height: 800) }
    private func rect(_ key: String) -> CGRect { model?.guideRects[key] ?? .zero }

    /// 열린 자리: 사이드바가 있으면 그 오른쪽의 가운데. 마크와 말을 한 덩어리로 가운데 둔다
    private func openSpot(dy: Double = 0) -> (CGPoint, Double) {
        let left = hidden.contains(.side) ? 0 : rect("side").maxX, s = 1.2, group = Self.R * 2 * s + 18 + 380
        let y = max(200, winSize.height * 0.38)
        return (CGPoint(x: left + (winSize.width - left - group) / 2 + Self.R * s, y: y + dy), s)
    }

    /// 벌처럼 난다: 곧게 가지 않고 한쪽으로 휘며 작게 흔들리고 가는 쪽으로 기운다. 닿으면 done
    private func go(_ p: CGPoint, _ s: Double, instant: Bool = false, _ done: (() -> Void)? = nil) {
        let from = at, s0 = atScale
        at = p; atScale = s
        let d = max(1, hypot(p.x - from.x, p.y - from.y)), dur = ms(min(1.15, 0.56 + d * 0.0007))
        if instant || dur == 0 { flight = .still(p, s); later(0) { done?() }; return }
        flight = .fly(from: from, to: p, s0: s0, s1: s, start: Self.now, dur: dur, bend: min(140, d * 0.38) * (p.x >= from.x ? -1 : 1))
        later(dur) { [weak self] in self?.flight = .still(p, s); done?() }
    }

    /// 마크가 자리의 테두리를 따라 날며 빛의 선을 긋는다. 다 그으면 그 안이 채워진다
    private func trace(_ box: CGRect, fill: @escaping () -> Void, then: @escaping () -> Void) {
        hush()
        let s = 0.75, start = Self.perimeterPoint(box, at: 0)
        ring = nil
        go(start, s) { [weak self] in
            guard let self else { return }
            let dur = self.ms(max(1.2, min(2.0, Self.perimeter(box) * 0.00055)))
            self.ring = Ring(rect: box, traced: true, born: Self.now)
            self.flight = .trace(rect: box, s: s, start: Self.now, dur: dur)
            self.later(dur) {
                self.flight = .still(start, s); self.at = start
                withAnimation(.easeOut(duration: 0.55)) { fill() }
                self.hops += 1
                self.later(0.45) { withAnimation(.easeOut(duration: 0.4)) { self.ring = nil } }
                self.later(0.7, then)
            }
        }
    }

    /// 짚는 자리: 빛의 선으로 두른다
    private func point(_ box: CGRect) { ring = Ring(rect: box, traced: false, born: Self.now) }

    private func say(_ t: Talk) {
        var t = t
        t.anchor = CGPoint(x: at.x + Self.R * atScale + 18, y: at.y - Self.R * atScale + (t.small ? 4 : 8))
        t.born = Self.now
        withAnimation(.easeOut(duration: 0.2)) { talk = t }
        guard auto else { return }
        let id = t.id
        later(t.next == nil ? 1.9 : 2.6) { [weak self] in
            guard let self, let now = self.talk, now.id == id else { return }
            if let i = now.autoPick ?? (0..<now.options.count).first(where: { !now.disabled.contains($0) }) { self.talk = nil; now.onPick(i) }
            else if now.next != nil { self.talk = nil; now.onNext() }
        }
    }
    private func hush() { withAnimation(.easeOut(duration: 0.2)) { talk = nil } }

    private func light(_ face: Int) {
        if face < 0 { coreLit = true; hops += 1; return }
        lit.insert(face)
    }

    /// 받침의 마크 자리
    private var dockSpot: CGPoint { let r = rect("dockMark"); return CGPoint(x: r.midX, y: r.midY) }
    private func land(_ then: @escaping () -> Void) {
        hush(); withAnimation { ring = nil }
        go(dockSpot, 1) { [weak self] in
            self?.flyShown = false
            self?.model?.boardAppHops += 1
            then()
        }
    }
    private func leave() {
        go(dockSpot, 1, instant: true)
        flyShown = true
    }

    // MARK: 장면

    private func hello() {
        step = 0
        let (p, s) = openSpot()
        go(p, s, instant: true)
        mood = .sleep
        later(ms(0.7)) { [self] in
            mood = .prep; hops += 1
            say(Talk(main: "안녕하세요. Apis예요", sub: "이 Mac을 준비하는 중"))
        }
        later(3.3) { [self] in
            // 이미 티켓이 있는 사람(다른 기기에서 쓰던 데몬)에게는 안내하지 않는다
            if !(model?.boardTickets.isEmpty ?? true), !UserDefaults.standard.bool(forKey: "onboarding") { end(); return }
            mood = .awake
            askAgent()
        }
    }

    /// 이 Mac에서 찾은 에이전트(이름, 명령, 찾은 경로)
    static func agents() -> [(String, String, String?)] {
        [("Claude Code", "claude"), ("Codex", "codex"), ("OpenCode", "opencode")].map { ($0.0, $0.1, which($0.1)) }
    }
    static func which(_ name: String) -> String? {
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        for dir in (DaemonHost.loginEnvironment["PATH"] ?? "").split(separator: ":") {
            let path = "\(dir)/\(name)"
            if FileManager.default.isExecutableFile(atPath: path) { return path.hasPrefix(home) ? "~" + path.dropFirst(home.count) : path }
        }
        return nil
    }

    private func askAgent() {
        step = 1
        hot = 4; gaze = CGSize(width: -24, height: -10)
        let found = Self.agents()
        if found.allSatisfy({ $0.2 == nil }) {
            say(Talk(main: "Claude Code가 필요해요", sub: "Codex나 OpenCode도 돼요",
                     options: [("설치 안내 열기", "claude.com에서 설치한다"), ("다시 확인", "설치했으면 다시 찾는다")],
                     autoPick: 1,
                     onPick: { [weak self] i in
                         guard let self else { return }
                         if i == 0, let url = URL(string: "https://claude.com/product/claude-code") { NSWorkspace.shared.open(url); self.askAgent(); return }
                         self.hush(); self.mood = .prep
                         self.later(1.3) { self.mood = .awake; self.askAgent() }
                     }))
            return
        }
        let none = Set(found.enumerated().filter { $0.element.2 == nil }.map(\.offset))
        say(Talk(main: "어느 에이전트와 일할까요?", options: found.map { ($0.0, $0.2 ?? "찾지 못함") }, disabled: none, logos: found.map(\.0),
                 onPick: { [weak self] i in
                     guard let self else { return }
                     self.model?.setDefault("provider", found[i].0)
                     self.hot = nil; self.gaze = .zero; self.light(4)
                     // 모델은 프로바이더를 따라 기본값으로 켜진다
                     self.later(0.3) { self.light(5) }
                     self.later(0.7) { self.askRepo() }
                 }))
    }

    /// 홈의 흔한 코드 폴더에서 최근에 손댄 Git 레포
    static func repos(limit: Int = 3) -> [String] {
        let fm = FileManager.default, home = fm.homeDirectoryForCurrentUser
        var found: [(String, Date)] = []
        for base in ["Developer", "Projects", "project", "projects", "code", "src", "GitHub", "Documents/GitHub", "work"] {
            let root = home.appendingPathComponent(base)
            guard let level1 = try? fm.contentsOfDirectory(at: root, includingPropertiesForKeys: [.contentModificationDateKey], options: [.skipsHiddenFiles]) else { continue }
            for dir in level1 {
                let candidates = fm.fileExists(atPath: dir.appendingPathComponent(".git").path) ? [dir]
                    : ((try? fm.contentsOfDirectory(at: dir, includingPropertiesForKeys: nil, options: [.skipsHiddenFiles])) ?? []).filter { fm.fileExists(atPath: $0.appendingPathComponent(".git").path) }
                for repo in candidates where !found.contains(where: { $0.0 == repo.path }) {
                    let date = (try? repo.appendingPathComponent(".git").resourceValues(forKeys: [.contentModificationDateKey]).contentModificationDate) ?? .distantPast
                    found.append((repo.path, date ?? .distantPast))
                }
            }
        }
        return found.sorted { $0.1 > $1.1 }.prefix(limit).map(\.0)
    }

    private func askRepo() {
        step = 2
        hot = -1
        let home = FileManager.default.homeDirectoryForCurrentUser.path
        let repos = Self.repos()
        let options = repos.map { (URL(fileURLWithPath: $0).lastPathComponent, $0.hasPrefix(home) ? "~" + $0.dropFirst(home.count) : $0) } + [("다른 폴더…", "Finder에서 고른다")]
        say(Talk(main: "어느 폴더에서 일할까요?", options: options, onPick: { [weak self] i in
            guard let self else { return }
            let path = i < repos.count ? repos[i] : AppTools.chooseFolder("이 폴더에서 일하기", "새 티켓이 일할 프로젝트 폴더를 고르세요")
            guard let path else { self.askRepo(); return }
            self.model?.live.addProject(path)
            self.hot = nil; self.light(-1)
            self.later(0.5) { self.build(URL(fileURLWithPath: path).lastPathComponent) }
        }))
    }

    /// 폴더를 정하면 마크가 사이드바 자리를 그려 열고, 프로젝트를 짚는다
    private func build(_ project: String) {
        trace(rect("side").insetBy(dx: 6, dy: 6), fill: { [weak self] in self?.hidden.remove(.side) }) { [weak self] in self?.showProject(project) }
    }
    private func showProject(_ project: String) {
        step = 3
        let box = rect("project:" + project), s = 0.85
        go(CGPoint(x: box.maxX + 20 + Self.R * s, y: box.midY), s) { [weak self] in
            guard let self else { return }
            self.point(box)
            self.say(Talk(main: "\(project) 프로젝트가 생겼어요", sub: "티켓은 프로젝트별로 여기에 쌓여요", next: "다음", small: true, onNext: { [weak self] in self?.buildBoard() }))
        }
    }
    /// 이어서 판의 자리를 그려 연다
    private func buildBoard() {
        let b = rect("board")
        trace(CGRect(x: b.minX + 8, y: b.minY + 6, width: b.width - 14, height: b.height - 8), fill: { [weak self] in self?.hidden.remove(.board) }) { [weak self] in self?.showBoard() }
    }
    private func showBoard() {
        step = 4
        let box = rect("lanes"), s = 0.85
        // 「프로젝트 추가」 줄을 비켜 그 아래에 선다
        go(CGPoint(x: box.minX + 10 + Self.R * s, y: box.maxY + 58 + Self.R * s), s) { [weak self] in
            guard let self else { return }
            self.point(box)
            self.say(Talk(main: "판에서는 티켓을 상태별로 봐요", sub: "답을 기다리는 티켓이 맨 앞 열에 와요", next: "다음", small: true, onNext: { [weak self] in self?.askPerm() }))
        }
    }
    /// 설정과 같은 네 가지. 맨 위가 권장
    static let perms = [("고칠 때 묻지 않음", "파일 고치기는 바로, 명령은 묻는다"), ("매번 묻기", "도구를 쓸 때마다"), ("계획만", "고치지 않고 계획을 세운다"), ("묻지 않음", "모든 도구를 바로 쓴다")]
    private func askPerm() {
        step = 5
        hush(); withAnimation(.easeOut(duration: 0.4)) { ring = nil }
        let (p, s) = openSpot(dy: 30)
        go(p, s) { [weak self] in
            guard let self else { return }
            self.hot = 2
            self.say(Talk(main: "얼마나 맡길까요?", sub: "받침에서 언제든 바꿀 수 있어요", options: Self.perms, recommend: true, onPick: { [weak self] i in
                guard let self else { return }
                self.model?.setDefault("perm", Self.perms[i].0)
                self.hot = nil; self.light(2)
                self.later(0.5) { self.dockIn() }
            }))
        }
    }
    /// 마크가 받침의 자리를 그려 열고, 남은 면을 기본값으로 켠 뒤 받침에 앉아 휴대폰을 묻는다
    private func dockIn() {
        trace(rect("dock"), fill: { [weak self] in
            guard let self, let model = self.model else { return }
            self.hidden.remove(.dock)
            model.boardDock.trayShown = true
            model.boardDock.drawAt = model.now
            model.boardBusy(1.2)
        }) { [weak self] in
            guard let self else { return }
            for (k, f) in [0, 1, 3].enumerated() { self.later(Double(k) * 0.22) { self.light(f) } }
            self.later(0.76) { self.hops += 1 }
            self.later(1.5) { self.land { self.phone() } }
        }
    }
    private func phone() {
        step = 6
        dockAsk("휴대폰에서도 볼까요?", [("QR 보기", "iPhone의 Apis로 찍어 이 Mac에 붙는다"), ("나중에", "설정의 연결에서 언제든")]) { [weak self] i in
            guard let self else { return }
            if i != 0 { self.showSettings(); return }
            self.openPair()
            self.dockAsk("iPhone으로 찍어 주세요", [("다 했어요", "")]) { [weak self] _ in self?.showSettings() }
        }
    }
    @ObservationIgnored private var dockAnswer: ((Int) -> Void)?
    private func dockAsk(_ q: String, _ options: [(String, String)], _ answer: @escaping (Int) -> Void) {
        guard let model else { return }
        model.boardDock.asking = AskSpec(kind: "pick", question: q, options: options)
        model.boardDock.chosen = []
        model.boardDock.question = q
        model.boardDock.drawAt = model.now
        model.boardBusy(1.2)
        dockAnswer = answer
        if auto { later(1.9) { [weak self] in self?.dockPick(min(1, options.count - 1)) } }
    }
    /// 받침의 고를 것을 눌렀다
    func dockPick(_ i: Int) {
        guard let answer = dockAnswer else { return }
        dockAnswer = nil
        model?.boardDock.chosen = [i]
        later(0.38) { answer(i) }
    }
    private func dockQuiet() {
        guard let model else { return }
        model.boardDock.asking = nil
        model.boardDock.chosen = []
        model.boardDock.question = DockState.ask
    }
    private func showSettings() {
        step = 7
        dockQuiet()
        leave()
        let box = rect("settings"), s = 0.85
        // 말이 받침에 걸치지 않게 받침 위에 선다
        let y = min(box.minY - 34 - Self.R * s, rect("dock").minY - 96)
        go(CGPoint(x: box.maxX + 20 + Self.R * s, y: y), s) { [weak self] in
            guard let self else { return }
            self.point(box)
            self.say(Talk(main: "정한 것은 여기서 바꿔요", sub: "에이전트, 권한, 휴대폰 연결", next: "마치기", small: true, onNext: { [weak self] in self?.finish() }))
        }
    }
    private func finish() {
        step = 8
        land { [weak self] in self?.end() }
    }

    // MARK: 그리기에 쓰는 값

    /// 그 시각의 마크 자리, 크기, 기울기
    func pose(at t: Double) -> (CGPoint, Double, Double) {
        switch flight {
        case .still(let p, let s): return (p, s, 0)
        case let .fly(from, to, s0, s1, start, dur, bend):
            let k = min(1, max(0, (t - start) / dur))
            let e = k < 0.5 ? 4 * k * k * k : 1 - pow(-2 * k + 2, 3) / 2
            let dx = to.x - from.x, dy = to.y - from.y, d = max(1, hypot(dx, dy)), nx = -dy / d, ny = dx / d
            let arc = sin(Double.pi * e), buzz = sin(e * Double.pi * 7) * 4 * arc
            let p = CGPoint(x: from.x + dx * e + nx * (bend * arc + buzz), y: from.y + dy * e + ny * (bend * arc + buzz))
            let lean = max(-14, min(14, (dx >= 0 ? 1 : -1) * 16 * arc + cos(e * Double.pi * 7) * 4 * arc))
            return (p, s0 + (s1 - s0) * e, k < 1 ? lean : 0)
        case let .trace(rect, s, start, dur):
            let k = min(1, max(0, (t - start) / dur)), e = k * k * (3 - 2 * k)
            let len = Self.perimeter(rect)
            let p = Self.perimeterPoint(rect, at: len * e), q = Self.perimeterPoint(rect, at: max(0, len * e - 2))
            let a = atan2(p.y - q.y, p.x - q.x) * 180 / Double.pi
            return (p, s, k < 1 ? (abs(a) < 90 ? 8 : -8) : 0)
        }
    }
    /// 그 시각까지 그은 선의 몫(0~1)
    func ringProgress(at t: Double) -> Double {
        guard let ring else { return 0 }
        if ring.traced {
            if case let .trace(_, _, start, dur) = flight { let k = min(1, max(0, (t - start) / dur)); return k * k * (3 - 2 * k) }
            return 1
        }
        if still { return 1 }
        let k = min(1, max(0, (t - ring.born - 0.1) / 0.62))
        return 1 - pow(1 - k, 3)
    }

    static let corner = 12.0
    /// 둥근 네모의 둘레(모서리 반지름 12)
    static func perimeter(_ r: CGRect) -> Double { 2 * (r.width + r.height) - 8 * corner + 2 * Double.pi * corner }
    /// 위 변의 가운데에서 시작해(신호등을 피한다) 시계 방향으로 d만큼 간 자리
    static func perimeterPoint(_ r: CGRect, at d0: Double) -> CGPoint {
        let c = corner, w = r.width - 2 * c, h = r.height - 2 * c, q = Double.pi * c / 2
        let segs: [(Double, (Double) -> CGPoint)] = [
            (w / 2, { CGPoint(x: r.midX + $0, y: r.minY) }),
            (q, { let a = -Double.pi / 2 + $0 / c; return CGPoint(x: r.maxX - c + c * cos(a), y: r.minY + c + c * sin(a)) }),
            (h, { CGPoint(x: r.maxX, y: r.minY + c + $0) }),
            (q, { let a = $0 / c; return CGPoint(x: r.maxX - c + c * cos(a), y: r.maxY - c + c * sin(a)) }),
            (w, { CGPoint(x: r.maxX - c - $0, y: r.maxY) }),
            (q, { let a = Double.pi / 2 + $0 / c; return CGPoint(x: r.minX + c + c * cos(a), y: r.maxY - c + c * sin(a)) }),
            (h, { CGPoint(x: r.minX, y: r.maxY - c - $0) }),
            (q, { let a = Double.pi + $0 / c; return CGPoint(x: r.minX + c + c * cos(a), y: r.minY + c + c * sin(a)) }),
            (w / 2, { CGPoint(x: r.minX + c + $0, y: r.minY) }),
        ]
        var d = max(0, d0)
        for (len, f) in segs { if d <= len { return f(d) }; d -= len }
        return CGPoint(x: r.midX, y: r.minY)
    }
    /// 위 변의 가운데에서 시작하는 둥근 네모(선을 긋는 순서와 같다)
    static func ringPath(_ r: CGRect, radius: Double) -> Path {
        var p = Path()
        let c = radius
        p.move(to: CGPoint(x: r.midX, y: r.minY))
        p.addLine(to: CGPoint(x: r.maxX - c, y: r.minY))
        p.addArc(center: CGPoint(x: r.maxX - c, y: r.minY + c), radius: c, startAngle: .degrees(-90), endAngle: .degrees(0), clockwise: false)
        p.addLine(to: CGPoint(x: r.maxX, y: r.maxY - c))
        p.addArc(center: CGPoint(x: r.maxX - c, y: r.maxY - c), radius: c, startAngle: .degrees(0), endAngle: .degrees(90), clockwise: false)
        p.addLine(to: CGPoint(x: r.minX + c, y: r.maxY))
        p.addArc(center: CGPoint(x: r.minX + c, y: r.maxY - c), radius: c, startAngle: .degrees(90), endAngle: .degrees(180), clockwise: false)
        p.addLine(to: CGPoint(x: r.minX, y: r.minY + c))
        p.addArc(center: CGPoint(x: r.minX + c, y: r.minY + c), radius: c, startAngle: .degrees(180), endAngle: .degrees(270), clockwise: false)
        p.closeSubpath()
        return p
    }
}

// MARK: 창의 자리 표시

extension View {
    /// 안내가 짚는 자리의 창 좌표를 남긴다
    func guideSpot(_ key: String, _ model: ZoomModel) -> some View {
        onGeometryChange(for: CGRect.self) { $0.frame(in: .named("apisWin")) } action: { model.guideRects[key] = $0 }
    }
    /// 안내가 아직 열지 않은 자리는 흐리게 숨는다(자리는 그대로)
    func guideRegion(_ region: GuideRegion, _ model: ZoomModel) -> some View {
        modifier(GuideRegionHide(region: region, model: model))
    }
}

struct GuideRegionHide: ViewModifier {
    let region: GuideRegion
    let model: ZoomModel
    func body(content: Content) -> some View {
        Group {
            if let guide = model.guide {
                let off = guide.hidden.contains(region)
                content.opacity(off ? 0 : 1).blur(radius: off ? 6 : 0).allowsHitTesting(!off)
                    .animation(guide.still ? nil : .easeOut(duration: 0.55), value: off)
            } else {
                content
            }
        }
        .guideSpot(region.rawValue, model)
    }
}

// MARK: 그림

/// 안내 층: 날아다니는 마크, 빛의 선, 마크 옆의 말
struct GuideLayer: View {
    let model: ZoomModel
    let guide: Guide
    @Environment(\.openWindow) private var openWindow
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        TimelineView(.animation(minimumInterval: 1.0 / 60)) { tl in
            let t = tl.date.timeIntervalSinceReferenceDate
            let (p, s, tilt) = guide.pose(at: t)
            ZStack(alignment: .topLeading) {
                if let ring = guide.ring {
                    let pad = ring.traced ? 0.0 : 6.0, box = ring.rect.insetBy(dx: -pad, dy: -pad)
                    Guide.ringPath(box, radius: ring.traced ? Guide.corner : 10)
                        .trimmedPath(from: 0, to: guide.ringProgress(at: t))
                        .stroke(Tok.beam, style: StrokeStyle(lineWidth: 1.8, lineCap: .round, lineJoin: .round))
                        .shadow(color: Tok.beam.color(scheme), radius: 3)
                        .transition(.opacity)
                }
                if guide.flyShown {
                    CreatureView(mood: guide.mood, seed: 7, hops: guide.hops, hotFace: guide.hot.flatMap { $0 >= 0 ? $0 : nil }, gaze: guide.gaze,
                                 lit: guide.lit, coreLit: guide.coreLit || guide.hot == -1)
                        .frame(width: 54, height: 54)
                        .background(alignment: .bottom) {
                            Ellipse().fill(Tok.fg.color(scheme).opacity(0.12)).frame(width: 31, height: 5.4).blur(radius: 4).offset(y: 4)
                        }
                        .rotationEffect(.degrees(tilt))
                        .scaleEffect(s)
                        .position(p)
                        .allowsHitTesting(false)
                }
                if let talk = guide.talk {
                    GuideTalk(talk: talk, now: t)
                        .id(talk.id)
                        .offset(x: talk.anchor.x, y: talk.anchor.y)
                        .transition(.opacity)
                }
            }
        }
        .onAppear { guide.openPair = { openWindow(id: "pair") } }
    }
}

/// 마크 옆의 말: 제목은 낱말마다 흐림이 걷히며 나타나고(받침 물음과 같은 움직임), 덧말과 고를 것이 뒤따른다
struct GuideTalk: View {
    let talk: Guide.Talk
    let now: Double
    @State private var chosen: Set<Int> = []
    @State private var done = false

    private func ease(_ x: Double) -> Double { let k = min(1, max(0, x)); return 1 - pow(1 - k, 3) }

    var body: some View {
        let age = NSWorkspace.shared.accessibilityDisplayShouldReduceMotion ? 10 : now - talk.born
        let width = talk.small ? 300.0 : 380.0
        let size = talk.small ? 15.0 : 19.0
        VStack(alignment: .leading, spacing: 0) {
            let words = talk.main.split(separator: " ").map(String.init)
            FlowWords(width: width) {
                ForEach(Array(words.enumerated()), id: \.offset) { i, w in
                    let k = ease((age - 0.05 - Double(i) * 0.06) / 0.55)
                    Text(w + (i < words.count - 1 ? " " : ""))
                        .font(.system(size: size, weight: .semibold)).tracking(talk.small ? -0.07 : -0.23)
                        .foregroundStyle(Tok.fg).fixedSize()
                        .opacity(k).blur(radius: 7 * (1 - k)).offset(y: 5 * (1 - k))
                }
            }
            .frame(width: width, alignment: .leading)
            if !talk.sub.isEmpty {
                Text(talk.sub).font(.system(size: talk.small ? 13 : 14)).foregroundStyle(Tok.sub)
                    .padding(.top, 3).opacity(ease((age - 0.35) / 0.4))
            }
            if !talk.options.isEmpty {
                let k = ease((age - 0.45) / 0.45)
                PicksView(spec: AskSpec(kind: "pick", question: talk.main, options: talk.options, recommend: talk.recommend), chosen: chosen, width: width,
                          onPick: { i in
                              guard !done else { return }
                              done = true; chosen = [i]
                              Task { @MainActor in try? await Task.sleep(for: .milliseconds(380)); talk.onPick(i) }
                          }, disabled: talk.disabled, logos: talk.logos)
                    .padding(.top, 14).opacity(k).offset(y: 6 * (1 - k))
            }
            if let next = talk.next {
                Button { guard !done else { return }; done = true; talk.onNext() } label: {
                    Text(next).font(.system(size: 13)).foregroundStyle(Tok.accentText).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .padding(.top, 6)
                .opacity(ease((age - 0.9) / 0.3))
            }
        }
        .frame(width: width, alignment: .leading)
    }
}
