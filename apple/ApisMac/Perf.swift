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

    /// CPU 시간(초): 사용자 + 시스템
    static func cpuTime() -> Double {
        var u = rusage()
        getrusage(RUSAGE_SELF, &u)
        return Double(u.ru_utime.tv_sec) + Double(u.ru_utime.tv_usec) / 1e6 + Double(u.ru_stime.tv_sec) + Double(u.ru_stime.tv_usec) / 1e6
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
