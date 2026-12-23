import AVFoundation
import Flutter
import Foundation
import Speech
import UIKit

/// Native iOS Real-Time Streaming Speech Engine (`SFSpeechRecognizer` + `AVAudioEngine`).
///
/// Delivers instantaneous (<30ms) word-by-word live dictation for English (`en-IN`/`en-US`),
/// Hindi (`hi-IN`), and Arabic (`ar-SA`) with:
/// - Zero-truncation clause accumulation so opening words (e.g. "Hello good morning")
///   are NEVER dropped when Apple resets an utterance segment after a brief pause.
/// - Real-time 25–30fps RMS dBFS amplitude emission for the symmetric waveform dock.
/// - Clean permission inspection & authorization for both Microphone and Speech Recognition.
/// (Malayalam `ml-IN` is handled offline by bundled AI4Bharat IndicConformer ONNX in Dart
/// because Apple `SFSpeechRecognizer` does not include an `ml-IN` locale.)
final class NativeSpeechEngine: NSObject {
    static let shared = NativeSpeechEngine()

    private var channel: FlutterMethodChannel?
    private let audioEngine = AVAudioEngine()
    private var speechRecognizer: SFSpeechRecognizer?
    private var recognitionRequest: SFSpeechAudioBufferRecognitionRequest?
    private var recognitionTask: SFSpeechRecognitionTask?

    private var isCapturing = false
    private var isCapturingRawPcm = false
    private var committedPrefix = ""
    private var currentSegmentText = ""
    private var lastAmplitudeEmitTs: TimeInterval = 0
    private var pendingStopCompletions: [(String) -> Void] = []
    private var earconPlayer: AVAudioPlayer?

    // Lock-protected continuous 16,000 Hz mono Int16 LE PCM buffer & anti-aliased resampler state
    private let pcmLock = NSLock()
    private var rawPcm16kData = Data()
    private var resamplePhase: Double = 0.0
    private var resampleLastSample: Float = 0.0
    private var boxcarCarry: [Float] = []
    private static let targetSampleRate: Double = 16000.0
    private static let maxPcmBytes: Int = 16000 * 2 * 90 // 90 seconds max (~2.88 MB)

    private override init() {
        super.init()
    }

    func attachFlutterMessenger(_ messenger: FlutterBinaryMessenger) {
        let ch = FlutterMethodChannel(
            name: "com.roc.type/native_speech",
            binaryMessenger: messenger
        )
        ch.setMethodCallHandler { [weak self] call, result in
            guard let self = self else { return }
            switch call.method {
            case "checkPermissions":
                let micGranted = self.isMicPermissionGranted()
                let speechGranted = SFSpeechRecognizer.authorizationStatus() == .authorized
                result([
                    "micGranted": micGranted,
                    "speechGranted": speechGranted,
                ])

            case "requestPermissions":
                self.requestMicAndSpeechPermissions { micOk, speechOk in
                    result([
                        "micGranted": micOk,
                        "speechGranted": speechOk,
                    ])
                }

            case "isLocaleSupported":
                let localeId = (call.arguments as? String) ?? "en-IN"
                result(self.resolveRecognizer(for: localeId) != nil)

            case "startNativeSpeech":
                let args = call.arguments as? [String: Any]
                let localeId = (args?["locale"] as? String) ?? "en-IN"
                let customContextual = (args?["contextualStrings"] as? [String]) ?? []
                self.startStreaming(
                    localeId: localeId,
                    customContextualStrings: customContextual
                ) { started, errorMsg in
                    result([
                        "started": started,
                        "error": errorMsg ?? "",
                    ])
                }

            case "stopNativeSpeech":
                self.stopStreaming { finalText in
                    result(finalText)
                }

            case "startRawPcmCapture":
                self.startRawPcm16kCapture { started, errorMsg in
                    result([
                        "started": started,
                        "error": errorMsg ?? "",
                    ])
                }

            case "snapshotRawPcm":
                let bytes = self.snapshotRawPcm16kData()
                result(FlutterStandardTypedData(bytes: bytes))

            case "stopRawPcmCapture":
                let bytes = self.stopRawPcm16kCapture()
                result(FlutterStandardTypedData(bytes: bytes))

            case "playEarconWav":
                if let typed = call.arguments as? FlutterStandardTypedData {
                    self.playSynthesizedEarcon(wavData: typed.data)
                    result(true)
                } else {
                    result(false)
                }

            default:
                result(FlutterMethodNotImplemented)
            }
        }
        channel = ch
    }

