/// Hard Privacy Invariant Guard matching Android `android.text.InputType` and
/// `EditorInfo.imeOptions` bitmasks as well as iOS `UITextInputTraits` and
/// user-toggled Incognito Dictation Mode.
final class PrivacyDecision {
  const PrivacyDecision({
    required this.isSensitiveField,
    required this.allowVoiceCapture,
    required this.allowMemoryLearning,
    required this.allowHistoryPersistence,
    required this.reason,
  });

  static const PrivacyDecision standardAllowed = PrivacyDecision(
    isSensitiveField: false,
    allowVoiceCapture: true,
    allowMemoryLearning: true,
    allowHistoryPersistence: true,
    reason: 'standard_editorial_input',
  );

  final bool isSensitiveField;
  final bool allowVoiceCapture;
  final bool allowMemoryLearning;
  final bool allowHistoryPersistence;
  final String reason;
}

abstract final class PrivacyGuard {
  // Exact Android android.text.InputType constants (API 34–37)
  static const int typeMaskClass = 0x0000000f;
  static const int typeMaskVariation = 0x00000ff0;

  static const int typeClassText = 0x00000001;
  static const int typeClassNumber = 0x00000002;

  static const int typeTextVariationPassword = 0x00000080;
  static const int typeTextVariationVisiblePassword = 0x00000090;
  static const int typeTextVariationWebPassword = 0x000000e0;
  static const int typeNumberVariationPassword = 0x00000010;

  // Android EditorInfo.IME_FLAG_NO_PERSONALIZED_LEARNING (API 26+)
  static const int imeFlagNoPersonalizedLearning = 0x01000000;

  static final RegExp _otpOrCardPattern = RegExp(
    r'(\b\d{4}[-\s]?\d{4}[-\s]?\d{4}[-\s]?\d{4}\b|\b(?:otp|cvv|passcode|pin)\s*(?:is|:)?\s*\d{4,8}\b)',
    caseSensitive: false,
  );

  /// Evaluates Android `EditorInfo.inputType`, `EditorInfo.imeOptions`, iOS
  /// `isSecureTextEntry`, and user `isIncognito` state.
  static PrivacyDecision evaluate({
    int androidInputType = 0,
    int androidImeOptions = 0,
    bool iosSecureTextEntry = false,
    bool isIncognitoMode = false,
    bool memoryLearningPaused = false,
    String? candidateTranscript,
  }) {
    if (iosSecureTextEntry || isAndroidPasswordInputType(androidInputType)) {
      return const PrivacyDecision(
        isSensitiveField: true,
        allowVoiceCapture: false,
        allowMemoryLearning: false,
        allowHistoryPersistence: false,
        reason: 'password_or_pin_field_detected',
      );
    }

    if ((androidImeOptions & imeFlagNoPersonalizedLearning) != 0) {
      return const PrivacyDecision(
        isSensitiveField: false,
        allowVoiceCapture: true,
        allowMemoryLearning: false,
        allowHistoryPersistence: false,
        reason: 'host_requested_no_personalized_learning',
      );
    }

    if (isIncognitoMode) {
      return const PrivacyDecision(
        isSensitiveField: false,
        allowVoiceCapture: true,
        allowMemoryLearning: false,
        allowHistoryPersistence: false,
        reason: 'incognito_dictation_mode',
      );
    }

    if (candidateTranscript != null &&
        containsSensitiveSecretPattern(candidateTranscript)) {
      return const PrivacyDecision(
        isSensitiveField: true,
        allowVoiceCapture: true,
        allowMemoryLearning: false,
        allowHistoryPersistence: false,
        reason: 'otp_or_payment_card_pattern_detected',
      );
    }

    if (memoryLearningPaused) {
      return const PrivacyDecision(
        isSensitiveField: false,
        allowVoiceCapture: true,
        allowMemoryLearning: false,
        allowHistoryPersistence: true,
        reason: 'user_paused_memory_learning',
      );
    }

    return PrivacyDecision.standardAllowed;
  }

  static bool isAndroidPasswordInputType(int inputType) {
    if (inputType == 0) return false;
    final inputClass = inputType & typeMaskClass;
    final variation = inputType & typeMaskVariation;

    if (inputClass == typeClassText) {
      return variation == typeTextVariationPassword ||
          variation == typeTextVariationVisiblePassword ||
          variation == typeTextVariationWebPassword;
    }

    if (inputClass == typeClassNumber) {
      return variation == typeNumberVariationPassword;
    }

    return false;
  }

  static bool containsSensitiveSecretPattern(String text) {
    if (text.isEmpty) return false;
    return _otpOrCardPattern.hasMatch(text);
  }
}
