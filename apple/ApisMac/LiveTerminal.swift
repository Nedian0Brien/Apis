import AppKit
import ApisSync
import SwiftTerm
import SwiftUI

/// 오른쪽 칸의 터미널: 티켓 폴더의 데몬 터미널에 붙는다. 그리기와 입력은 SwiftTerm이 맡는다.
@MainActor
@Observable
final class TerminalPaneData {
    var cwd = ""
    var terminals: [TerminalHub.Info] = []
    var current: String?
    var note: String?
    @ObservationIgnored let hub: TerminalHub
    init(hub: TerminalHub) { self.hub = hub }

    func use(cwd: String) {
        guard cwd != self.cwd else { return }
        self.cwd = cwd
        terminals = []
        current = nil
    }

    /// 그 폴더의 터미널을 받아 온다. 없으면 하나 만든다.
    func load() async {
        guard !cwd.isEmpty else { return }
        do {
            terminals = try await hub.list(cwd: cwd)
            if terminals.isEmpty { try await add() } else if current == nil || !terminals.contains(where: { $0.id == current }) { current = terminals.first?.id }
        } catch {
            note = error.localizedDescription
        }
    }

    func add() async throws {
        let t = try await hub.create(cwd: cwd, rows: 30, cols: 100)
        terminals.append(t)
        current = t.id
    }
}

struct LiveTermPane: View {
    @Bindable var data: TerminalPaneData
    var onPick: (CtxLine, String) -> Void = { _, _ in }
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 0) {
            PaneBar {
                // 셸이 하나면 이름은 칸의 탭이 이미 보이므로 셸 줄에는 두지 않는다. 여럿일 때만 칸 탭보다 한 단 약한 글자와 밑줄로 고른다(intent_panes-drag)
                if data.terminals.count > 1 {
                    ForEach(data.terminals) { t in
                        let on = t.id == data.current
                        Button { data.current = t.id } label: {
                            HStack(spacing: 6) {
                                SVGIcon(d: WinIcon.d("term")).frame(width: 12, height: 12)
                                Text(t.name).font(.mono(12.5)).monoTrack(12.5).lineLimit(1)
                            }
                            .foregroundStyle(on ? Tok.fg : Tok.muted)
                            .padding(.horizontal, 8).frame(height: 28)
                            .overlay(alignment: .bottom) {
                                if on { Capsule().fill(Tok.accent).frame(height: 2).padding(.horizontal, 8) }
                            }
                            .contentShape(Rectangle())
                        }
                        .buttonStyle(.plain)
                    }
                }
                Button { Task { try? await data.add() } } label: {
                    HStack(spacing: 5) {
                        SVGIcon(d: WinIcon.d("plus")).frame(width: 13, height: 13)
                        if data.terminals.count <= 1 { Text("셸").font(.system(size: 12.5)) }
                    }
                    .foregroundStyle(Tok.muted).padding(.horizontal, 7).frame(height: 28).contentShape(Rectangle())
                }
                .buttonStyle(.plain)
                .help("셸 하나 더")
                Spacer(minLength: 0)
                if let id = data.current {
                    Button {
                        Task {
                            let lines = await data.hub.capture(id)
                            let tail = Array(lines.reversed().drop { $0.trimmingCharacters(in: .whitespaces).isEmpty }.reversed().suffix(40))
                            guard !tail.isEmpty else { return }
                            let name = data.terminals.first { $0.id == id }?.name ?? "터미널"
                            onPick(CtxLine(icon: "term", text: "출력 \(tail.count)줄", addr: name), tail.joined(separator: "\n"))
                        }
                    } label: { pickLabel }
                        .buttonStyle(.plain)
                }
                PaneNote(text: (data.cwd as NSString).lastPathComponent)
            }
            if let id = data.current {
                TerminalHost(hub: data.hub, terminalId: id, fg: Tok.fg.color(scheme), bg: Tok.panel.color(scheme))
                    .id(id)
                    .padding(.leading, 12).padding(.top, 8)
                    // 유리 위에 칸 폭 전체로 옅은 판을 깐다(Terminal.app의 반투명 바탕처럼). 바탕화면 색에 글자가 묻히지 않는다
                    .background(Tok.panel.color(scheme).opacity(0.6))
            } else if let note = data.note {
                Text(note).font(.system(size: 13)).foregroundStyle(Tok.muted).padding(20)
                Spacer(minLength: 0)
            } else {
                Spacer(minLength: 0)
            }
        }
        .task(id: data.cwd) { await data.load() }
    }
}