    private func isMicPermissionGranted() -> Bool {
        if #available(iOS 17.0, *) {
            return AVAudioApplication.shared.recordPermission == .granted
        } else {
            return AVAudioSession.sharedInstance().recordPermission == .granted
        }
    }

    private func requestMicAndSpeechPermissions(completion: @escaping (Bool, Bool) -> Void) {
        let finishSpeechCheck: (Bool) -> Void = { micOk in
            SFSpeechRecognizer.requestAuthorization { authStatus in
                DispatchQueue.main.async {
                    completion(micOk, authStatus == .authorized)
                }
            }
        }

        if #available(iOS 17.0, *) {
            AVAudioApplication.requestRecordPermission { micOk in
                finishSpeechCheck(micOk)
            }
        } else {
            AVAudioSession.sharedInstance().requestRecordPermission { micOk in
                finishSpeechCheck(micOk)
            }
        }
    }

    private func resolveRecognizer(for localeId: String) -> SFSpeechRecognizer? {
        let supported = SFSpeechRecognizer.supportedLocales()
        let normalizedReq = localeId.replacingOccurrences(of: "_", with: "-").lowercased()

        // 1. Exact match (case- and separator-insensitive, e.g. zh-CN == zh_CN, hi-IN == hi_IN)
        if let exactMatch = supported.first(where: {
            $0.identifier.replacingOccurrences(of: "_", with: "-").lowercased() == normalizedReq
        }), let rec = SFSpeechRecognizer(locale: exactMatch) {
            return rec
        }

        // 2. Same-language regional match ONLY (e.g. es-AR -> es-419/es-ES, ar-AE -> ar-SA,
        //    fr-MA -> fr-FR, en-IN -> en-US). NEVER silently fall back across different languages!
        let reqPrimaryLang = normalizedReq.split(separator: "-").first.map(String.init) ?? normalizedReq
        guard !reqPrimaryLang.isEmpty else { return nil }

        // Keep Cantonese (yue) / Wu (wuu) distinct from Mandarin (zh) and Traditional (zh-TW/HK) distinct from Simplified (zh-CN)
        if reqPrimaryLang == "zh" {
            let preferTrad = normalizedReq.contains("tw") || normalizedReq.contains("hk") || normalizedReq.contains("hant")
            let preferredId = preferTrad ? "zh-tw" : "zh-cn"
            if let zhMatch = supported.first(where: {
                $0.identifier.replacingOccurrences(of: "_", with: "-").lowercased() == preferredId
            }), let rec = SFSpeechRecognizer(locale: zhMatch) {
                return rec
            }
        }

        let sameLangCandidates = supported.filter { loc in
            let id = loc.identifier.replacingOccurrences(of: "_", with: "-").lowercased()
            // Exclude transliterated variants like hi-IN-translit
            if id.contains("translit") { return false }
            let locLang = id.split(separator: "-").first.map(String.init) ?? id
            return locLang == reqPrimaryLang
        }

        if let chosen = sameLangCandidates.sorted(by: { $0.identifier < $1.identifier }).first,
           let rec = SFSpeechRecognizer(locale: chosen) {
            return rec
        }
        return nil
    }

    private func combinedTranscript() -> String {
        let p = committedPrefix.trimmingCharacters(in: .whitespacesAndNewlines)
        let c = currentSegmentText.trimmingCharacters(in: .whitespacesAndNewlines)
        if p.isEmpty { return compressLiveImmediateStutters(c) }
        if c.isEmpty { return compressLiveImmediateStutters(p) }
        return compressLiveImmediateStutters(joinDedupingBoundaryWords(p, c))
    }

    /// Joins `prefix` and `suffix` while stripping 1-to-4 overlapping boundary words
    /// (e.g. `prefix = "I think it"` + `suffix = "it works"` -> `"I think it works"`).
    private func joinDedupingBoundaryWords(_ prefix: String, _ suffix: String) -> String {
        let pTokens = prefix.split(separator: " ").map(String.init)
        let sTokens = suffix.split(separator: " ").map(String.init)
        guard !pTokens.isEmpty && !sTokens.isEmpty else {
            return "\(prefix) \(suffix)"
        }

        func cleanToken(_ w: String) -> String {
            return w.trimmingCharacters(in: CharacterSet.punctuationCharacters).lowercased()
        }

        let maxK = min(4, min(pTokens.count, sTokens.count))
        var overlap = 0
        if maxK >= 1 {
            for k in stride(from: maxK, through: 1, by: -1) {
                var matched = true
                for idx in 0..<k {
                    let pw = cleanToken(pTokens[pTokens.count - k + idx])
                    let sw = cleanToken(sTokens[idx])
                    if pw.isEmpty || pw != sw {
                        matched = false
                        break
                    }
                }
                if matched {
                    overlap = k
                    break
                }
            }
        }

        if overlap > 0 {
            let remaining = sTokens.dropFirst(overlap)
            if remaining.isEmpty {
                return pTokens.joined(separator: " ")
            }
            return pTokens.joined(separator: " ") + " " + remaining.joined(separator: " ")
        }
        return "\(prefix) \(suffix)"
    }

    /// Compresses immediate unintended duplicate words in live streaming output
    /// (`"it it"` -> `"it"`, `"it, it"` -> `"it"`, `"the the"` -> `"the"`)
    /// while preserving deliberate `"no no"` self-repairs and `"bye bye"` idioms.
    private func compressLiveImmediateStutters(_ text: String) -> String {
        let rawTokens = text.split(separator: " ").map(String.init)
        guard rawTokens.count >= 2 else { return text }

        let preservedDoubles: Set<String> = [
            "no", "bye", "so", "fifty", "hello",
            "ഹലോ", "ഹെല്ലോ", "പതുക്കെ", "ഓരോ", "ചെറിയ", "വലിയ",
            "धीरे", "बार", "छोटे", "बड़े",
            "மெல்ல", "சின்ன"
        ]

        func normWord(_ tok: String) -> String {
            return tok.trimmingCharacters(in: CharacterSet.punctuationCharacters).lowercased()
        }

        var out: [String] = []
        for tok in rawTokens {
            if let prev = out.last {
                let pNorm = normWord(prev)
                let cNorm = normWord(tok)
                if !pNorm.isEmpty && pNorm == cNorm && !preservedDoubles.contains(pNorm) {
                    let isDigits = pNorm.unicodeScalars.allSatisfy { CharacterSet.decimalDigits.contains($0) }
                    if !isDigits {
                        let base = prev.trimmingCharacters(in: CharacterSet(charactersIn: ",;."))
                        var trail = ""
                        if let lastCh = tok.last, ",;.!?".contains(lastCh) {
                            trail = String(lastCh)
                        }
                        out[out.count - 1] = base + trail
                        continue
                    }
                }
            }
            out.append(tok)
        }
        return out.joined(separator: " ")
    }

    private func playSynthesizedEarcon(wavData: Data) {
        // Never interrupt active voice capture with UI earcons!
        guard !isCapturing && !isCapturingRawPcm else { return }
        do {
            let session = AVAudioSession.sharedInstance()
            try? session.setCategory(.ambient, mode: .default, options: [.mixWithOthers])
            try? session.setActive(true)
            let player = try AVAudioPlayer(data: wavData)
            player.volume = 0.28
            player.prepareToPlay()
            player.play()
            earconPlayer = player
        } catch {
            // Silently ignore on devices without audio output
        }
    }

    private func startStreaming(
        localeId: String,
        customContextualStrings: [String] = [],
        completion: @escaping (Bool, String?) -> Void
    ) {
        if isCapturing || isCapturingRawPcm {
            forceTearDownAudio()
        }

        guard isMicPermissionGranted() else {
            completion(false, "Microphone access is required.")
            return
        }
        guard SFSpeechRecognizer.authorizationStatus() == .authorized else {
            completion(false, "Speech Recognition permission is required.")
            return
        }
        guard let recognizer = resolveRecognizer(for: localeId) else {
            completion(false, "Locale \(localeId) is not supported by Apple Speech.")
            return
        }
        guard recognizer.isAvailable else {
            completion(false, "Speech recognizer is temporarily unavailable.")
            return
        }

        committedPrefix = ""
        currentSegmentText = ""
        speechRecognizer = recognizer

        do {
            let session = AVAudioSession.sharedInstance()
            // Use flat .measurement microphone mode (not .spokenAudio playback EQ!)
            // so subtle consonant details ("it", "in", "is", acronyms, regional tones)
            // arrive un-muffled at 48 kHz / 10ms low-latency framing.
            do {
                try session.setCategory(
                    .playAndRecord,
                    mode: .measurement,
                    options: [.duckOthers, .defaultToSpeaker, .allowBluetoothHFP]
                )
            } catch {
                try session.setCategory(
                    .playAndRecord,
                    mode: .default,
                    options: [.duckOthers, .defaultToSpeaker, .allowBluetoothHFP]
                )
            }
            try? session.setPreferredSampleRate(48000)
            try? session.setPreferredIOBufferDuration(0.01)
            try session.setActive(true, options: .notifyOthersOnDeactivation)
        } catch {
            completion(false, "Unable to activate audio session: \(error.localizedDescription)")
            return
        }

        let request = SFSpeechAudioBufferRecognitionRequest()
        request.shouldReportPartialResults = true
        request.taskHint = .dictation
        request.requiresOnDeviceRecognition = false
        // Inject user's Personal Dictionary proper nouns & company acronyms FIRST (capped <= 95 per Apple spec),
        // and only append default English vocabulary hints when recognizing English!
        var mergedContext: [String] = []
        for item in customContextualStrings {
            let trimmedItem = item.trimmingCharacters(in: .whitespacesAndNewlines)
            if !trimmedItem.isEmpty && mergedContext.count < 80 {
                mergedContext.append(trimmedItem)
            }
        }
        if localeId.lowercased().hasPrefix("en") {
            let defaults = [
                "voice", "voice typing", "voice note", "voice message", "RocType",
                "keyboard", "translate", "translation", "professional", "template",
                "email", "Malayalam", "Hindi", "English", "Arabic", "Tamil",
                "WhatsApp", "meeting", "tomorrow", "today", "good morning",
                "good evening", "Business Solutions", "video", "verify", "version"
            ]
            for d in defaults where mergedContext.count < 98 {
                mergedContext.append(d)
            }
        }
        if !mergedContext.isEmpty {
            request.contextualStrings = mergedContext
        }
        if #available(iOS 16.0, *) {
            request.addsPunctuation = true
        }
        recognitionRequest = request

        let inputNode = audioEngine.inputNode
        inputNode.removeTap(onBus: 0)
        let recordingFormat = inputNode.outputFormat(forBus: 0)
        guard recordingFormat.sampleRate > 0 && recordingFormat.channelCount > 0 else {
            completion(false, "Microphone input format unavailable.")
            return
        }

        inputNode.installTap(onBus: 0, bufferSize: 1024, format: recordingFormat) { [weak self] buffer, _ in
            guard let self = self else { return }
            self.recognitionRequest?.append(buffer)
            self.emitBufferAmplitude(buffer)
        }

        audioEngine.prepare()
        do {
            try audioEngine.start()
        } catch {
            inputNode.removeTap(onBus: 0)
            completion(false, "Unable to start microphone engine: \(error.localizedDescription)")
            return
        }

        isCapturing = true
        recognitionTask = recognizer.recognitionTask(with: request) { [weak self] result, error in
            guard let self = self else { return }
            if let result = result {
                let incoming = result.bestTranscription.formattedString
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                if !incoming.isEmpty {
                    self.mergeRecognitionSegment(incoming)
                    let full = self.combinedTranscript()
                    DispatchQueue.main.async {
                        self.channel?.invokeMethod("onSpeechPartial", arguments: full)
                    }
                }

                if result.isFinal {
                    self.finishPendingStops()
                }
            }

            if error != nil {
                // Only treat as error if we were NOT actively stopping
                if !self.pendingStopCompletions.isEmpty {
                    self.finishPendingStops()
                } else if self.isCapturing {
                    // Keep any already-spoken words safe!
                    let full = self.combinedTranscript()
                    DispatchQueue.main.async {
                        if !full.isEmpty {
                            self.channel?.invokeMethod("onSpeechPartial", arguments: full)
                        }
                    }
                }
            }
        }

        completion(true, nil)
    }

    /// Prevents Apple SFSpeechRecognizer from ever wiping earlier spoken clauses
    /// (such as "Hello good morning") when it starts a new clause ("how's the day")
    /// after a natural speaking pause.
    private func mergeRecognitionSegment(_ incoming: String) {
        if currentSegmentText.isEmpty {
            currentSegmentText = incoming
            return
        }

        let prevWords = currentSegmentText.lowercased().split(separator: " ")
        let newWords = incoming.lowercased().split(separator: " ")

        let sharesOpening = !prevWords.isEmpty && !newWords.isEmpty &&
            (prevWords.first == newWords.first ||
             incoming.lowercased().hasPrefix(String(prevWords.first!)))

        if !sharesOpening && prevWords.count >= 2 && incoming.count + 3 < currentSegmentText.count {
            // Apple reset the partial buffer for a brand-new clause -> lock previous clause first!
            if committedPrefix.isEmpty {
                committedPrefix = currentSegmentText
            } else {
                committedPrefix = joinDedupingBoundaryWords(committedPrefix, currentSegmentText)
            }
            currentSegmentText = incoming
        } else {
            currentSegmentText = incoming
        }
    }

    private func emitBufferAmplitude(_ buffer: AVAudioPCMBuffer) {
        let now = Date().timeIntervalSince1970
        guard now - lastAmplitudeEmitTs >= 0.036 else { return }
        lastAmplitudeEmitTs = now

        guard let channelData = buffer.floatChannelData?[0] else { return }
        let count = Int(buffer.frameLength)
        guard count > 0 else { return }

        var sumSquares: Float = 0
        for i in 0..<count {
            let s = channelData[i]
            sumSquares += s * s
        }
        let rms = sqrt(sumSquares / Float(count))
        let dbfs: Double = rms > 1e-5 ? max(-60.0, min(0.0, 20.0 * Double(log10(rms)))) : -60.0

        DispatchQueue.main.async {
            self.channel?.invokeMethod("onSpeechAmplitude", arguments: dbfs)
        }
    }

    private func stopStreaming(completion: @escaping (String) -> Void) {
        guard isCapturing else {
            completion(combinedTranscript())
            return
        }
        isCapturing = false
        pendingStopCompletions.append(completion)

        audioEngine.stop()
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()

        // Wait up to 350ms for Apple's trailing final word before sealing
        DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
            self?.finishPendingStops()
        }
    }

    private func finishPendingStops() {
        let finalText = combinedTranscript()
        forceTearDownAudio()
        let callbacks = pendingStopCompletions
        pendingStopCompletions.removeAll()
        DispatchQueue.main.async {
            for cb in callbacks {
                cb(finalText)
            }
        }
    }

    private func forceTearDownAudio() {
        isCapturing = false
        isCapturingRawPcm = false
        if audioEngine.isRunning {
            audioEngine.stop()
        }
        audioEngine.inputNode.removeTap(onBus: 0)
        recognitionRequest?.endAudio()
        recognitionRequest = nil
        recognitionTask?.cancel()
        recognitionTask = nil
    }

    // MARK: - Studio-Clean Native 16,000 Hz Mono Int16 PCM Capture (Offline IndicConformer & Omnilingual ASR)

    /// Captures pure, uncolored hardware microphone audio (NO VoiceProcessingIO VoIP bandpass,
    /// NO aggressive AGC pumping, NO per-chunk AVAudioConverter boundary clicks) and downsamples
    /// continuously to exact 16,000 Hz mono Int16 LE PCM for neural ONNX speech models.
    private func startRawPcm16kCapture(completion: @escaping (Bool, String?) -> Void) {
        if isCapturing || isCapturingRawPcm {
            forceTearDownAudio()
        }

        let beginCapture: () -> Void = { [weak self] in
            guard let self = self else { return }
            do {
                let session = AVAudioSession.sharedInstance()
                try session.setCategory(
                    .playAndRecord,
                    mode: .measurement,
                    options: [.defaultToSpeaker, .allowBluetoothHFP]
                )
                try session.setActive(true, options: .notifyOthersOnDeactivation)
            } catch {
                completion(false, "Unable to activate microphone audio session: \(error.localizedDescription)")
                return
            }

            self.pcmLock.lock()
            self.rawPcm16kData.removeAll(keepingCapacity: true)
            self.rawPcm16kData.reserveCapacity(16000 * 2 * 15)
            self.resamplePhase = 0.0
            self.resampleLastSample = 0.0
            self.boxcarCarry.removeAll(keepingCapacity: true)
            self.pcmLock.unlock()

            let inputNode = self.audioEngine.inputNode
            inputNode.removeTap(onBus: 0)
            let hwFormat = inputNode.outputFormat(forBus: 0)
            guard hwFormat.sampleRate > 0 && hwFormat.channelCount > 0 else {
                completion(false, "Microphone hardware format unavailable.")
                return
            }

            let srcRate = hwFormat.sampleRate
            inputNode.installTap(onBus: 0, bufferSize: 2048, format: hwFormat) { [weak self] buffer, _ in
                guard let self = self else { return }
                self.appendCleanDownsampledBuffer(buffer, sourceSampleRate: srcRate)
                self.emitBufferAmplitude(buffer)
            }

            self.audioEngine.prepare()
            do {
                try self.audioEngine.start()
            } catch {
                inputNode.removeTap(onBus: 0)
                completion(false, "Unable to start microphone engine: \(error.localizedDescription)")
                return
            }

            self.isCapturingRawPcm = true
            completion(true, nil)
        }

        if isMicPermissionGranted() {
            beginCapture()
            return
        }

        if #available(iOS 17.0, *) {
            AVAudioApplication.requestRecordPermission { granted in
                DispatchQueue.main.async {
                    if granted {
                        beginCapture()
                    } else {
                        completion(false, "Microphone access is turned off. Please enable it in Settings.")
                    }
                }
            }
        } else {
            AVAudioSession.sharedInstance().requestRecordPermission { granted in
                DispatchQueue.main.async {
                    if granted {
                        beginCapture()
                    } else {
                        completion(false, "Microphone access is turned off. Please enable it in Settings.")
                    }
                }
            }
        }
    }

    /// Continuous phase-preserving anti-aliased resampler (48kHz / 44.1kHz / 24kHz / 16kHz -> exact 16,000 Hz Int16 LE).
    private func appendCleanDownsampledBuffer(_ buffer: AVAudioPCMBuffer, sourceSampleRate: Double) {
        guard let floatData = buffer.floatChannelData else { return }
        let frameCount = Int(buffer.frameLength)
        let chCount = Int(buffer.format.channelCount)
        guard frameCount > 0 && chCount > 0 else { return }

        // Downmix to mono Float32 cleanly
        var mono = [Float](repeating: 0, count: frameCount)
        if chCount == 1 {
            let ch0 = floatData[0]
            for i in 0..<frameCount {
                mono[i] = ch0[i]
            }
        } else {
            let invCh = 1.0 / Float(chCount)
            for i in 0..<frameCount {
                var sum: Float = 0
                for c in 0..<chCount {
                    sum += floatData[c][i]
                }
                mono[i] = sum * invCh
            }
        }

        pcmLock.lock()
        defer { pcmLock.unlock() }

        guard rawPcm16kData.count < Self.maxPcmBytes else { return }

        var outSamples: [Int16] = []
        let expectedOut = Int(Double(frameCount) * Self.targetSampleRate / sourceSampleRate) + 4
        outSamples.reserveCapacity(expectedOut)

        let ratio = sourceSampleRate / Self.targetSampleRate

        if abs(ratio - 1.0) < 0.001 {
            // Native 16,000 Hz direct pass
            for s in mono {
                let clamped = max(-1.0 as Float, min(1.0 as Float, s))
                outSamples.append(Int16(clamped * 32767.0))
            }
        } else if abs(ratio - 3.0) < 0.001 {
            // Exact iPhone 48,000 Hz -> 16,000 Hz: continuous 3-sample anti-aliased boxcar decimation
            var combined: [Float]
            if boxcarCarry.isEmpty {
                combined = mono
            } else {
                combined = boxcarCarry
                combined.append(contentsOf: mono)
                boxcarCarry.removeAll(keepingCapacity: true)
            }
            var idx = 0
            while idx + 2 < combined.count {
                let avg = (combined[idx] + combined[idx + 1] + combined[idx + 2]) * (1.0 / 3.0)
                let clamped = max(-1.0 as Float, min(1.0 as Float, avg))
                outSamples.append(Int16(clamped * 32767.0))
                idx += 3
            }
            while idx < combined.count {
                boxcarCarry.append(combined[idx])
                idx += 1
            }
        } else {
            // General rate (e.g. 44,100 Hz / 24,000 Hz / 32,000 Hz -> 16,000 Hz)
            // Continuous fractional-phase anti-aliased window average across callback boundaries
            var pos = resamplePhase
            let countDouble = Double(frameCount)
            while pos < countDouble {
                let i0 = Int(floor(pos))
                let frac = Float(pos - Double(i0))
                let sPrev: Float = i0 > 0 ? mono[i0 - 1] : resampleLastSample
                let sCurr: Float = mono[min(i0, frameCount - 1)]
                let sNext: Float = (i0 + 1 < frameCount) ? mono[i0 + 1] : sCurr
                // 3-tap anti-aliased weighted linear sample
                let interp = sCurr + (sNext - sCurr) * frac
                let smoothed = (sPrev * 0.20) + (interp * 0.60) + (sNext * 0.20)
                let clamped = max(-1.0 as Float, min(1.0 as Float, smoothed))
                outSamples.append(Int16(clamped * 32767.0))
                pos += ratio
            }
            resamplePhase = pos - countDouble
            resampleLastSample = mono[frameCount - 1]
        }

        if !outSamples.isEmpty {
            let remainingBytes = Self.maxPcmBytes - rawPcm16kData.count
            let maxAppendSamples = remainingBytes / 2
            let appendCount = min(outSamples.count, maxAppendSamples)
            if appendCount > 0 {
                outSamples.withUnsafeBytes { rawBuf in
                    if let base = rawBuf.baseAddress {
                        rawPcm16kData.append(
                            base.assumingMemoryBound(to: UInt8.self),
                            count: appendCount * 2
                        )
                    }
                }
            }
        }
    }

    private func snapshotRawPcm16kData() -> Data {
        pcmLock.lock()
        let copy = rawPcm16kData
        pcmLock.unlock()
        return copy
    }

    private func stopRawPcm16kCapture() -> Data {
        if isCapturingRawPcm {
            isCapturingRawPcm = false
            if audioEngine.isRunning {
                audioEngine.stop()
            }
            audioEngine.inputNode.removeTap(onBus: 0)
        }
        pcmLock.lock()
        let finalCopy = rawPcm16kData
        rawPcm16kData.removeAll(keepingCapacity: false)
        resamplePhase = 0.0
        resampleLastSample = 0.0
        boxcarCarry.removeAll(keepingCapacity: false)
        pcmLock.unlock()
        return finalCopy
    }
}

