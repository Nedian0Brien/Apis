import AppKit
import ApisSync
import UniformTypeIdentifiers

/// 그림이 아닌 파일 첨부: 받침 아래 줄에 칩으로 서고, 전달할 때 데몬에 올려(file.upload) 메시지의 첨부로 간다.
/// 칸반의 판 아래에서 붙인 것은 새 티켓을 만들 때 함께 간다.
extension ZoomModel {
    func attachFile(_ url: URL) {
        let path = url.path
        if zoom < 0.5 || ticketID.isEmpty {
            if !boardDock.files.contains(path) { boardDock.files.append(path) }
        } else if !dock.files.contains(path) {
            dock.files.append(path)
        }
    }

    /// 받침의 꼬리표나 함께 전해질 줄에서 뺀다: 파일은 경로, 그림·짚은 것은 "img:" + id
    func unattach(_ path: String) {
        if path.hasPrefix("img:") {
            let id = String(path.dropFirst(4))
            boardImages.removeAll { $0.id.uuidString == id }
            if var list = livePicks[ticketID] { list.removeAll { $0.id.uuidString == id }; livePicks[ticketID] = list }
            return
        }
        dock.files.removeAll { $0 == path }
        boardDock.files.removeAll { $0 == path }
    }

    /// 파일 고르기(⌘⇧A)
    func chooseAttachments() {
        let panel = NSOpenPanel()
        panel.canChooseFiles = true
        panel.canChooseDirectories = false
        panel.allowsMultipleSelection = true
        panel.prompt = "붙이기"
        guard panel.runModal() == .OK else { return }
        for url in panel.urls {
            if LiveFiles.isImage(url), let img = NSImage(contentsOf: url) { attachImage(img, name: url.lastPathComponent) } else { attachFile(url) }
        }
    }
}

enum LiveFiles {
    static func isImage(_ url: URL) -> Bool {
        guard let t = UTType(filenameExtension: url.pathExtension) else { return false }
        return t.conforms(to: .image) && !t.conforms(to: .pdf)
    }

    static func mime(_ url: URL) -> String {
        UTType(filenameExtension: url.pathExtension)?.preferredMIMEType ?? "application/octet-stream"
    }

    /// 파일들을 데몬에 올린다. 하나라도 못 올리면 그 이유로 던진다
    static func upload(_ paths: [String], store: AgentStore) async throws -> [AgentStore.Uploaded] {
        var out: [AgentStore.Uploaded] = []
        for p in paths {
            let url = URL(fileURLWithPath: p)
            do { out.append(try await store.upload(url, mimeType: mime(url))) }
            catch { throw AgentStore.UploadFailure(message: url.lastPathComponent + "을 올리지 못했다: " + error.localizedDescription) }
        }
        return out
    }
}
