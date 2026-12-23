/// Supported Voice Dictation Languages.
/// By default (`auto`), Whisper Multilingual auto-detects the spoken language
/// (English, Malayalam, Hindi, Tamil, Arabic, and 90+ languages) and outputs
/// clean text in THAT EXACT SPOKEN LANGUAGE—never forcing unwanted translation.
enum RocVoiceLanguage {
  auto('', 'auto', 'Auto (Any Language)', 'Auto'),
  english('en', 'en-IN', 'English', 'EN'),
  malayalam('ml', 'ml-IN', 'മലയാളം (Malayalam)', 'മലയാളം'),
  hindi('hi', 'hi-IN', 'हिन्दी (Hindi)', 'हिन्दी'),
  tamil('ta', 'ta-IN', 'தமிழ் (Tamil)', 'தமிழ்'),
  arabic('ar', 'ar-SA', 'العربية (Arabic)', 'عربي');

  const RocVoiceLanguage(
    this.whisperCode,
    this.bcp47Tag,
    this.displayName,
    this.shortPillLabel,
  );

  /// Empty string `""` enables automatic 99-language detection in Whisper ONNX.
  final String whisperCode;
  final String bcp47Tag;
  final String displayName;
  final String shortPillLabel;

  static RocVoiceLanguage fromCode(String? raw) {
    if (raw == null || raw.trim().isEmpty) return RocVoiceLanguage.auto;
    final clean = raw.trim().toLowerCase();
    for (final lang in RocVoiceLanguage.values) {
      if (lang.whisperCode == clean ||
          lang.bcp47Tag.toLowerCase() == clean ||
          lang.name.toLowerCase() == clean) {
        return lang;
      }
    }
    return RocVoiceLanguage.auto;
  }

  RocVoiceLanguage next() {
    final idx = (index + 1) % RocVoiceLanguage.values.length;
    return RocVoiceLanguage.values[idx];
  }
}

enum RocTone {
  executive('EXECUTIVE', 'Smart AI', 'Elevates greetings & phrasing naturally without inventing excuses'),
  polite('POLITE', 'Polite', 'Warm, courteous polish keeping your exact meaning'),
  concise('CONCISE', 'Concise', 'Short, crisp cleanup removing fillers'),
  warm('WARM', 'Clean', 'Minimal-edit grammar & punctuation fix only');

  const RocTone(this.dbValue, this.label, this.description);

  final String dbValue;
  final String label;
  final String description;

  static RocTone fromDb(String raw) {
    final upper = raw.trim().toUpperCase();
    for (final tone in RocTone.values) {
      if (tone.dbValue == upper) return tone;
    }
    return RocTone.executive;
  }

  RocTone next() {
    final nextIndex = (index + 1) % RocTone.values.length;
    return RocTone.values[nextIndex];
  }
}

enum EnglishVariant {
  enIn('EN_IN', 'International / Indian English'),
  enUs('EN_US', 'US English'),
  enGb('EN_GB', 'British English');

  const EnglishVariant(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static EnglishVariant fromDb(String raw) {
    final upper = raw.trim().toUpperCase();
    for (final variant in EnglishVariant.values) {
      if (variant.dbValue == upper) return variant;
    }
    return EnglishVariant.enIn;
  }
}

enum VocabCategory {
  person('PERSON', 'Person'),
  company('COMPANY', 'Company'),
  place('PLACE', 'Place'),
  jargon('JARGON', 'Technical / Domain'),
  custom('CUSTOM', 'Custom');

  const VocabCategory(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static VocabCategory fromDb(String raw) {
    final upper = raw.trim().toUpperCase();
    for (final cat in VocabCategory.values) {
      if (cat.dbValue == upper) return cat;
    }
    return VocabCategory.custom;
  }
}

enum RocKeyboardHeight {
  compact('COMPACT', 'Compact', 224),
  standard('STANDARD', 'Standard', 244),
  tall('TALL', 'Tall', 266);

  const RocKeyboardHeight(this.code, this.label, this.points);
  final String code;
  final String label;
  final double points;

  static RocKeyboardHeight fromCode(String? raw) {
    final upper = (raw ?? '').toUpperCase();
    for (final h in RocKeyboardHeight.values) {
      if (h.code == upper) return h;
    }
    return RocKeyboardHeight.standard;
  }
}

enum RocKeyboardThemeChoice {
  warmPaper('WARM_PAPER', 'Warm Paper'),
  pureWhite('PURE_WHITE', 'Pure White'),
  obsidianDark('OBSIDIAN_DARK', 'Obsidian Dark');

  const RocKeyboardThemeChoice(this.code, this.label);
  final String code;
  final String label;

  static RocKeyboardThemeChoice fromCode(String? raw) {
    final upper = (raw ?? '').toUpperCase();
    for (final t in RocKeyboardThemeChoice.values) {
      if (t.code == upper) return t;
    }
    return RocKeyboardThemeChoice.warmPaper;
  }
}

abstract final class RocConstants {
  static const String appName = 'RocType';
  static const String androidPackage = 'com.roc.type';
  static const String iosBundleId = 'com.roc.type';
  static const String iosKeyboardBundleId = 'com.roc.type.keyboard';
  static const String iosAppGroup = 'group.com.roc.type';

  static const int maxInjectedMemoryTokens = 350;
  static const int freeDailyPolishesLimit = 15;
  static const String rocTypeProEntitlement = 'roc_type_pro';

  static const String methodChannelIme = 'com.roc.type/ime_bridge';
  static const String methodChannelNativeSpeech = 'com.roc.type/native_speech';
  static const String eventChannelImeAudio = 'com.roc.type/ime_events';
  static const String methodChannelFoundationModels =
      'com.roc.type/foundation_models';
}
