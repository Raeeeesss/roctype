import Foundation

/// Shared App Group (`group.com.roc.type`) + Darwin Notification IPC connecting
/// `Runner` (Host App + Malayalam IndicConformer / Apple Live Speech / Smart AI)
/// and `RocTypeKeyboard` (`UIInputViewController`, `< 45 MB` Jetsam budget).
final class AppGroupBridge {
    static let appGroupId = "group.com.roc.type"

    static let notifyPolishedReady = "com.roc.type.darwin.polishedReady"
    static let notifyStopDictation = "com.roc.type.darwin.stopDictation"
    static let notifyFixTextRequest = "com.roc.type.darwin.fixTextRequest"
    static let notifyFixTextResponse = "com.roc.type.darwin.fixTextResponse"
    static let notifyPreferencesUpdated = "com.roc.type.darwin.prefsUpdated"

    private static let keyAudioActive = "roc_host_audio_active"
    private static let keyAudioHeartbeat = "roc_host_audio_heartbeat_ts"
    private static let keyActiveTone = "roc_active_tone"
    private static let keyVoiceLanguage = "roc_voice_lang"
    private static let keyLanguageLabel = "roc_voice_lang_label"
    private static let keyKeyboardHeight = "roc_kb_height_pts"
    private static let keyThemeCode = "roc_kb_theme_code"
    private static let keyShowNumberRow = "roc_kb_number_row"
    private static let keyHapticClick = "roc_kb_haptics"
    private static let keyAutoCapitalize = "roc_kb_autocap"
    private static let keyDoubleSpacePeriod = "roc_kb_doublespace"
    private static let keyPolishGrammar = "roc_kb_polish_grammar"
    private static let keyCustomTranslateIso = "roc_kb_custom_tr_iso"
    private static let keyCustomTranslateLabel = "roc_kb_custom_tr_label"
    private static let keyKeyboardExtensionConfirmed = "roc_kb_extension_confirmed_v1"
    private static let keyKeyboardExtensionLastSeen = "roc_kb_extension_last_seen_ts"

    private static let keyPendingPolishedQueue = "roc_pending_polished_queue"
    private static let keyLiveAmplitude = "roc_live_amplitude"
    private static let keyFixInputText = "roc_fix_input_text"
    private static let keyFixInputLength = "roc_fix_input_len"
    private static let keyFixOutputText = "roc_fix_output_text"

    static var sharedDefaults: UserDefaults? {
        UserDefaults(suiteName: appGroupId)
    }

    static var hasFullAccessToAppGroup: Bool {
        guard let defaults = sharedDefaults else { return false }
        let probe = "roc_probe_\(Int(Date().timeIntervalSince1970))"
        defaults.set(probe, forKey: "roc_full_access_probe")
        return defaults.string(forKey: "roc_full_access_probe") == probe
    }

    // MARK: - Reliable iOS 18–26+ Keyboard Enabled Confirmation

    static func markKeyboardExtensionActive() {
        guard let defaults = sharedDefaults else { return }
        defaults.set(true, forKey: keyKeyboardExtensionConfirmed)
        defaults.set(Date().timeIntervalSince1970, forKey: keyKeyboardExtensionLastSeen)
    }

    static func isKeyboardExtensionConfirmedEnabled() -> Bool {
        guard let defaults = sharedDefaults else { return false }
        return defaults.bool(forKey: keyKeyboardExtensionConfirmed)
    }

    // MARK: - Synced Keyboard Preferences

    struct KeyboardPrefs {
        var voiceLanguageTag: String
        var languageShortLabel: String
        var keyboardHeightPoints: Double
        var themeCode: String
        var showNumberRow: Bool
        var hapticKeyClick: Bool
        var autoCapitalize: Bool
        var doubleSpacePeriod: Bool
        var polishGrammar: Bool
        var customTranslateIso: String
        var customTranslateLabel: String
    }