/// Host-App Multilingual Voice Handoff & Preferences Bridge (`RocType`).
///
/// Connects `RocTypeKeyboard` (via `roctype://dictate?lang=...&tone=...&handoff=1`
/// and `group.com.roc.type` Darwin notifications) directly to Flutter's LiveDictationScreen.
final class KeyboardAudioHandoff: NSObject {
    static let shared = KeyboardAudioHandoff()

    private var imeChannel: FlutterMethodChannel?
    private var heartbeatTimer: Timer?
    private var pendingIncomingURL: URL?

    private override init() {
        super.init()
        registerDarwinObservers()
    }

    func attachFlutterMessenger(_ messenger: FlutterBinaryMessenger) {
        NativeSpeechEngine.shared.attachFlutterMessenger(messenger)

        let channel = FlutterMethodChannel(
            name: "com.roc.type/ime_bridge",
            binaryMessenger: messenger
        )

        channel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else { return }
            switch call.method {
            case "syncKeyboardPreferences":
                if let map = call.arguments as? [String: Any] {
                    AppGroupBridge.writePreferences(map)
                }
                result(true)

            case "openIosAppSettings":
                if let url = URL(string: UIApplication.openSettingsURLString),
                   UIApplication.shared.canOpenURL(url) {
                    UIApplication.shared.open(url, options: [:]) { ok in
                        result(ok)
                    }
                } else {
                    result(false)
                }

            case "enqueuePolishedForIosKeyboard":
                if let text = call.arguments as? String, !text.isEmpty {
                    AppGroupBridge.enqueuePolishedText(text)
                }
                self.stopHeartbeat()
                result(true)

            case "isRocKeyboardEnabled":
                let keyboards = UserDefaults.standard.dictionaryRepresentation()["AppleKeyboards"] as? [String] ?? []
                let legacyMatch = keyboards.contains(where: { $0.contains("com.roc.type.keyboard") })
                let appGroupConfirmed = AppGroupBridge.isKeyboardExtensionConfirmedEnabled()
                result(legacyMatch || appGroupConfirmed)

            default:
                result(FlutterMethodNotImplemented)
            }
        }

