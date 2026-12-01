import ApisProtocol
import ApisSync
import SwiftUI
import VisionKit

// MARK: 색

enum PhoneTok {
    static func tint(_ c: PhoneModel.Column) -> Color {
        switch c {
        case .ask: Color(red: 0.76, green: 0.58, blue: 0.29)
        case .new: Color(red: 0.31, green: 0.56, blue: 0.38)
        case .run: Color(red: 0.36, green: 0.53, blue: 0.76)
        case .idle: Color(red: 0.40, green: 0.45, blue: 0.56)
        case .done: Color.secondary
        }
    }
    static let bubble = Color(.secondarySystemBackground)
    static let card = Color(.systemBackground)
    static let line = Color(.separator)
}

/// 육각형 마크(Apis의 점). 상태 색을 띤다.
struct HexDot: View {
    var color: Color
    var size: CGFloat = 12
    var body: some View {
        Image(systemName: "hexagon.fill").font(.system(size: size)).foregroundStyle(color)
    }
}

// MARK: 처음 화면

struct PhoneRoot: View {
    @Bindable var model: PhoneModel

    var body: some View {
        Group {
            if model.store == nil { PairView(model: model) } else { TicketsSplit(model: model) }
        }
        .onOpenURL { url in model.pair(url.absoluteString) }
    }
}

/// 페어링: Mac의 「iPhone·iPad 연결…」에 뜬 QR을 찍거나 주소를 붙여 넣는다.
struct PairView: View {
    @Bindable var model: PhoneModel
    @State private var text = ""
    @State private var scanning = false

    var body: some View {
        VStack(spacing: 22) {
            Spacer()
            HexDot(color: .accentColor, size: 54)
            Text("Apis").font(.system(size: 30, weight: .semibold))
            Text("Mac의 Apis에서 「iPhone·iPad 연결…」을 열고 QR을 찍는다")
                .font(.subheadline).foregroundStyle(.secondary).multilineTextAlignment(.center)
            if DataScannerViewController.isSupported {
                Button { scanning = true } label: {
                    Label("QR 찍기", systemImage: "qrcode.viewfinder").frame(maxWidth: 280).padding(.vertical, 6)
                }
                .buttonStyle(.borderedProminent)
            }
            HStack {
                TextField("apis://pair/#offer=…", text: $text)
                    .textInputAutocapitalization(.never).autocorrectionDisabled()
                    .font(.system(.footnote, design: .monospaced))
                Button("연결") { model.pair(text) }.disabled(text.isEmpty)
            }
            .padding(12)
            .background(PhoneTok.bubble, in: RoundedRectangle(cornerRadius: 12))
            .frame(maxWidth: 420)
            if let e = model.pairError { Text(e).font(.footnote).foregroundStyle(.red) }
            Spacer()
        }
        .padding(24)
        .sheet(isPresented: $scanning) {
            QRScanner { code in scanning = false; model.pair(code) }.ignoresSafeArea()
        }
    }
}

struct QRScanner: UIViewControllerRepresentable {
    let found: (String) -> Void
    func makeUIViewController(context: Context) -> DataScannerViewController {
        let vc = DataScannerViewController(recognizedDataTypes: [.barcode(symbologies: [.qr])], isHighlightingEnabled: true)
        vc.delegate = context.coordinator
        try? vc.startScanning()
        return vc
    }
    func updateUIViewController(_ vc: DataScannerViewController, context: Context) {}
    func makeCoordinator() -> Coordinator { Coordinator(found: found) }
    final class Coordinator: NSObject, DataScannerViewControllerDelegate {
        let found: (String) -> Void
        init(found: @escaping (String) -> Void) { self.found = found }
        func dataScanner(_ s: DataScannerViewController, didAdd items: [RecognizedItem], allItems: [RecognizedItem]) {
            for case .barcode(let b) in items { if let v = b.payloadStringValue, v.contains("offer=") { found(v); return } }
        }
    }
}

// MARK: 티켓

struct TicketsSplit: View {
    @Bindable var model: PhoneModel
    @State private var selected: String?
    @State private var creating = false