    static func writePreferences(_ map: [String: Any]) {
        guard let defaults = sharedDefaults else { return }
        if let lang = map["voiceLanguage"] as? String {
            defaults.set(lang, forKey: keyVoiceLanguage)
        }
        if let label = map["languageShortLabel"] as? String {
            defaults.set(label, forKey: keyLanguageLabel)
        }
        if let pts = (map["keyboardHeightPts"] as? Double) ?? (map["keyboardHeightPoints"] as? Double) {
            defaults.set(pts, forKey: keyKeyboardHeight)
        }
        if let theme = map["themeCode"] as? String {
            defaults.set(theme, forKey: keyThemeCode)
        }
        if let numRow = map["showNumberRow"] as? Bool {
            defaults.set(numRow, forKey: keyShowNumberRow)
        }
        if let haptics = map["hapticKeyClick"] as? Bool {
            defaults.set(haptics, forKey: keyHapticClick)
        }
        if let autoCap = map["autoCapitalize"] as? Bool {
            defaults.set(autoCap, forKey: keyAutoCapitalize)
        }
        if let dbl = map["doubleSpacePeriod"] as? Bool {
            defaults.set(dbl, forKey: keyDoubleSpacePeriod)
        }
        if let polish = map["polishEnglishGrammar"] as? Bool {
            defaults.set(polish, forKey: keyPolishGrammar)
        }
        if let trIso = map["customTranslateTargetIso"] as? String, !trIso.isEmpty {
            defaults.set(trIso, forKey: keyCustomTranslateIso)
        }
        if let trLabel = map["customTranslateTargetLabel"] as? String, !trLabel.isEmpty {
            defaults.set(trLabel, forKey: keyCustomTranslateLabel)
        }
        postDarwinNotification(notifyPreferencesUpdated)
    }

    static func readPreferences() -> KeyboardPrefs {
        guard let defaults = sharedDefaults else {
            return KeyboardPrefs(
                voiceLanguageTag: "en-IN",
                languageShortLabel: "EN",
                keyboardHeightPoints: 244.0,
                themeCode: "WARM_PAPER",
                showNumberRow: true,
                hapticKeyClick: true,
                autoCapitalize: true,
                doubleSpacePeriod: true,
                polishGrammar: true,
                customTranslateIso: "es",
                customTranslateLabel: "→ ES"
            )
        }
        let height = defaults.double(forKey: keyKeyboardHeight)
        let numRowObj = defaults.object(forKey: keyShowNumberRow) as? Bool
        let hapticsObj = defaults.object(forKey: keyHapticClick) as? Bool
        let autoCapObj = defaults.object(forKey: keyAutoCapitalize) as? Bool
        let dblObj = defaults.object(forKey: keyDoubleSpacePeriod) as? Bool
        let polishObj = defaults.object(forKey: keyPolishGrammar) as? Bool

        let rawTag = defaults.string(forKey: keyVoiceLanguage) ?? "en-IN"
        let resolvedTag = (rawTag == "auto" || rawTag.isEmpty) ? "en-IN" : rawTag
        let rawLabel = defaults.string(forKey: keyLanguageLabel) ?? "EN"
        let resolvedLabel = (rawLabel == "Auto" || rawLabel.isEmpty) ? "EN" : rawLabel

        return KeyboardPrefs(
            voiceLanguageTag: resolvedTag,
            languageShortLabel: resolvedLabel,
            keyboardHeightPoints: height >= 200 ? height : 244.0,
            themeCode: defaults.string(forKey: keyThemeCode) ?? "WARM_PAPER",
            showNumberRow: numRowObj ?? true,
            hapticKeyClick: hapticsObj ?? true,
            autoCapitalize: autoCapObj ?? true,
            doubleSpacePeriod: dblObj ?? true,
            polishGrammar: polishObj ?? true,
            customTranslateIso: defaults.string(forKey: keyCustomTranslateIso) ?? "es",
            customTranslateLabel: defaults.string(forKey: keyCustomTranslateLabel) ?? "→ ES"
        )
    }

    static func setKeyboardLanguage(tag: String, label: String) {
        sharedDefaults?.set(tag, forKey: keyVoiceLanguage)
        sharedDefaults?.set(label, forKey: keyLanguageLabel)
    }

    // MARK: - Host Audio Session State

    static func setHostAudioActive(_ active: Bool, tone: String = "EXECUTIVE") {
        guard let defaults = sharedDefaults else { return }
        defaults.set(active, forKey: keyAudioActive)
        defaults.set(Date().timeIntervalSince1970, forKey: keyAudioHeartbeat)
        defaults.set(tone, forKey: keyActiveTone)
    }

