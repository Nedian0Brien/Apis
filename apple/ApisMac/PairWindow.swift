import AppKit
import ApisProtocol
import CoreImage.CIFilterBuiltins
import SwiftUI

/// iPhone·iPad 연결: 데몬의 페어링 주소를 QR로 보인다. 기기의 Apis(또는 카메라)로 찍으면 릴레이를 거쳐 이 Mac의 데몬에 붙는다.
struct PairWindow: View {
    let model: ZoomModel
    @State private var url: String?
    @State private var note: String?
    @State private var working = false
    @Environment(\.colorScheme) private var scheme

    var body: some View {
        VStack(spacing: 18) {
            if let url, let image = Self.qr(url) {
                Image(nsImage: image)
                    .interpolation(.none)
                    .resizable()
                    .frame(width: 240, height: 240)
                    .padding(14)
                    .background(Color.white, in: RoundedRectangle(cornerRadius: 16))
                    .overlay(RoundedRectangle(cornerRadius: 16).strokeBorder(Tok.chipLine, lineWidth: 1))
                Text("iPhone·iPad의 카메라로 찍는다")
                    .font(.system(size: 13.5)).foregroundStyle(Tok.sub)
                HStack(spacing: 8) {
                    Text(DaemonHost.relaySettings.endpoint).font(.mono(12)).monoTrack(12).foregroundStyle(Tok.muted)
                    Button {
                        NSPasteboard.general.clearContents()
                        NSPasteboard.general.setString(url, forType: .string)
                    } label: { ChipButton(text: "주소 복사") }
                        .buttonStyle(.plain)
                }
            } else if DaemonHost.relaySettings.enabled || working {
                ProgressView().controlSize(.small)
            } else {
                Button {
                    working = true
                    Task {
                        await DaemonHost.shared.enableRelay()
                        try? await Task.sleep(for: .seconds(3))
                        working = false
                        await load()
                    }
                } label: { ChipButton(text: "릴레이 켜기", pri: true) }
                    .buttonStyle(.plain)
                Text("이 Mac의 데몬이 Apis 릴레이(\(DaemonHost.relaySettings.endpoint))에 붙는다. 하던 에이전트는 멈춘다.")
                    .font(.system(size: 12.5)).foregroundStyle(Tok.muted).multilineTextAlignment(.center)
            }
            if let note { Text(note).font(.system(size: 12.5)).foregroundStyle(Tok.muted).multilineTextAlignment(.center) }
        }
        .padding(28)
        .frame(width: 360, height: 420)
        .background(Tok.panel)
        .task { await load() }
    }

    private func load() async {
        guard let live = model.live else { note = "예시 데이터로 연 앱이다"; return }
        for _ in 0..<20 {
            if case .connected = live.store.connection { break }
            try? await Task.sleep(for: .milliseconds(500))
        }
        do {
            let raw = try await live.store.raw { id in ["type": "daemon.get_pairing_offer.request", "requestId": .string(id)] }
            if raw["payload"]?["relayEnabled"]?.boolValue == true, let u = raw["payload"]?["url"]?.stringValue {
                url = u
                note = nil
            } else {
                url = nil
            }
        } catch {
            note = error.localizedDescription
        }
    }

    static func qr(_ text: String) -> NSImage? {
        let filter = CIFilter.qrCodeGenerator()
        filter.message = Data(text.utf8)
        filter.correctionLevel = "M"
        guard let out = filter.outputImage else { return nil }
        let scaled = out.transformed(by: CGAffineTransform(scaleX: 8, y: 8))
        let rep = NSCIImageRep(ciImage: scaled)
        let image = NSImage(size: rep.size)
        image.addRepresentation(rep)
        return image
    }
}