    var body: some View {
        NavigationSplitView {
            List(selection: $selected) {
                if !model.connected {
                    Label("Mac에 붙는 중", systemImage: "antenna.radiowaves.left.and.right").foregroundStyle(.secondary)
                }
                ForEach(PhoneModel.Column.allCases) { col in
                    let rows = model.rows.filter { $0.column == col }
                    if !rows.isEmpty {
                        Section {
                            ForEach(rows) { r in TicketRowView(row: r).tag(r.id) }
                        } header: {
                            HStack(spacing: 6) { Circle().fill(PhoneTok.tint(col)).frame(width: 7, height: 7); Text(col.title); Text("\(rows.count)").foregroundStyle(.secondary) }
                        }
                    }
                }
            }
            .navigationTitle("Apis")
            .toolbar {
                ToolbarItem(placement: .primaryAction) { Button { creating = true } label: { Image(systemName: "plus") }.disabled(!model.connected) }
                ToolbarItem(placement: .topBarLeading) {
                    Menu { Button("페어링 해제", role: .destructive) { model.unpair() } } label: { Image(systemName: "ellipsis.circle") }
                }
            }
        } detail: {
            if let id = selected { ChatScreen(model: model, id: id).id(id) }
            else { Text("티켓을 고른다").foregroundStyle(.secondary) }
        }
        .sheet(isPresented: $creating) { NewTicketSheet(model: model) { id in creating = false; if let id { selected = id } } }
        // 확인용: `-open <제목 일부>`로 그 티켓을 연다
        .task {
            guard let want = UserDefaults.standard.string(forKey: "open") else { return }
            for _ in 0..<40 {
                if let r = model.rows.first(where: { $0.title.contains(want) }) { selected = r.id; return }
                try? await Task.sleep(for: .milliseconds(300))
            }
        }
    }
}

struct TicketRowView: View {
    let row: PhoneModel.Row
    var body: some View {
        HStack(alignment: .top, spacing: 10) {
            HexDot(color: PhoneTok.tint(row.column)).padding(.top, 3)
            VStack(alignment: .leading, spacing: 3) {
                Text(row.title).font(.body.weight(.medium)).lineLimit(2)
                if !row.line.isEmpty { Text(row.line).font(.subheadline).foregroundStyle(.secondary).lineLimit(2) }
                HStack(spacing: 6) {
                    Text(row.project).font(.caption.monospaced())
                    Text(row.when).font(.caption)
                }
                .foregroundStyle(.tertiary)
            }
        }
        .padding(.vertical, 3)
    }
}

// MARK: 대화

struct ChatScreen: View {
    @Bindable var model: PhoneModel
    let id: String
    @State private var draft = ""
    @State private var open: Set<String> = []

    var body: some View {
        let turns = model.turns(id)
        let running = model.running(id)
        VStack(spacing: 0) {
            ScrollViewReader { proxy in
                ScrollView {
                    LazyVStack(alignment: .leading, spacing: 16) {
                        ForEach(turns) { t in turnView(t, last: t.id == turns.last?.id) }
                        if running { ProgressView().padding(.leading, 4) }
                        Color.clear.frame(height: 1).id("end")
                    }
                    .padding(16)
                }
                .defaultScrollAnchor(.bottom)
                .onChange(of: turns.count + (turns.last?.steps.count ?? 0)) { _, _ in withAnimation { proxy.scrollTo("end", anchor: .bottom) } }
            }
            if let p = model.store?.permissions[id]?.first {
                PermissionCard(model: model, id: id, request: p)
                    // 확인용: `-allow YES`면 화면에 뜬 허가를 허락 단추와 같은 길로 답한다
                    .task(id: p.id) {
                        guard UserDefaults.standard.bool(forKey: "allow") else { return }
                        try? await Task.sleep(for: .seconds(2))
                        model.answer(id, allow: true)
                    }
            }
            inputBar(running)
        }
        .navigationTitle(model.rows.first { $0.id == id }?.title ?? "")
        .navigationBarTitleDisplayMode(.inline)
        .onAppear { model.open(id) }
        // 확인용: `-say <글>`을 한 번 보낸다
        .task {
            guard let text = UserDefaults.standard.string(forKey: "say"), !UserDefaults.standard.bool(forKey: "said") else { return }
            try? await Task.sleep(for: .seconds(2))
            model.send(id, text)
        }
    }

