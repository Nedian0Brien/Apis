import AppKit
import ApisSync

/// 성능을 잰다(확인용). 화면 갱신·동기화·배치 계산·타임라인 받기의 횟수와 걸린 시간을 모은다.
/// `-perfcheck <폴더> -livecwd <git 폴더> -forceActive YES`: 실제 티켓 하나를 일하게 하며 5초마다 잰 값을 쓴다.
@MainActor
enum Perf {
    static var on = UserDefaults.standard.string(forKey: "perfcheck") != nil
    static var syncs = 0, syncSeconds = 0.0
    static var layouts = 0, layoutSeconds = 0.0
    static var frames = 0
    /// 화면 조각마다 몸통(body)을 계산한 횟수(재생 확인용)
    static var bodies: [String: Int] = [:]
    @inline(__always) static func body(_ name: String) { if on { bodies[name, default: 0] += 1 } }

    static func measure<T>(_ add: (Double) -> Void, _ body: () -> T) -> T {
        guard on else { return body() }
        let t = CFAbsoluteTimeGetCurrent()
        let r = body()
        add(CFAbsoluteTimeGetCurrent() - t)
        return r
    }

    static func cpu() -> Double {
        let p = Process(); p.executableURL = URL(fileURLWithPath: "/bin/ps")
        p.arguments = ["-o", "%cpu=", "-p", String(ProcessInfo.processInfo.processIdentifier)]
        let pipe = Pipe(); p.standardOutput = pipe; try? p.run(); p.waitUntilExit()
        return Double(String(data: pipe.fileHandleForReading.readDataToEndOfFile(), encoding: .utf8)?.trimmingCharacters(in: .whitespacesAndNewlines) ?? "") ?? -1
    }

    /// 실행한 명령 수(백만). 코어 종류·클럭에 덜 흔들려 견주기에 낫다.
    static func instructions() -> Double {
        var info = rusage_info_v6()
        let r = withUnsafeMutablePointer(to: &info) { p in
            p.withMemoryRebound(to: rusage_info_t?.self, capacity: 1) { proc_pid_rusage(getpid(), RUSAGE_INFO_V6, $0) }
        }
        return r == 0 ? Double(info.ri_instructions) / 1e6 : 0
    }

    /// CPU 시간(초): 사용자 + 시스템
    static func cpuTime() -> Double {
        var u = rusage()
        getrusage(RUSAGE_SELF, &u)
        return Double(u.ru_utime.tv_sec) + Double(u.ru_utime.tv_usec) / 1e6 + Double(u.ru_stime.tv_sec) + Double(u.ru_stime.tv_usec) / 1e6
    }
}