    static func isHostAudioSessionAlive() -> Bool {
        guard let defaults = sharedDefaults else { return false }
        let active = defaults.bool(forKey: keyAudioActive)
        let lastBeat = defaults.double(forKey: keyAudioHeartbeat)
        return active && (Date().timeIntervalSince1970 - lastBeat) < 60.0
    }

    static func touchHeartbeat(normalizedAmplitude: Float) {
        guard let defaults = sharedDefaults else { return }
        defaults.set(Date().timeIntervalSince1970, forKey: keyAudioHeartbeat)
        defaults.set(normalizedAmplitude, forKey: keyLiveAmplitude)
    }

    static func readLiveAmplitude() -> Float {
        sharedDefaults?.float(forKey: keyLiveAmplitude) ?? 0.0
    }

    static func setActiveTone(_ tone: String) {
        sharedDefaults?.set(tone, forKey: keyActiveTone)
    }

    static func getActiveTone() -> String {
        sharedDefaults?.string(forKey: keyActiveTone) ?? "EXECUTIVE"
    }

    // MARK: - Polished Text Queue

    static func enqueuePolishedText(_ text: String) {
        guard let defaults = sharedDefaults, !text.isEmpty else { return }
        var queue = defaults.stringArray(forKey: keyPendingPolishedQueue) ?? []
        queue.append(text)
        defaults.set(queue, forKey: keyPendingPolishedQueue)
        postDarwinNotification(notifyPolishedReady)
    }

    static func drainPolishedTextQueue() -> [String] {
        guard let defaults = sharedDefaults else { return [] }
        let queue = defaults.stringArray(forKey: keyPendingPolishedQueue) ?? []
        if !queue.isEmpty {
            defaults.removeObject(forKey: keyPendingPolishedQueue)
        }
        return queue
    }

    // MARK: - 1-Tap Fix Text IPC

    static func requestFixText(rawText: String, tone: String) {
        guard let defaults = sharedDefaults else { return }
        defaults.set(rawText, forKey: keyFixInputText)
        defaults.set(rawText.count, forKey: keyFixInputLength)
        defaults.set(tone, forKey: keyActiveTone)
        defaults.removeObject(forKey: keyFixOutputText)
        postDarwinNotification(notifyFixTextRequest)
    }

    static func consumeFixTextRequest() -> (text: String, tone: String)? {
        guard let defaults = sharedDefaults,
              let raw = defaults.string(forKey: keyFixInputText),
              !raw.isEmpty else { return nil }
        let tone = defaults.string(forKey: keyActiveTone) ?? "EXECUTIVE"
        defaults.removeObject(forKey: keyFixInputText)
        return (raw, tone)
    }

    static func writeFixTextResponse(polishedText: String, deleteCount: Int) {
        guard let defaults = sharedDefaults else { return }
        defaults.set(polishedText, forKey: keyFixOutputText)
        defaults.set(deleteCount, forKey: keyFixInputLength)
        postDarwinNotification(notifyFixTextResponse)
    }

    static func consumeFixTextResponse() -> (polishedText: String, deleteCount: Int)? {
        guard let defaults = sharedDefaults,
              let polished = defaults.string(forKey: keyFixOutputText),
              !polished.isEmpty else { return nil }
        let len = defaults.integer(forKey: keyFixInputLength)
        defaults.removeObject(forKey: keyFixOutputText)
        return (polished, len)
    }

    // MARK: - Darwin Notifications

    static func postDarwinNotification(_ name: String) {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        let cfName = CFNotificationName(name as CFString)
        CFNotificationCenterPostNotification(center, cfName, nil, nil, true)
    }

    static func observeDarwinNotification(
        _ name: String,
        observer: UnsafeRawPointer,
        callback: @escaping CFNotificationCallback
    ) {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        CFNotificationCenterAddObserver(
            center,
            observer,
            callback,
            name as CFString,
            nil,
            .deliverImmediately
        )
    }

    static func removeDarwinObserver(_ observer: UnsafeRawPointer) {
        let center = CFNotificationCenterGetDarwinNotifyCenter()
        CFNotificationCenterRemoveEveryObserver(center, observer)
    }
}
