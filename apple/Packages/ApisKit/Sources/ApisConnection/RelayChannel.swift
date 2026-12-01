import CryptoKit
import Foundation

/// 페어링 정보: 데몬이 내주는 `apis://pair/#offer=<base64url JSON>`의 내용.
public struct PairingOffer: Codable, Sendable, Equatable {
    public struct Relay: Codable, Sendable, Equatable {
        public var endpoint: String
        public var useTls: Bool?
    }
    public var v: Int
    public var serverId: String
    public var daemonPublicKeyB64: String
    public var relay: Relay

    /// 페어링 주소(또는 그 안의 offer 값)를 푼다.
    public static func parse(_ text: String) -> PairingOffer? {
        let trimmed = text.trimmingCharacters(in: .whitespacesAndNewlines)
        let encoded = trimmed.range(of: "offer=").map { String(trimmed[$0.upperBound...]) } ?? trimmed
        var b64 = encoded.replacingOccurrences(of: "-", with: "+").replacingOccurrences(of: "_", with: "/")
        while b64.count % 4 != 0 { b64 += "=" }
        guard let data = Data(base64Encoded: b64) else { return nil }
        return try? JSONDecoder().decode(PairingOffer.self, from: data)
    }

    /// 릴레이에 기기로 붙는 주소(packages/protocol의 buildRelayWebSocketUrl과 같은 모양)
    public var clientURL: URL? {
        let tls = relay.useTls ?? relay.endpoint.hasSuffix(":443")
        var c = URLComponents()
        c.scheme = tls ? "wss" : "ws"
        let parts = relay.endpoint.split(separator: ":")
        c.host = parts.first.map(String.init)
        c.port = parts.count > 1 ? Int(parts[1]) : (tls ? 443 : 80)
        c.path = "/ws"
        c.queryItems = [.init(name: "serverId", value: serverId), .init(name: "role", value: "client"), .init(name: "v", value: "2")]
        return c.url
    }
}

/// 릴레이를 지나는 끝에서 끝 암호화(docs/relay-endpoint-security.md의 protected 모드).
/// Noise_NK_25519_ChaChaPoly_SHA256, 프롤로그 "paseo-relay-e2ee/1". 기기가 시작하는 쪽(initiator)이다.
enum NoiseError: Error { case malformed, authentication, keys }

struct NoiseCipher {
    var key: SymmetricKey?
    var n: UInt64 = 0

    mutating func encrypt(_ plaintext: Data, ad: Data) throws -> Data {
        guard let key else { return plaintext }
        let box = try ChaChaPoly.seal(plaintext, using: key, nonce: try nonce(), authenticating: ad)
        n += 1
        return box.ciphertext + box.tag
    }

    mutating func decrypt(_ ciphertext: Data, ad: Data) throws -> Data {
        guard let key else { return ciphertext }
        guard ciphertext.count >= 16 else { throw NoiseError.malformed }
        let box = try ChaChaPoly.SealedBox(nonce: try nonce(), ciphertext: ciphertext.prefix(ciphertext.count - 16), tag: ciphertext.suffix(16))
        guard let plain = try? ChaChaPoly.open(box, using: key, authenticating: ad) else { throw NoiseError.authentication }
        n += 1
        return plain
    }

    private func nonce() throws -> ChaChaPoly.Nonce {
        var bytes = [UInt8](repeating: 0, count: 12)
        var v = n
        for i in 4..<12 { bytes[i] = UInt8(v & 0xff); v >>= 8 }
        return try ChaChaPoly.Nonce(data: bytes)
    }
}

struct NoiseInitiator {
    private var h: Data
    private var ck: Data
    private var cipher = NoiseCipher()
    private let rs: Curve25519.KeyAgreement.PublicKey
    private var e = Curve25519.KeyAgreement.PrivateKey()

    init(remoteStatic: Data, prologue: Data) throws {
        rs = try Curve25519.KeyAgreement.PublicKey(rawRepresentation: remoteStatic)
        let name = Data("Noise_NK_25519_ChaChaPoly_SHA256".utf8)
        h = name.count <= 32 ? name + Data(count: 32 - name.count) : Data(SHA256.hash(data: name))
        ck = h
        mixHash(prologue)
        mixHash(remoteStatic)
    }