        imeChannel = channel

        // Flush any cold-start keyboard URL that arrived before Flutter attached!
        if let pending = pendingIncomingURL {
            pendingIncomingURL = nil
            DispatchQueue.main.asyncAfter(deadline: .now() + 0.35) { [weak self] in
                _ = self?.handleIncomingURL(pending)
            }
        }
    }

    func handleIncomingURL(_ url: URL) -> Bool {
        guard url.scheme?.lowercased() == "roctype" else { return false }

        guard let channel = imeChannel else {
            pendingIncomingURL = url
            return true
        }

        let components = URLComponents(url: url, resolvingAgainstBaseURL: false)
        let tone = components?.queryItems?.first(where: { $0.name == "tone" })?.value ?? "EXECUTIVE"
        let lang = components?.queryItems?.first(where: { $0.name == "lang" })?.value ?? "en-IN"

        AppGroupBridge.setActiveTone(tone)
        AppGroupBridge.setHostAudioActive(true, tone: tone)
        startHeartbeat()

        channel.invokeMethod(
            "startIosKeyboardWhisperSession",
            arguments: ["tone": tone, "lang": lang]
        )
        return true
    }

    private func startHeartbeat() {
        heartbeatTimer?.invalidate()
        heartbeatTimer = Timer.scheduledTimer(withTimeInterval: 0.25, repeats: true) { _ in
            AppGroupBridge.touchHeartbeat(normalizedAmplitude: 0.48)
        }
    }

    private func stopHeartbeat() {
        heartbeatTimer?.invalidate()
        heartbeatTimer = nil
        AppGroupBridge.setHostAudioActive(false)
    }

    private func registerDarwinObservers() {
        let observerPtr = Unmanaged.passUnretained(self).toOpaque()

        AppGroupBridge.observeDarwinNotification(
            AppGroupBridge.notifyStopDictation,
            observer: observerPtr
        ) { _, _, _, _, _ in
            DispatchQueue.main.async {
                KeyboardAudioHandoff.shared.stopFromKeyboardAndCommit()
            }
        }

        AppGroupBridge.observeDarwinNotification(
            AppGroupBridge.notifyFixTextRequest,
            observer: observerPtr
        ) { _, _, _, _, _ in
            DispatchQueue.main.async {
                guard let req = AppGroupBridge.consumeFixTextRequest() else { return }
                KeyboardAudioHandoff.shared.polishRoughTextFromKeyboard(
                    rawText: req.text,
                    tone: req.tone
                )
            }
        }
    }

    private func stopFromKeyboardAndCommit() {
        stopHeartbeat()
        guard let channel = imeChannel else { return }
        channel.invokeMethod("stopIosKeyboardWhisperSession", arguments: nil) { response in
            if let text = response as? String, !text.trimmingCharacters(in: .whitespacesAndNewlines).isEmpty {
                AppGroupBridge.enqueuePolishedText(text)
            }
        }
    }

    private func polishRoughTextFromKeyboard(rawText: String, tone: String) {
        let prefs = AppGroupBridge.readPreferences()
        guard let channel = imeChannel else { return }
        let args: [String: Any] = [
            "rawText": rawText,
            "tone": tone,
            "polishGrammar": prefs.polishGrammar,
            "hostPackage": "ios.keyboard.host",
            "androidInputType": 1,
            "androidImeOptions": 0
        ]
        channel.invokeMethod("polishFromIme", arguments: args) { response in
            if let dict = response as? [String: Any],
               let polished = dict["polishedText"] as? String,
               !polished.isEmpty {
                AppGroupBridge.writeFixTextResponse(
                    polishedText: polished,
                    deleteCount: rawText.count
                )
            }
        }
    }
}