    @ViewBuilder private func turnView(_ t: Turn, last: Bool) -> some View {
        VStack(alignment: .leading, spacing: 10) {
            if !t.request.isEmpty {
                HStack { Spacer(minLength: 40); Text(t.request).padding(.horizontal, 14).padding(.vertical, 9).background(PhoneTok.bubble, in: RoundedRectangle(cornerRadius: 16)) }
            }
            let tools = t.tools
            if !tools.isEmpty {
                Button { if open.contains(t.id) { open.remove(t.id) } else { open.insert(t.id) } } label: {
                    HStack(spacing: 6) {
                        Image(systemName: open.contains(t.id) || (last && !t.done) ? "chevron.down" : "chevron.right").font(.caption2)
                        Text("도구 \(tools.count)회" + (t.time.isEmpty ? "" : " · " + t.time) + (t.done ? "" : " · 일하는 중"))
                    }
                    .font(.footnote).foregroundStyle(.secondary)
                }
                .buttonStyle(.plain)
            }
            if open.contains(t.id) || (last && !t.done) {
                ForEach(t.process) { step in
                    switch step {
                    case .say(_, let text): Text(text).font(.callout).foregroundStyle(.secondary)
                    case .user(_, let text): HStack { Spacer(minLength: 40); Text(text).font(.callout).padding(8).background(PhoneTok.bubble, in: RoundedRectangle(cornerRadius: 12)) }
                    case .tool(let s): ToolLine(step: s)
                    }
                }
            }
            if let answer = t.answer { Text(answer).textSelection(.enabled) }
        }
    }

    private func inputBar(_ running: Bool) -> some View {
        HStack(alignment: .bottom, spacing: 8) {
            TextField(running ? "지금 끼워 넣을 말" : "무엇을 할까요?", text: $draft, axis: .vertical)
                .lineLimit(1...6)
                .padding(.horizontal, 12).padding(.vertical, 9)
                .background(PhoneTok.bubble, in: RoundedRectangle(cornerRadius: 18))
            if running && draft.isEmpty {
                Button { model.stop(id) } label: { Image(systemName: "stop.fill").frame(width: 36, height: 36) }
                    .buttonStyle(.bordered).clipShape(Circle())
            } else {
                Button {
                    let text = draft.trimmingCharacters(in: .whitespacesAndNewlines)
                    guard !text.isEmpty else { return }
                    draft = ""
                    model.send(id, text)
                } label: { Image(systemName: "arrow.up").frame(width: 36, height: 36) }
                    .buttonStyle(.borderedProminent).clipShape(Circle())
                    .disabled(draft.trimmingCharacters(in: .whitespaces).isEmpty)
            }
        }
        .padding(.horizontal, 12).padding(.vertical, 8)
        .background(.bar)
    }
}

struct ToolLine: View {
    let step: ToolStep
    var body: some View {
        HStack(spacing: 8) {
            Text(step.name).font(.caption.weight(.semibold)).foregroundStyle(step.ok ? Color.secondary : Color.red)
            Text(step.target).font(.caption.monospaced()).lineLimit(1).truncationMode(.middle)
            if let a = step.added, let r = step.removed {
                Text("+\(a)").font(.caption.monospaced()).foregroundStyle(.green)
                Text("−\(r)").font(.caption.monospaced()).foregroundStyle(.red)
            } else if !step.summary.isEmpty {
                Text(step.summary).font(.caption).foregroundStyle(.tertiary).lineLimit(1)
            }
            Spacer(minLength: 0)
        }
        .padding(.horizontal, 10).padding(.vertical, 7)
        .background(RoundedRectangle(cornerRadius: 10).strokeBorder(PhoneTok.line))
    }
}

