import AVFoundation
import Observation
import Speech

/// 받아쓰기: 마이크 단추를 누르면 말한 것을 글로 받아 입력칸에 채운다. 다시 누르거나 2초 넘게 조용하면 멈춘다.
/// 기기 안 인식이 되면 기기 안에서만 한다(소리가 Mac 밖으로 나가지 않는다).
@MainActor
@Observable
final class Dictation {
    static let shared = Dictation()
    private(set) var listening = false
    private(set) var error: String?

    @ObservationIgnored private let engine = AVAudioEngine()
    @ObservationIgnored private var request: SFSpeechAudioBufferRecognitionRequest?
    @ObservationIgnored private var task: SFSpeechRecognitionTask?
    @ObservationIgnored private var quiet: Task<Void, Never>?

    /// 받아쓰기를 켜거나 끈다. `base`는 지금 입력칸의 글, `update`는 받은 글을 더한 새 글을 받는다
    func toggle(base: String, update: @escaping @MainActor (String) -> Void, fail: @escaping @MainActor (String) -> Void) {
        if listening { stop(); return }
        SFSpeechRecognizer.requestAuthorization { status in
            Task { @MainActor in
                guard status == .authorized else { fail("음성 인식 권한이 없다. 시스템 설정 › 개인정보 보호 및 보안 › 음성 인식에서 Apis를 켠다"); return }
                AVCaptureDevice.requestAccess(for: .audio) { ok in
                    Task { @MainActor in
                        guard ok else { fail("마이크 권한이 없다. 시스템 설정 › 개인정보 보호 및 보안 › 마이크에서 Apis를 켠다"); return }
                        self.start(base: base, update: update, fail: fail)
                    }
                }
            }
        }
    }

    private func start(base: String, update: @escaping @MainActor (String) -> Void, fail: @escaping @MainActor (String) -> Void) {
        let locale = Locale.preferredLanguages.first.map(Locale.init(identifier:)) ?? Locale(identifier: "ko-KR")
        guard let recognizer = SFSpeechRecognizer(locale: locale) ?? SFSpeechRecognizer(locale: Locale(identifier: "ko-KR")), recognizer.isAvailable else {
            fail("이 Mac에서 음성 인식을 쓸 수 없다"); return
        }
        let req = SFSpeechAudioBufferRecognitionRequest()
        req.shouldReportPartialResults = true
        if recognizer.supportsOnDeviceRecognition { req.requiresOnDeviceRecognition = true }
        request = req
        let input = engine.inputNode
        let format = input.outputFormat(forBus: 0)
        input.removeTap(onBus: 0)
        input.installTap(onBus: 0, bufferSize: 1024, format: format) { buffer, _ in req.append(buffer) }
        engine.prepare()
        do { try engine.start() } catch { fail("마이크를 열지 못했다: " + error.localizedDescription); cleanup(); return }
        listening = true
        let lead = base.isEmpty || base.hasSuffix(" ") || base.hasSuffix("\n") ? base : base + " "
        task = recognizer.recognitionTask(with: req) { [weak self] result, err in
            let text = result?.bestTranscription.formattedString
            let final = result?.isFinal ?? false
            Task { @MainActor in
                guard let self, self.listening else { return }
                if let text { update(lead + text); self.armQuiet() }
                if final || err != nil { self.stop() }
            }
        }
        armQuiet(after: 6)
    }

    /// 말이 멈추면 끝낸다(처음에는 6초, 말한 뒤에는 2초)
    private func armQuiet(after seconds: Double = 2) {
        quiet?.cancel()
        quiet = Task { [weak self] in
            try? await Task.sleep(for: .seconds(seconds))
            guard !Task.isCancelled else { return }
            self?.stop()
        }
    }

    func stop() {
        guard listening else { return }
        listening = false
        quiet?.cancel()
        request?.endAudio()
        task?.finish()
        cleanup()
    }

    private func cleanup() {
        if engine.isRunning { engine.stop() }
        engine.inputNode.removeTap(onBus: 0)
        request = nil
        task = nil
    }
}

extension ZoomModel {
    /// 마이크 단추: 대화 화면이면 티켓의 입력칸, 칸반이면 판 아래 입력칸에 받아 적는다
    func toggleDictation(board: Bool) {
        let base = board ? boardDock.text : dock.text
        Dictation.shared.toggle(base: base, update: { [weak self] text in
            guard let self else { return }
            if board { self.boardDock.text = text } else { self.typed(text) }
        }, fail: { [weak self] msg in self?.liveError(msg) })
        focusTick += 1
    }
}