    private mutating func mixHash(_ data: Data) { h = Data(SHA256.hash(data: h + data)) }

    private static func hmac(_ key: Data, _ data: Data) -> Data {
        Data(HMAC<SHA256>.authenticationCode(for: data, using: SymmetricKey(data: key)))
    }
    static func hkdf2(_ ck: Data, _ ikm: Data) -> (Data, Data) {
        let temp = hmac(ck, ikm)
        let o1 = hmac(temp, Data([0x01]))
        let o2 = hmac(temp, o1 + Data([0x02]))
        return (o1, o2)
    }

    private mutating func mixKey(_ ikm: Data) {
        let (c, k) = Self.hkdf2(ck, ikm)
        ck = c
        cipher = NoiseCipher(key: SymmetricKey(data: k), n: 0)
    }

    private func dh(_ remote: Curve25519.KeyAgreement.PublicKey) throws -> Data {
        try e.sharedSecretFromKeyAgreement(with: remote).withUnsafeBytes { Data($0) }
    }

    /// -> e, es
    mutating func writeMessage1(_ payload: Data) throws -> Data {
        let epub = e.publicKey.rawRepresentation
        mixHash(epub)
        mixKey(try dh(rs))
        let c = try cipher.encrypt(payload, ad: h)
        mixHash(c)
        return epub + c
    }

    /// <- e, ee
    mutating func readMessage2(_ message: Data) throws -> Data {
        guard message.count >= 32 else { throw NoiseError.malformed }
        let reBytes = message.prefix(32)
        let re = try Curve25519.KeyAgreement.PublicKey(rawRepresentation: reBytes)
        mixHash(Data(reBytes))
        mixKey(try dh(re))
        let c = Data(message.dropFirst(32))
        let p = try cipher.decrypt(c, ad: h)
        mixHash(c)
        return p
    }

    /// 보내는 열쇠, 받는 열쇠
    func split() -> (NoiseCipher, NoiseCipher) {
        let (k1, k2) = Self.hkdf2(ck, Data())
        return (NoiseCipher(key: SymmetricKey(data: k1)), NoiseCipher(key: SymmetricKey(data: k2)))
    }
}

/// 보호된 레코드: 프레임마다 한 개 이상의 Noise 메시지.
/// 조각 = kind(1) flags(1) 길이(u32 BE) 데이터, 선 = (u16 BE 암호문 길이 || 암호문)+
enum ProtectedRecord {
    static let maxChunk = 65535 - 16 - 6

    static func encode(text: Bool, _ frame: Data, sender: inout NoiseCipher) throws -> Data {
        var out = Data()
        let chunks = max(1, (frame.count + maxChunk - 1) / maxChunk)
        for i in 0..<chunks {
            let start = i * maxChunk
            let part = frame.subdata(in: start..<min(frame.count, start + maxChunk))
            var plain = Data([text ? 0x00 : 0x01, (i == 0 ? 0x01 : 0) | (i == chunks - 1 ? 0x02 : 0)])
            plain.append(contentsOf: withUnsafeBytes(of: UInt32(frame.count).bigEndian, Array.init))
            plain.append(part)
            let c = try sender.encrypt(plain, ad: Data())
            out.append(contentsOf: withUnsafeBytes(of: UInt16(c.count).bigEndian, Array.init))
            out.append(c)
        }
        return out
    }