/// SwiftTerm의 TerminalView를 데몬 터미널 하나에 잇는다.
struct TerminalHost: NSViewRepresentable {
    let hub: TerminalHub
    let terminalId: String
    let fg: SwiftUI.Color
    let bg: SwiftUI.Color

    func makeCoordinator() -> Coordinator { Coordinator(hub: hub, terminalId: terminalId) }

    func makeNSView(context: Context) -> TerminalView {
        let view = TerminalView(frame: .init(x: 0, y: 0, width: 600, height: 400))
        view.terminalDelegate = context.coordinator
        view.font = NSFont.monospacedSystemFont(ofSize: 12.5, weight: .regular)
        view.nativeForegroundColor = NSColor(fg)
        // 기본 바탕은 투명하게 그려 오른쪽 칸의 유리가 비치게 한다(색은 반전 글자 등에 쓰이도록 그대로 둔다)
        view.nativeBackgroundColor = NSColor(bg).withAlphaComponent(0)
        view.caretColor = NSColor(fg)
        context.coordinator.attach(view)
        return view
    }

    func updateNSView(_ view: TerminalView, context: Context) {
        view.nativeForegroundColor = NSColor(fg)
        view.nativeBackgroundColor = NSColor(bg).withAlphaComponent(0)
    }

    static func dismantleNSView(_ view: TerminalView, coordinator: Coordinator) {
        coordinator.detach()
    }

    @MainActor
    final class Coordinator: NSObject, TerminalViewDelegate {
        let hub: TerminalHub
        let terminalId: String
        weak var view: TerminalView?
        private var unsubscribe: (() -> Void)?
        private var size: (rows: Int, cols: Int) = (30, 100)

        init(hub: TerminalHub, terminalId: String) {
            self.hub = hub
            self.terminalId = terminalId
        }

        func attach(_ view: TerminalView) {
            self.view = view
            Task {
                // 창에 놓여 크기가 정해진 뒤에 붙는다
                try? await Task.sleep(for: .milliseconds(120))
                do {
                    unsubscribe = try await hub.subscribe(terminalId, rows: size.rows, cols: size.cols) { [weak self] event in
                        self?.apply(event)
                    }
                    hub.resize(terminalId, rows: size.rows, cols: size.cols)
                    view.window?.makeFirstResponder(view)
                } catch {
                    view.feed(text: "\r\n터미널에 붙지 못했다: \(error.localizedDescription)\r\n")
                }
            }
        }

        func detach() {
            unsubscribe?()
            unsubscribe = nil
        }

        private func apply(_ event: TerminalHub.Event) {
            guard let view else { return }
            switch event {
            case .output(let data), .replayData(let data):
                view.feed(byteArray: ArraySlice([UInt8](data)))
            case .replayBegin:
                // 다시 그리기 전에 화면과 스크롤을 비운다
                view.feed(text: "\u{1b}c\u{1b}[3J")
            case .replayEnd:
                break
            }
        }

        nonisolated func send(source: TerminalView, data: ArraySlice<UInt8>) {
            let text = String(decoding: data, as: UTF8.self)
            Task { @MainActor in self.hub.input(self.terminalId, text) }
        }

        nonisolated func sizeChanged(source: TerminalView, newCols: Int, newRows: Int) {
            Task { @MainActor in
                guard newCols > 0, newRows > 0, (newRows, newCols) != (self.size.rows, self.size.cols) else { return }
                self.size = (newRows, newCols)
                self.hub.resize(self.terminalId, rows: newRows, cols: newCols)
            }
        }

        nonisolated func setTerminalTitle(source: TerminalView, title: String) {}
        nonisolated func hostCurrentDirectoryUpdate(source: TerminalView, directory: String?) {}
        nonisolated func scrolled(source: TerminalView, position: Double) {}
        nonisolated func requestOpenLink(source: TerminalView, link: String, params: [String: String]) {
            if let url = URL(string: link) { Task { @MainActor in NSWorkspace.shared.open(url) } }
        }
        nonisolated func bell(source: TerminalView) {}
        nonisolated func clipboardCopy(source: TerminalView, content: Data) {
            Task { @MainActor in
                NSPasteboard.general.clearContents()
                NSPasteboard.general.setString(String(decoding: content, as: UTF8.self), forType: .string)
            }
        }
        nonisolated func iTermContent(source: TerminalView, content: ArraySlice<UInt8>) {}
        nonisolated func rangeChanged(source: TerminalView, startY: Int, endY: Int) {}
    }
}