/// 대화 칸만 재는 재생(데몬 없이): 긴 티켓(끝난 턴 25개 + 일하는 턴 하나)을 띄우고 2.6초마다 새 말이나 도구를 놓는다.
/// `-perfreplay <폴더> -forceActive YES -daemon ws://127.0.0.1:9/ws`: 놓는 구간과 쉬는 구간의 CPU·프레임을 5초마다 쓴다.
@MainActor
enum PerfReplay {
    /// 재생 중에는 데몬 동기화가 티켓을 덮어쓰지 않는다
    static let active = UserDefaults.standard.string(forKey: "perfreplay") != nil
    static func run(_ m: ZoomModel) {
        guard let dir = UserDefaults.standard.string(forKey: "perfreplay") else { return }
        Perf.on = true
        let words = "The module keeps a plain array of todo items and exposes add, remove, toggle and list helpers that never mutate their input, so every call returns a fresh array and the tests can compare snapshots directly without worrying about shared state between cases"
            .split(separator: " ").map(String.init)
        func say(_ n: Int, _ seed: Int) -> String { (0..<n).map { words[($0 + seed) % words.count] }.joined(separator: " ") }
        func tool(_ i: Int) -> ToolStep {
            switch i % 4 {
            case 0: ToolStep(kind: .read, name: "Read", target: "src/todo\(i).js", summary: "48줄", time: "0.2s",
                             out: (0..<6).map { CodeLine("", "export function f\($0)(list) { return list.map(x => x) }") })
            case 1: ToolStep(kind: .search, name: "Grep", target: "toggle", summary: "3곳", time: "0.1s",
                             hits: (0..<3).map { SearchHit(path: "src/todo.js", line: 10 + $0, before: "function ", match: "toggle", after: "(list, id) {") })
            case 2: ToolStep(kind: .edit, name: "Edit", target: "src/todo.js", added: 6, removed: 1, time: "0.3s",
                             diff: [CodeLine("h", "@@ 12"), CodeLine("d", "  return list"), CodeLine("a", "  return list.filter(Boolean)"), CodeLine("a", "}")])
            default: ToolStep(kind: .terminal, name: "Bash", target: "npm test", summary: "12 통과", time: "1.4s", code: 0, pass: 12, fail: 0,
                              out: (0..<5).map { CodeLine("", "✓ todo case \($0)") })
            }
        }
        var turns: [Turn] = (0..<(Int(UserDefaults.standard.string(forKey: "replayTurns") ?? "") ?? 25)).map { t in
            Turn(id: "r\(t)", request: say(18, t), time: "42s", tokens: "8.1k", [
                .say(say(30, t)), .tool(tool(t)), .tool(tool(t + 1)), .say(say(24, t + 3)), .tool(tool(t + 2)), .tool(tool(t + 3)), .say(say(60, t + 5)),
            ])
        }
        var live = Turn(id: "r25", request: say(20, 7), time: "", tokens: "", done: false, [.say(say(30, 2)), .tool(tool(0))])
        turns.append(live)
        func publish() {
            m.tickets = [Ticket(id: "replay", title: "재생", repo: "apis", state: .running, column: .working, lastLine: "", turns: turns)]
        }
        publish()
        var log: [String] = []
        let start = Date()
        func note(_ s: String) {
            let line = String(format: "%6.1f ", Date().timeIntervalSince(start)) + s
            print(line); log.append(line)
            try? log.joined(separator: "\n").write(toFile: dir + "/perf.txt", atomically: true, encoding: .utf8)
        }
        var last = (t: Date(), cpu: Perf.cpuTime(), frames: 0, layouts: 0, layoutS: 0.0, ins: Perf.instructions())
        var phase: [String: [(cpu: Double, fps: Double, ins: Double)]] = [:]
        func sample(_ label: String) {
            let now = Date(), dt = now.timeIntervalSince(last.t)
            let cpu = (Perf.cpuTime() - last.cpu) / dt * 100, frames = Double(Perf.frames - last.frames) / dt
            let ins = (Perf.instructions() - last.ins) / dt
            let layouts = Perf.layouts - last.layouts
            let layoutMs = layouts > 0 ? (Perf.layoutSeconds - last.layoutS) / Double(layouts) * 1000 : 0
            let nf = max(1, Perf.frames - last.frames)
            let per = Perf.bodies.sorted { $0.key < $1.key }.map { String(format: "%@ %.1f", $0.key, Double($0.value) / Double(nf)) }.joined(separator: ", ")
            Perf.bodies = [:]
            let runningRows = m.layout(in: m.boardSize == .zero ? CGSize(width: 1200, height: 900) : CGSize(width: m.boardSize.width + 300, height: m.boardSize.height), at: .distantFuture).turns.last?.rows.filter(\.running).count ?? 0
            note(String(format: "%@ CPU %5.1f%% · 명령 %6.0fM/s · 프레임 %4.0f/s · 배치 %.2fms · 실행 중 줄 %d · 프레임당 몸통: %@", label, cpu, ins, frames, layoutMs, runningRows, per))
            phase[label, default: []].append((cpu, frames, ins))
            last = (now, Perf.cpuTime(), Perf.frames, Perf.layouts, Perf.layoutSeconds, Perf.instructions())
        }
        Task { @MainActor in
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            try? await Task.sleep(for: .seconds(1.5))
            // 재는 동안 지나가는 포인터가 값을 흔들지 않게
            for w in NSApp.windows { w.ignoresMouseEvents = true }
            publish()
            m.ticketID = "replay"; m.resetFolding(); m.snap(to: 1); m.rightShown = false
            try? await Task.sleep(for: .seconds(2))
            sample("준비")
            for _ in 0..<2 { try? await Task.sleep(for: .seconds(5)); sample("쉼") }
            // 놓기: 말 → 도구 → 말 … (실제 markNew처럼 놓인 시각을 주고 그동안만 다시 그린다)
            var n = 2
            // 일을 시작한다: 마크가 받침을 떠나 대화 줄로 간다(그 사이를 찍는다)
            // 실제 전달처럼 받침이 들어간 뒤 일한다
            m.dock.trayShown = false; m.dock.question = ""
            m.dock.working = true
            var went = 0.0
            for (i, w) in [0.0, 0.15, 0.3, 0.5, 0.9].enumerated() {
                try? await Task.sleep(for: .seconds(w - went)); went = w
                WindowShot.write(dir + "/go-\(i).png")
            }
            let rounds = Int(UserDefaults.standard.string(forKey: "replayRounds") ?? "") ?? 6
            for r in 0..<rounds {
                for _ in 0..<2 {
                    let id = "r25-\(n)"
                    // 앞의 도구는 끝났다(markNew가 하듯 끝난 시각을 준다)
                    if let i = live.steps.indices.last, case .tool(var prev) = live.steps[i], prev.running {
                        prev.running = false; live.steps[i] = .tool(prev); m.landedAt[prev.id] = m.now
                    }
                    if n % 2 == 0 {
                        live.steps.append(.say(id: id, text: say(40, n)))
                        m.bornAt[id] = m.now
                        m.chatBusy(ChatMotion.sayDuration)
                    } else {
                        var t = tool(n); t.id = id; t.running = true
                        live.steps.append(.tool(t))
                        m.bornAt[id] = m.now
                        m.chatBusy(0.8)
                    }
                    n += 1
                    turns[turns.count - 1] = live
                    publish()
                    if r == 1 {
                        var slept = 0.0
                        for (i, w) in [0.15, 0.5, 1.0, 1.6].enumerated() {
                            try? await Task.sleep(for: .seconds(w - slept)); slept = w
                            WindowShot.write(dir + "/mid-\(n)-\(i).png")
                        }
                        try? await Task.sleep(for: .seconds(2.6 - slept))
                    } else { try? await Task.sleep(for: .seconds(2.6)) }
                }
                sample("놓기")
                _ = r
            }
            // 일하는 중이지만 새로 올 것이 없는 구간: 마크만 움직인다
            try? await Task.sleep(for: .seconds(1))
            sample("-")
            for _ in 0..<3 { try? await Task.sleep(for: .seconds(5)); sample("일함·쉼") }
            // 일을 마친다: 마크가 받침으로 돌아온다
            // 실제 마침처럼 받침이 다시 나온다
            m.liveWorking(false, finished: true)
            var slept = 0.0
            for (i, w) in [0.0, 0.1, 0.2, 0.3, 0.4, 0.55, 0.9].enumerated() {
                try? await Task.sleep(for: .seconds(w - slept)); slept = w
                WindowShot.write(dir + "/back-\(i).png")
            }
            WindowShot.write(dir + "/after.png")
            for _ in 0..<2 { try? await Task.sleep(for: .seconds(5)); sample("쉼(끝)") }
            for (k, v) in phase.sorted(by: { $0.key < $1.key }) where !v.isEmpty {
                let cpu = v.map(\.cpu).reduce(0, +) / Double(v.count), fps = v.map(\.fps).reduce(0, +) / Double(v.count)
                let ins = v.map(\.ins).reduce(0, +) / Double(v.count)
                note(String(format: "평균 %@: CPU %.1f%% · 명령 %.0fM/s · 프레임 %.0f/s (%d회)", k, cpu, ins, fps, v.count))
            }
            exit(0)
        }
    }
}

