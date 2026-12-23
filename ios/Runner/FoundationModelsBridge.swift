import Flutter
import Foundation
#if canImport(FoundationModels)
import FoundationModels
#endif

#if canImport(FoundationModels)
@available(iOS 26.0, *)
@Generable
struct PolishedDictationOutput {
    var polishedText: String
}
#endif

/// Native iOS 26+ Apple Intelligence `FoundationModels` Neural Spoken-Language
/// Analyzer & Rewriter (`SystemLanguageModel.default` — 0 MB download, 100% free
/// local Neural Engine execution).
final class FoundationModelsBridge {
    static let shared = FoundationModelsBridge()

    private static let channelName = "com.roc.type/foundation_models"
    private var activeTask: Task<Void, Never>?

    private init() {}

    func register(with messenger: FlutterBinaryMessenger) {
        let channel = FlutterMethodChannel(
            name: Self.channelName,
            binaryMessenger: messenger
        )

        channel.setMethodCallHandler { [weak self] call, result in
            guard let self = self else { return }
            switch call.method {
            case "checkAvailability":
                result(self.availabilityDictionary())

            case "rewriteDictation":
                guard let args = call.arguments as? [String: Any],
                      let prompt = args["prompt"] as? String else {
                    result(["available": false, "polishedText": ""])
                    return
                }
                let instructions = (args["systemInstruction"] as? String) ?? Self.defaultSystemPrompt

                // Cancel any older superseded live-streaming rewrite task so the
                // latest spoken clause gets immediate Neural Engine priority!
                self.activeTask?.cancel()
                self.activeTask = Task {
                    let rewritten = await self.rewriteOnDevice(
                        instructions: instructions,
                        prompt: prompt
                    )
                    guard !Task.isCancelled else {
                        DispatchQueue.main.async {
                            result(["available": false, "cancelled": true, "polishedText": ""])
                        }
                        return
                    }
                    DispatchQueue.main.async {
                        if let text = rewritten, !text.isEmpty {
                            result(["available": true, "polishedText": text])
                        } else {
                            result(["available": false, "polishedText": ""])
                        }
                    }
                }

            default:
                result(FlutterMethodNotImplemented)
            }
        }
    }

    func availabilityDictionary() -> [String: Any] {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            switch SystemLanguageModel.default.availability {
            case .available:
                return ["available": true, "status": "available"]
            case .unavailable(.deviceNotEligible):
                return ["available": false, "status": "deviceNotEligible"]
            case .unavailable(.appleIntelligenceNotEnabled):
                return ["available": false, "status": "appleIntelligenceNotEnabled"]
            case .unavailable(.modelNotReady):
                return ["available": false, "status": "modelNotReady"]
            case .unavailable(_):
                return ["available": false, "status": "unavailable"]
            }
        }
        #endif
        return ["available": false, "status": "unsupportedOS"]
    }

    func rewriteOnDevice(instructions: String, prompt: String) async -> String? {
        #if canImport(FoundationModels)
        if #available(iOS 26.0, *) {
            guard case .available = SystemLanguageModel.default.availability else {
                return nil
            }
            // Isolated per-request LanguageModelSession prevents cross-utterance
            // contamination AND avoids `session.isResponding` drops during live speech!
            let session = LanguageModelSession(instructions: instructions)
            do {
                let plainResponse = try await session.respond(to: prompt)
                let cleaned = plainResponse.content
                    .trimmingCharacters(in: .whitespacesAndNewlines)
                    .trimmingCharacters(in: CharacterSet(charactersIn: "\""))
                if !cleaned.isEmpty {
                    return cleaned
                }
            } catch {
                if Task.isCancelled { return nil }
                // Fallback to @Generable structured output if plain string hit a formatting guardrail
                do {
                    let structured = try await session.respond(
                        to: prompt,
                        generating: PolishedDictationOutput.self
                    )
                    return structured.content.polishedText.trimmingCharacters(
                        in: .whitespacesAndNewlines
                    )
                } catch {
                    return nil
                }
            }
        }
        #endif
        return nil
    }

    static let defaultSystemPrompt = """
    You are RocType AI, an intelligent real-time spoken-language analyzer and rewriter.
    1. Keep output in the EXACT SAME language as the input.
    2. Analyze the speaker's raw spoken sentence and rewrite the sentence itself cleanly in the requested tone/style.
    3. Resolve mid-sentence self-corrections, stutters, and broken spoken grammar.
    4. NEVER simply paste generic boilerplate sentences (like "Please let me know if you need anything further") onto an unedited sentence.
    5. Preserve proper nouns, brand acronyms, numbers, and times accurately.
    6. NEVER answer questions as a chatbot and NEVER invent fake reasons, illnesses, or places. Output ONLY the rewritten text.
    """
}