/// 실행 허가와 결정 요청
struct PermissionCard: View {
    @Bindable var model: PhoneModel
    let id: String
    let request: PermissionRequest
    @State private var picks: [String: String] = [:]
    @State private var reason = ""

    var body: some View {
        VStack(alignment: .leading, spacing: 10) {
            if request.kind == "question", let qs = request.input?["questions"]?.arrayValue {
                ForEach(Array(qs.enumerated()), id: \.offset) { _, q in
                    let header = q["header"]?.stringValue ?? q["question"]?.stringValue ?? ""
                    Text(q["question"]?.stringValue ?? "").font(.subheadline.weight(.semibold))
                    ForEach(q["options"]?.arrayValue ?? [], id: \.self) { o in
                        let label = o["label"]?.stringValue ?? ""
                        Button { picks[header] = label } label: {
                            HStack {
                                Image(systemName: picks[header] == label ? "largecircle.fill.circle" : "circle")
                                VStack(alignment: .leading) {
                                    Text(label)
                                    if let d = o["description"]?.stringValue { Text(d).font(.caption).foregroundStyle(.secondary) }
                                }
                                Spacer()
                            }
                        }
                        .buttonStyle(.plain)
                    }
                }
                Button("답하기") { model.answerQuestion(id, answers: picks) }
                    .buttonStyle(.borderedProminent).disabled(picks.count < qs.count)
            } else {
                Text(request.kind == "plan" ? "이 계획대로 진행할까요?" : "이 작업을 해도 될까요?").font(.subheadline.weight(.semibold))
                Text(code).font(.caption.monospaced()).padding(10).frame(maxWidth: .infinity, alignment: .leading)
                    .background(PhoneTok.bubble, in: RoundedRectangle(cornerRadius: 10))
                TextField("거절할 때 이유", text: $reason).font(.callout)
                HStack {
                    Button("허락") { model.answer(id, allow: true) }.buttonStyle(.borderedProminent)
                    if !(request.suggestions ?? []).isEmpty { Button("늘 허락") { model.answer(id, allow: true, always: true) }.buttonStyle(.bordered) }
                    Button("거절") { model.answer(id, allow: false, message: reason.isEmpty ? nil : reason) }.buttonStyle(.bordered)
                }
            }
        }
        .padding(14)
        .background(.regularMaterial, in: RoundedRectangle(cornerRadius: 16))
        .padding(.horizontal, 12).padding(.bottom, 6)
    }

    private var code: String {
        switch request.detail {
        case .shell(let d)?: d.command
        case .edit(let d)?: d.filePath
        case .write(let d)?: d.filePath
        case .read(let d)?: d.filePath
        case .fetch(let d)?: d.url
        case .plan(let d)?: d.text
        default: request.description ?? request.title ?? request.name
        }
    }
}

struct NewTicketSheet: View {
    @Bindable var model: PhoneModel
    let done: (String?) -> Void
    @State private var cwd = ""
    @State private var prompt = ""
    @State private var sending = false

    var body: some View {
        NavigationStack {
            Form {
                Picker("프로젝트", selection: $cwd) {
                    ForEach(model.projects, id: \.self) { p in Text(URL(fileURLWithPath: p).lastPathComponent).tag(p) }
                }
                TextField("무엇을 할까요?", text: $prompt, axis: .vertical).lineLimit(3...10)
            }
            .navigationTitle("새 티켓")
            .navigationBarTitleDisplayMode(.inline)
            .toolbar {
                ToolbarItem(placement: .cancellationAction) { Button("닫기") { done(nil) } }
                ToolbarItem(placement: .confirmationAction) {
                    Button("시키기") {
                        sending = true
                        Task { let id = await model.create(cwd: cwd, prompt: prompt); sending = false; done(id) }
                    }
                    .disabled(cwd.isEmpty || prompt.trimmingCharacters(in: .whitespaces).isEmpty || sending)
                }
            }
            .onAppear { if cwd.isEmpty { cwd = model.projects.first ?? "" } }
        }
    }
}
