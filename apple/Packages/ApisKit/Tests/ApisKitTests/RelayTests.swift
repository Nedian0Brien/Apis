import CryptoKit
import Foundation
import Testing
@testable import ApisConnection
@testable import ApisSync

@Suite struct RelayUnitTests {
    @Test func offerParses() throws {
        let url = "apis://pair/#offer=eyJ2IjoyLCJzZXJ2ZXJJZCI6InNydl9keTQxbGI5eVVCRkkiLCJkYWVtb25QdWJsaWNLZXlCNjQiOiJmZXpkMGp0RERrcTU4QXFvYndUR0p4cSt3OTV3WER2MHNIbVo5Nm5RNGxvPSIsInJlbGF5Ijp7ImVuZHBvaW50IjoiMTI3LjAuMC4xOjc3OTAiLCJ1c2VUbHMiOmZhbHNlfX0"
        let offer = try #require(PairingOffer.parse(url))
        #expect(offer.serverId == "srv_dy41lb9yUBFI")
        #expect(offer.clientURL?.absoluteString == "ws://127.0.0.1:7790/ws?serverId=srv_dy41lb9yUBFI&role=client&v=2")
    }

    @Test func recordRoundTrip() throws {
        let key = SymmetricKey(size: .bits256)
        var a = NoiseCipher(key: key), b = NoiseCipher(key: key)
        let big = Data((0..<200_000).map { UInt8($0 & 0xff) })
        let wire = try ProtectedRecord.encode(text: false, big, sender: &a)
        let back = try ProtectedRecord.decode(wire, receiver: &b)
        #expect(back.data == big && !back.text)
    }
}

/// APIS_OFFER(페어링 주소)가 있을 때: 릴레이를 거쳐 데몬의 에이전트 목록을 받는다.
@MainActor
@Suite(.enabled(if: ProcessInfo.processInfo.environment["APIS_OFFER"] != nil))
struct LiveRelayTests {
    @Test func agentsThroughRelay() async throws {
        let offer = try #require(PairingOffer.parse(ProcessInfo.processInfo.environment["APIS_OFFER"]!))
        let store = AgentStore(offer: offer)
        store.start()
        let end = Date().addingTimeInterval(20)
        while Date() < end { if case .connected = store.connection { break }; try? await Task.sleep(for: .milliseconds(200)) }
        print("relay state:", store.connection)
        #expect({ if case .connected = store.connection { return true }; return false }())
        try? await Task.sleep(for: .seconds(2))
        print("agents via relay:", store.tickets.map { $0.snapshot.title ?? "-" })
    }
}