@MainActor
enum PerfCheck {
    static func run(_ m: ZoomModel) {
        let d = UserDefaults.standard
        guard let dir = d.string(forKey: "perfcheck") else { return }
        let live = m.live
        let cwd = d.string(forKey: "livecwd") ?? "/tmp/apis-dogfood"
        var log: [String] = []
        let start = Date()
        func note(_ s: String) {
            let line = String(format: "%6.1f ", Date().timeIntervalSince(start)) + s
            print(line); log.append(line)
            try? log.joined(separator: "\n").write(toFile: dir + "/perf.txt", atomically: true, encoding: .utf8)
        }
        var last = (t: Date(), cpu: Perf.cpuTime(), syncs: 0, syncS: 0.0, layouts: 0, layoutS: 0.0, frames: 0, fetches: 0, entries: 0, fetchS: 0.0)
        var phase: [String: [Double]] = [:]
        func sample(_ label: String) {
            let now = Date(), dt = now.timeIntervalSince(last.t)
            let cpu = (Perf.cpuTime() - last.cpu) / dt * 100
            let syncs = Perf.syncs - last.syncs, layouts = Perf.layouts - last.layouts, frames = Perf.frames - last.frames
            let fetches = live.store.fetchCount - last.fetches, entries = live.store.fetchEntries - last.entries
            let syncMs = syncs > 0 ? (Perf.syncSeconds - last.syncS) / Double(syncs) * 1000 : 0
            let layoutMs = layouts > 0 ? (Perf.layoutSeconds - last.layoutS) / Double(layouts) * 1000 : 0
            let fetchMs = fetches > 0 ? (live.store.fetchSeconds - last.fetchS) / Double(fetches) * 1000 : 0
            note(String(format: "%@ CPU %5.1f%% · 프레임 %4.0f/s · 동기화 %4.1f/s(%.2fms) · 배치 %5.0f/s(%.2fms) · 받기 %4.1f/s(%.0f줄, %.1fms)",
                        label, cpu, Double(frames) / dt, Double(syncs) / dt, syncMs, Double(layouts) / dt, layoutMs, Double(fetches) / dt,
                        fetches > 0 ? Double(entries) / Double(fetches) : 0, fetchMs))
            phase[label, default: []].append(cpu)
            last = (now, Perf.cpuTime(), Perf.syncs, Perf.syncSeconds, Perf.layouts, Perf.layoutSeconds, Perf.frames,
                    live.store.fetchCount, live.store.fetchEntries, live.store.fetchSeconds)
        }
        Task { @MainActor in
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            let end0 = Date().addingTimeInterval(15)
            while Date() < end0 { if case .connected = live.store.connection { break }; try? await Task.sleep(for: .milliseconds(200)) }
            m.settings["model"] = "Sonnet 5.5"; m.settings["perm"] = "고칠 때 묻지 않음"; m.settings["effort"] = "보통"
            live.addProject(cwd)
            try? await Task.sleep(for: .seconds(2))
            sample("준비")
            for _ in 0..<2 { try? await Task.sleep(for: .seconds(5)); sample("쉼(판)") }
            let before = Set(live.store.tickets.map(\.id))
            m.boardDock.text = """
            Read src/todo.js and test/todo.test.js, then explain in about 300 words how the module works and what tests would be worth adding. \
            Then add a `count(list)` function with a test, run `npm test`, and commit with the message "feat: count".
            """
            m.boardGive()
            var id: String?
            for _ in 0..<100 { id = live.store.tickets.first { !before.contains($0.id) }?.id; if id != nil { break }; try? await Task.sleep(for: .milliseconds(300)) }
            guard let id else { note("FAIL 티켓 없음"); exit(0) }
            m.select(ticket: id); m.snap(to: 1); m.rightShown = true; m.rightTab = "bench"
            sample("시작")
            let end = Date().addingTimeInterval(300)
            while Date() < end {
                try? await Task.sleep(for: .seconds(5))
                if let ask = m.dock.asking, ask.kind == "perm" { m.answerAsk("허락") }
                let st = live.store.agents[id]?.snapshot.status
                sample(st == "idle" ? "끝남" : "일함")
                if st == "idle", (live.store.permissions[id] ?? []).isEmpty { break }
            }
            for _ in 0..<3 { try? await Task.sleep(for: .seconds(5)); sample("쉼(대화)") }
            for (k, v) in phase.sorted(by: { $0.key < $1.key }) where v.count > 0 {
                note(String(format: "평균 %@: CPU %.1f%% (%d회)", k, v.reduce(0, +) / Double(v.count), v.count))
            }
            note("턴 \(m.ticket.turns.count), 타임라인 \(live.store.timelines[id]?.count ?? 0)줄")
            _ = try? await live.store.delete(id)
            exit(0)
        }
    }
}

