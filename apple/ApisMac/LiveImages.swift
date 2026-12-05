import AppKit
import ApisSync
import SwiftUI
import UniformTypeIdentifiers

/// 받침에 붙인 그림 하나(새 티켓으로 갈 것)
struct BoardImage: Identifiable {
    let id = UUID()
    let image: AgentStore.Image
    let thumb: NSImage
}

/// 그림을 받침에 붙인다: 붙여넣기(⌘V)와 창에 끌어다 놓기. 판에서는 새 티켓과 함께, 티켓에서는 다음 요청과 함께 간다.
@MainActor
enum LiveImages {
    private static var installed = false

    /// ⌘V: 클립보드에 그림이나 파일이 있으면 받침에 붙인다(글만 있으면 글 붙여넣기 그대로).
    /// 키는 자판 위치(V)로 알아본다. 한글 입력 중에는 글자가 「ㅍ」로 와서 글자로는 알아보지 못한다.
    static func install(_ model: ZoomModel) {
        guard !installed else { return }
        installed = true
        NSEvent.addLocalMonitorForEvents(matching: .keyDown) { [weak model] e in
            guard let model, e.modifierFlags.intersection([.command, .shift, .option, .control]) == .command,
                  e.keyCode == 9 || e.charactersIgnoringModifiers == "v" else { return e }
            return paste(NSPasteboard.general, model: model) ? nil : e
        }
    }

    /// 클립보드에서 붙일 것을 꺼내 받침에 붙인다. 붙였으면 true
    @discardableResult
    static func paste(_ pb: NSPasteboard, model: ZoomModel) -> Bool {
        guard let found = read(pb) else { return false }
        for u in found.urls {
            if LiveFiles.isImage(u), let img = NSImage(contentsOf: u) { model.attachImage(img, name: u.lastPathComponent) } else { model.attachFile(u) }
        }
        if let img = found.image { model.attachImage(img, name: nil) }
        return true
    }

    /// 클립보드에서 붙일 것: Finder에서 복사한 파일(그림이든 아니든), 또는 그림 데이터.
    /// 그림 데이터는 클립보드의 첫 형식이 그림일 때만 본다. 글을 복사하면 앱이 글 형식을 먼저 두고 그림(PDF·미리보기)을 덧붙이기도 해서다.
    static func read(_ pb: NSPasteboard) -> (urls: [URL], image: NSImage?)? {
        if let urls = pb.readObjects(forClasses: [NSURL.self], options: [.urlReadingFileURLsOnly: true]) as? [URL], !urls.isEmpty {
            return (urls, nil)
        }
        guard let first = pb.types?.first, let t = UTType(first.rawValue), t.conforms(to: .image), !t.conforms(to: .pdf),
              let img = NSImage(pasteboard: pb) else { return nil }
        return ([], img)
    }

    /// 창에 끌어다 놓은 것에서 그림을 꺼낸다
    static func drop(_ providers: [NSItemProvider], model: ZoomModel) -> Bool {
        var took = false
        for p in providers {
            if p.hasItemConformingToTypeIdentifier(UTType.fileURL.identifier) {
                took = true
                _ = p.loadObject(ofClass: URL.self) { url, _ in
                    guard let url else { return }
                    // 그림이면 그림으로(보이는 것), 아니면 파일로 올린다
                    if LiveFiles.isImage(url), let img = NSImage(contentsOf: url) {
                        let name = url.lastPathComponent
                        Task { @MainActor in model.attachImage(img, name: name) }
                    } else {
                        Task { @MainActor in model.attachFile(url) }
                    }
                }
            } else if p.canLoadObject(ofClass: NSImage.self) {
                took = true
                _ = p.loadObject(ofClass: NSImage.self) { obj, _ in
                    guard let img = obj as? NSImage else { return }
                    Task { @MainActor in model.attachImage(img, name: nil) }
                }
            }
        }
        return took
    }

    /// 보낼 그림: 긴 변 2000px 안으로 줄이고 PNG로, 3.5MB가 넘으면 JPEG로.
    static func encode(_ ns: NSImage) -> (AgentStore.Image, CGSize)? {
        guard var cg = ns.cgImage(forProposedRect: nil, context: nil, hints: nil) else { return nil }
        let longest = max(cg.width, cg.height)
        if longest > 2000 {
            let k = 2000.0 / Double(longest)
            let w = Int(Double(cg.width) * k), h = Int(Double(cg.height) * k)
            guard let ctx = CGContext(data: nil, width: w, height: h, bitsPerComponent: 8, bytesPerRow: 0,
                                      space: CGColorSpace(name: CGColorSpace.sRGB)!, bitmapInfo: CGImageAlphaInfo.premultipliedLast.rawValue) else { return nil }
            ctx.interpolationQuality = .high
            ctx.draw(cg, in: CGRect(x: 0, y: 0, width: w, height: h))
            guard let scaled = ctx.makeImage() else { return nil }
            cg = scaled
        }
        let rep = NSBitmapImageRep(cgImage: cg)
        let size = CGSize(width: cg.width, height: cg.height)
        if let png = rep.representation(using: .png, properties: [:]), png.count <= 3_500_000 {
            return (AgentStore.Image(data: png.base64EncodedString(), mimeType: "image/png"), size)
        }
        guard let jpg = rep.representation(using: .jpeg, properties: [.compressionFactor: 0.85]) else { return nil }
        return (AgentStore.Image(data: jpg.base64EncodedString(), mimeType: "image/jpeg"), size)
    }
}

extension ZoomModel {
    func attachImage(_ ns: NSImage, name: String?) {
        guard let (img, size) = LiveImages.encode(ns) else { liveError("그림을 읽지 못했다"); return }
        let dims = "\(Int(size.width))×\(Int(size.height))"
        if zoom < 0.5 || ticketID.isEmpty {
            boardImages.append(BoardImage(image: img, thumb: ns))
            return
        }
        let count = picks.filter { $0.image != nil }.count + 1
        pick(CtxLine(icon: "image", text: name ?? "그림 \(count)", addr: dims), content: "", image: img)
    }
}

/// 판 아래 받침 위에 놓이는 붙인 그림들. 누르면 뺀다.
struct BoardImageStrip: View {
    let model: ZoomModel
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        HStack(spacing: 8) {
            ForEach(model.boardImages) { b in
                Button { model.boardImages.removeAll { $0.id == b.id } } label: {
                    Image(nsImage: b.thumb).resizable().scaledToFill()
                        .frame(width: 52, height: 52)
                        .clipShape(RoundedRectangle(cornerRadius: 9))
                        .overlay(RoundedRectangle(cornerRadius: 9).strokeBorder(Tok.chipLine, lineWidth: 1))
                        .overlay(alignment: .topTrailing) {
                            SVGIcon(d: WinIcon.d("x")).frame(width: 10, height: 10).foregroundStyle(Tok.sub)
                                .padding(3).background(Tok.card, in: Circle()).offset(x: 5, y: -5)
                        }
                        .shadow(color: .black.opacity(scheme == .dark ? 0.4 : 0.1), radius: 6, y: 2)
                }
                .buttonStyle(.plain)
                .help("빼기")
            }
        }
        .padding(.leading, 76)
    }
}
