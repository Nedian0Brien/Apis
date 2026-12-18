import SwiftUI
import WebKit

/// 오른쪽 칸의 브라우저: 티켓이 띄운 개발 서버 같은 페이지를 연다. 「짚기」는 주소, 제목, 고른 글을 다음 요청에 보낸다.
@MainActor
@Observable
final class BrowserData {
    var address = "localhost:3000"
    var loadTick = 0
    var title = ""
    var loading = false
    @ObservationIgnored weak var web: WKWebView?

    var url: URL? {
        let a = address.trimmingCharacters(in: .whitespaces)
        if a.isEmpty { return nil }
        if a.contains("://") { return URL(string: a) }
        let local = a.hasPrefix("localhost") || a.hasPrefix("127.0.0.1") || a.hasPrefix("[::1]")
        return URL(string: (local ? "http://" : "https://") + a)
    }

    func go() { loadTick += 1 }

    /// 지금 페이지의 주소, 제목, 고른 글
    func snapshot() async -> (title: String, url: String, selection: String) {
        guard let web else { return ("", address, "") }
        let sel = (try? await web.evaluateJavaScript("String(window.getSelection ? window.getSelection() : '')")) as? String ?? ""
        return (web.title ?? "", web.url?.absoluteString ?? address, sel)
    }
}

struct LiveBrowserPane: View {
    @Bindable var data: BrowserData
    var onPick: (CtxLine, String) -> Void = { _, _ in }

    var body: some View {
        VStack(spacing: 0) {
            PaneBar {
                Button { data.web?.goBack() } label: { Image(systemName: "chevron.left").font(.system(size: 12, weight: .medium)).foregroundStyle(Tok.muted) }
                    .buttonStyle(.plain)
                Button { data.go() } label: { SVGIcon(d: WinIcon.d("reload")).frame(width: 13, height: 13).foregroundStyle(Tok.muted) }
                    .buttonStyle(.plain)
                TextField("주소", text: $data.address)
                    .textFieldStyle(.plain)
                    .font(.mono(12.5)).monoTrack(12.5).foregroundStyle(Tok.fg)
                    .padding(.horizontal, 10).frame(height: 28)
                    .background(Tok.glassChip, in: RoundedRectangle(cornerRadius: 8))
                    .onSubmit { data.go() }
                Button {
                    Task {
                        let s = await data.snapshot()
                        let body = "주소: \(s.url)\n제목: \(s.title)" + (s.selection.isEmpty ? "" : "\n고른 글: \(s.selection)")
                        onPick(CtxLine(icon: "web", text: s.selection.isEmpty ? (s.title.isEmpty ? "이 페이지" : s.title) : LiveLink.firstLine(s.selection, limit: 40), addr: s.url), body)
                    }
                } label: { pickLabel }
                    .buttonStyle(.plain)
            }
            WebHost(data: data)
        }
    }
}

struct WebHost: NSViewRepresentable {
    let data: BrowserData

    func makeCoordinator() -> Coordinator { Coordinator(data: data) }

    func makeNSView(context: Context) -> WKWebView {
        let web = WKWebView(frame: .zero, configuration: WKWebViewConfiguration())
        web.navigationDelegate = context.coordinator
        data.web = web
        if let url = data.url { web.load(URLRequest(url: url)) }
        context.coordinator.tick = data.loadTick
        return web
    }

    func updateNSView(_ web: WKWebView, context: Context) {
        if context.coordinator.tick != data.loadTick, let url = data.url {
            context.coordinator.tick = data.loadTick
            web.load(URLRequest(url: url))
        }
    }

    final class Coordinator: NSObject, WKNavigationDelegate {
        let data: BrowserData
        var tick = 0
        init(data: BrowserData) { self.data = data }
        func webView(_ webView: WKWebView, didFinish navigation: WKNavigation!) {
            Task { @MainActor in
                self.data.title = webView.title ?? ""
                if let u = webView.url, u.scheme?.hasPrefix("http") == true {
                    self.data.address = u.absoluteString.replacingOccurrences(of: "http://", with: "").replacingOccurrences(of: "https://", with: "")
                }
            }
        }
        func webView(_ webView: WKWebView, didFail navigation: WKNavigation!, withError error: Error) {}
        func webView(_ webView: WKWebView, didFailProvisionalNavigation navigation: WKNavigation!, withError error: Error) {
            Task { @MainActor in
                webView.loadHTMLString("<html><body style='font:13px -apple-system;color:#888;padding:24px'>\(error.localizedDescription)</body></html>", baseURL: nil)
            }
        }
    }
}
