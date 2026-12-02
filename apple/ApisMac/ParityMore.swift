import ApisProtocol
import ApisSync
import Foundation

/// ParityCheck의 나머지 단계(대화, git, 예약 등)
extension ParityCheck {
    static func more(_ m: ZoomModel, cwd: String, wants: (String) -> Bool, note: (String) -> Void, shot: (String) -> Void,
                     sh: ([String], String) -> String, work: (String, Double) async -> Int, give: (String) async -> String?) async {
    }
}