/// 받침에 글을 칠 때 마크가 글자마다 반응하는지 찍는다(데몬 없이).
/// `-typecheck <폴더>`: 쉬는 동안 0.5초 간격 4장, 한 글자씩 칠 때 글자마다 2장(0.05초, 0.2초 뒤), 멈춘 뒤 0.5초 간격 4장.
@MainActor
enum TypeCheck {
    static func run(_ m: ZoomModel) {
        guard let dir = UserDefaults.standard.string(forKey: "typecheck") else { return }
        Task { @MainActor in
            try? FileManager.default.createDirectory(atPath: dir, withIntermediateDirectories: true)
            try? await Task.sleep(for: .seconds(2))
            for w in NSApp.windows { w.ignoresMouseEvents = true }
            m.snap(to: 1)
            try? await Task.sleep(for: .seconds(1.5))
            for i in 0..<4 { WindowShot.write(dir + "/a-idle-\(i).png"); try? await Task.sleep(for: .seconds(0.5)) }
            var text = ""
            for (i, ch) in "현재 맥 시스템".enumerated() {
                text.append(ch); m.typed(text)
                try? await Task.sleep(for: .seconds(0.05)); WindowShot.write(dir + "/b-key-\(i)-a.png")
                try? await Task.sleep(for: .seconds(0.15)); WindowShot.write(dir + "/b-key-\(i)-b.png")
                try? await Task.sleep(for: .seconds(0.2))
            }
            try? await Task.sleep(for: .seconds(0.6))
            for i in 0..<4 { WindowShot.write(dir + "/c-still-\(i).png"); try? await Task.sleep(for: .seconds(0.5)) }
            exit(0)
        }
    }
}
