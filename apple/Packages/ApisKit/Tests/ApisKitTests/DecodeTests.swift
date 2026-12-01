import Foundation
import Testing
@testable import ApisProtocol

@Suite struct DecodeTests {
    @Test func decodesCapturedRun() throws {
        let url = try #require(Bundle.module.url(forResource: "run1", withExtension: "jsonl", subdirectory: "Fixtures"))
        let lines = try String(contentsOf: url, encoding: .utf8).split(separator: "\n")
        var kinds: [String: Int] = [:]
        var unknownTimeline = 0
        for line in lines {
            let frame = try InboundFrame.decode(Data(line.utf8))
            guard case .session(let message, _) = frame else { continue }
            switch message {
            case .agentStream(let s):
                switch s.payload.event {
                case .timeline(let t):
                    if case .unrecognized = t.item { unknownTimeline += 1 }
                    kinds["timeline", default: 0] += 1
                case .unrecognized: kinds["unknownEvent", default: 0] += 1
                default: kinds["event", default: 0] += 1
                }
            case .serverInfo: kinds["serverInfo", default: 0] += 1
            case .agentCreated: kinds["created", default: 0] += 1
            case .other(let type, _): kinds["other:" + type, default: 0] += 1
            default: kinds["typed", default: 0] += 1
            }
        }
        print(kinds)
        #expect(kinds["timeline", default: 0] > 0)
        #expect(kinds["unknownEvent", default: 0] == 0)
        #expect(unknownTimeline == 0)
    }

    @Test func roundTripsRequest() throws {
        let req = FetchAgentsRequestMessage(requestId: "r1")
        let json = try JSONValue.from(req)
        #expect(json["type"]?.stringValue == "fetch_agents_request")
        let back = try json.decode(FetchAgentsRequestMessage.self)
        #expect(back == req)
    }
}