    static func decode(_ wire: Data, receiver: inout NoiseCipher) throws -> (text: Bool, data: Data) {
        var offset = wire.startIndex
        var result = Data()
        var kind: UInt8?
        var total: Int?
        var finished = false
        while offset < wire.endIndex {
            guard !finished, wire.endIndex - offset >= 2 else { throw NoiseError.malformed }
            let len = Int(wire[offset]) << 8 | Int(wire[offset + 1])
            offset += 2
            guard wire.endIndex - offset >= len else { throw NoiseError.malformed }
            let plain = try receiver.decrypt(wire.subdata(in: offset..<offset + len), ad: Data())
            offset += len
            guard plain.count >= 6 else { throw NoiseError.malformed }
            let b = [UInt8](plain.prefix(6))
            let t = Int(b[2]) << 24 | Int(b[3]) << 16 | Int(b[4]) << 8 | Int(b[5])
            if kind == nil { guard b[1] & 0x01 != 0 else { throw NoiseError.malformed }; kind = b[0]; total = t }
            guard b[0] == kind, t == total, b[0] <= 1 else { throw NoiseError.malformed }
            result.append(plain.dropFirst(6))
            if b[1] & 0x02 != 0 { finished = true }
        }
        guard finished, let kind, result.count == total else { throw NoiseError.malformed }
        return (kind == 0x00, result)
    }
}

/// 릴레이 위의 보안 채널: hello를 보내고 ready를 받아 열린 뒤, 프레임을 레코드로 싸고 푼다.
struct RelaySecureChannel {
    private var noise: NoiseInitiator
    private(set) var helloText: String
    var sender: NoiseCipher?
    var receiver: NoiseCipher?
    var binaryCiphertext = false
    var isOpen: Bool { sender != nil }

    init(daemonPublicKeyB64: String) throws {
        guard let pub = Data(base64Encoded: daemonPublicKeyB64), pub.count == 32 else { throw NoiseError.keys }
        noise = try NoiseInitiator(remoteStatic: pub, prologue: Data("paseo-relay-e2ee/1".utf8))
        let msg1 = try noise.writeMessage1(Data([0x01, 0x01]))
        let legacy = Curve25519.KeyAgreement.PrivateKey().publicKey.rawRepresentation.base64EncodedString()
        let hello: [String: Any] = [
            "type": "e2ee_hello", "key": legacy, "capabilities": ["binaryCiphertext": true],
            "protected": ["v": 1, "message": msg1.base64EncodedString()],
        ]
        helloText = String(data: try JSONSerialization.data(withJSONObject: hello), encoding: .utf8)!
    }

    /// ready를 받으면 열린다. ready가 아닌 글이면 거짓.
    mutating func accept(_ text: String) throws -> Bool {
        guard let data = text.data(using: .utf8),
              let obj = try? JSONSerialization.jsonObject(with: data) as? [String: Any],
              obj["type"] as? String == "e2ee_ready" else { return false }
        guard let p = obj["protected"] as? [String: Any], p["v"] as? Int == 1,
              let m = p["message"] as? String, let msg2 = Data(base64Encoded: m) else {
            // protected 없는 ready는 옛 방식이다. Apis 기기는 보호된 방식만 받는다
            throw NoiseError.malformed
        }
        let params = try noise.readMessage2(msg2)
        guard params.count == 2, params[params.startIndex] == 0x01 else { throw NoiseError.malformed }
        binaryCiphertext = params[params.startIndex + 1] & 0x01 != 0
        let (s, r) = noise.split()
        sender = s
        receiver = r
        return true
    }

    /// 보낼 프레임을 레코드로: 글은 base64 글로, 이진은 binaryCiphertext면 이진 그대로
    mutating func seal(text: Bool, _ frame: Data) throws -> URLSessionWebSocketTask.Message {
        guard var s = sender else { throw NoiseError.keys }
        let wire = try ProtectedRecord.encode(text: text, frame, sender: &s)
        sender = s
        return !text && binaryCiphertext ? .data(wire) : .string(wire.base64EncodedString())
    }

    mutating func open(_ message: URLSessionWebSocketTask.Message) throws -> (text: Bool, data: Data)? {
        guard var r = receiver else { return nil }
        let wire: Data
        switch message {
        case .data(let d): wire = d
        case .string(let s):
            if s.hasPrefix("{") { return nil } // 남은 handshake 글(중복 ready)
            guard let d = Data(base64Encoded: s) else { throw NoiseError.malformed }
            wire = d
        @unknown default: return nil
        }
        let frame = try ProtectedRecord.decode(wire, receiver: &r)
        receiver = r
        return frame
    }
}
