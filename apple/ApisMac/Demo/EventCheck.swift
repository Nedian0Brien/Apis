import AppKit
import SwiftUI

#if APIS_DEMO

/// `-eventcheck 1`: 실제 창에 합성 마우스 이벤트를 넣어(window.sendEvent, 포인터는 움직이지 않는다) 누르기가 뷰 층에서 받히는지 확인하고 끝낸다.
/// 창은 1440×900으로 맞춘다. 확인할 것: 작업대 도구 줄, 댓글 도구로 단추 가리키기, 바닥 끌기, 이름표의 고정 단추, 제목 줄 탭,
/// 사이드바의 「상태별」·「칸반으로 보기」, 칸반의 카드 들어가기, 신호등 자리.
@MainActor
enum EventCheck {
    nonisolated(unsafe) static var out = ""
    nonisolated static func log(_ s: String) {
        out += s + "\n"
        let path = UserDefaults.standard.string(forKey: "eventcheck") ?? "/dev/null"
        try? out.write(toFile: path, atomically: true, encoding: .utf8)
    }
    static func run(_ initial: ZoomModel) {
        log("시작")
        Task { @MainActor in
            // 화면에 붙은 모델(WheelInput이 onAppear에서 받는다)을 쓴다
            for _ in 0..<40 where WheelInput.shared.model == nil { try? await Task.sleep(for: .seconds(0.25)) }
            guard let model = WheelInput.shared.model else { log("화면의 모델 없음: 창이 나타나지 않음"); exit(1) }
            var found: NSWindow?
            for _ in 0..<40 {
                try? await Task.sleep(for: .seconds(0.25))
                found = NSApp.windows.first { $0.contentView != nil && $0.className.contains("SwiftUI") || $0.title == "Apis 프로토타입" }
                if found != nil { break }
            }
            log("창: \(NSApp.windows.map { "\($0.className) \($0.title) visible \($0.isVisible)" })")
            guard let window = found else { log("창 없음"); exit(1) }
            window.setContentSize(NSSize(width: 1440, height: 900))
            try? await Task.sleep(for: .seconds(0.6))
            let H = window.contentView?.frame.height ?? 900
            let size = CGSize(width: window.contentView?.frame.width ?? 1440, height: H)
            log("창 크기 \(Int(size.width))×\(Int(H))")
            func ev(_ type: NSEvent.EventType, _ x: Double, _ y: Double) {
                let e = NSEvent.mouseEvent(with: type, location: NSPoint(x: x, y: H - y), modifierFlags: [], timestamp: ProcessInfo.processInfo.systemUptime,
                                           windowNumber: window.windowNumber, context: nil, eventNumber: 0, clickCount: 1, pressure: type == .leftMouseUp ? 0 : 1)
                // 메인 큐에서 보낸다(SwiftUI의 누르기 판정이 메인 큐를 확인한다)
                if let e { DispatchQueue.main.async { window.sendEvent(e) } }
            }
            func click(_ x: Double, _ y: Double) async { ev(.leftMouseDown, x, y); try? await Task.sleep(for: .milliseconds(60)); ev(.leftMouseUp, x, y); try? await Task.sleep(for: .milliseconds(400)) }
            func drag(_ x0: Double, _ y0: Double, _ x1: Double, _ y1: Double) async {
                ev(.leftMouseDown, x0, y0)
                for i in 1...8 { try? await Task.sleep(for: .milliseconds(30)); ev(.leftMouseDragged, x0 + (x1 - x0) * Double(i) / 8, y0 + (y1 - y0) * Double(i) / 8) }
                ev(.leftMouseUp, x1, y1); try? await Task.sleep(for: .milliseconds(400))
            }
            func say(_ s: String) { log("— " + s) }

            if let b = window.standardWindowButton(.closeButton), let z = window.standardWindowButton(.zoomButton) {
                let r1 = b.convert(b.bounds, to: nil), r3 = z.convert(z.bounds, to: nil)
                say("신호등(창 좌표, 위 기준): 닫기 x \(Int(r1.minX))~\(Int(r1.maxX)) y \(Int(H - r1.maxY))~\(Int(H - r1.minY)), 키우기 끝 x \(Int(r3.maxX)). 시안의 동그라미 자리: x 18~70, y 16~28")
            }
            model.snap(to: 1); try? await Task.sleep(for: .seconds(1.0))
            say("확대 \(model.zoom), 오른쪽 탭 \(model.rightTab), 티켓 \(model.currentName), 창 \(window.frame), 화면 \(window.screen?.frame ?? .zero), 키 창 \(window.isKeyWindow)")
            for pt in [(1150.0, 22.0), (188.0, 205.0), (939.0, 864.0)] {
                let v = window.contentView?.hitTest(NSPoint(x: pt.0, y: H - pt.1))
                say("hitTest \(pt): \(v.map { String(describing: type(of: $0)) } ?? "nil"), 창 크기 \(window.contentView?.frame.size ?? .zero)")
            }
            await click(1150, 22)
            say("(먼저) 제목 줄의 「변경」 탭 → \(model.rightTab)")
            await click(810, 22)
            say("(먼저) 「작업대」 탭 → \(model.rightTab)")
            // 도구 줄: 가운데 정렬, 단추 34, 사이 2, 안쪽 4. 폭 436
            let paneX = 760.0, paneW = size.width - 760, barX = paneX + (paneW - 436) / 2, barY = H - 14 - 22.0
            await click(barX + 4 + 17 + 36, barY)
            say("도구 줄의 댓글 단추 → 도구 \(model.bench.tool)")
            let s = model.benchState(size, at: Date())
            let cam = Bench.camera(s, at: Date().timeIntervalSinceReferenceDate)
            if let web = s.order.compactMap({ s.items[$0] }).first(where: { $0.kind == .web }), let b = web.spot("btn") {
                let x = paneX + cam.x + (web.x + b.midX) * cam.s, y = 44 + cam.y + (web.y + b.midY) * cam.s
                let before = s.order.count
                await click(x, y)
                let s2 = model.benchState(size, at: Date())
                say("단추를 누름 → 놓인 것 \(before) → \(s2.order.count), 고쳐 쓰는 중 \(model.bench.editing ?? "-"), 화살표 \(s2.conns.last.map { "\($0.a)→\($0.b) \($0.spot ?? "")" } ?? "-")")
                if let id = model.bench.editing { model.benchCommit(id, "단추 색도 바꿀까?") }
                // 고정 단추: 이름표 오른쪽 끝
                await click(paneX + cam.x + (web.x + Bench.sheetW - 14) * cam.s, 44 + cam.y + (web.y - 14) * cam.s)
                let s3 = model.benchState(size, at: Date())
                say("고정 단추 → 고정 \(s3.items[web.id]?.pinned == true)")
                await click(paneX + paneW - 16 - 14, H - 74 - 14)
            }
            let c0 = Bench.camera(model.benchState(size, at: Date()), at: Date().timeIntervalSinceReferenceDate)
            await drag(1380, H - 260, 1280, H - 340)
            let c1 = Bench.camera(model.benchState(size, at: Date()), at: Date().timeIntervalSinceReferenceDate)
            say("빈 곳 끌기 → 카메라 \(Int(c0.x)),\(Int(c0.y)) → \(Int(c1.x)),\(Int(c1.y)), 다시 그리기 남은 시간 \(String(format: "%.1f", max(0, model.bench.busyUntil - Date().timeIntervalSinceReferenceDate)))초")
            await click(1150, 22)
            say("제목 줄의 「변경」 탭 → \(model.rightTab)")
            await click(810, 22)
            say("「작업대」 탭 → \(model.rightTab)")
            await click(188, 205)
            say("사이드바 「상태별」 → 상태별 \(model.groupByState)")
            await click(70, 93)
            try? await Task.sleep(for: .seconds(1.0))
            say("사이드바 「칸반으로 보기」 → 확대 \(String(format: "%.2f", model.zoom))")
            let sw = WindowView.sideWidth(model, size, board: true)
            let layout = KanbanLayout(tickets: model.ticketRows, size: CGSize(width: size.width - sw, height: size.height))
            if let card = layout.card(model.currentName) {
                await click(sw + card.rect.midX, KanbanLayout.top + card.rect.midY)
                try? await Task.sleep(for: .seconds(1.0))
                say("칸반에서 지금 보는 티켓 카드를 누름 → 확대 \(String(format: "%.2f", model.zoom))")
            }
            // 다른 카드, 끝남의 줄, 사이드바의 티켓 줄
            model.snap(to: 0); try? await Task.sleep(for: .seconds(1.0))
            let lay2 = KanbanLayout(tickets: model.ticketRows, size: CGSize(width: size.width - sw, height: size.height))
            if let c = lay2.card("가격 페이지 정리") {
                await click(sw + c.rect.midX, KanbanLayout.top + c.rect.midY); try? await Task.sleep(for: .seconds(1.0))
                say("칸반에서 「가격 페이지 정리」 카드를 누름 → \(model.currentName), 확대 \(String(format: "%.2f", model.zoom)), 받침 일하는 중 \(model.dockState(at: Date()).working)")
            }
            model.snap(to: 0); try? await Task.sleep(for: .seconds(1.0))
            let lay3 = KanbanLayout(tickets: model.ticketRows, size: CGSize(width: size.width - sw, height: size.height))
            if let d = lay3.dones.first(where: { $0.0.name == "다크 모드 색 맞추기" }) {
                await click(sw + d.1.midX, KanbanLayout.top + d.1.midY); try? await Task.sleep(for: .seconds(1.0))
                say("칸반에서 끝남 줄 「다크 모드 색 맞추기」를 누름 → \(model.currentName), 확대 \(String(format: "%.2f", model.zoom))")
            }
            if model.groupByState { await click(70, 205) }
            await click(100, 342)
            say("사이드바의 「응답 캐시 추가」 줄을 누름 → \(model.currentName)")
            exit(0)
        }
    }
}

#endif
