import 'dart:async';
import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

/// User-customizable System Keyboard & Voice Typing preferences.
/// Persisted locally and synced directly to iOS (`group.com.roc.type` App Group)
/// and Android (`SharedPreferences`).
final class RocKeyboardPreferences {
  const RocKeyboardPreferences({
    this.voiceLanguage = RocVoiceLanguage.english,
    this.height = RocKeyboardHeight.standard,
    this.theme = RocKeyboardThemeChoice.warmPaper,
    this.showNumberRow = true,
    this.hapticKeyClick = true,
    this.autoCapitalize = true,
    this.doubleSpacePeriod = true,
    this.polishEnglishGrammar = true,
    this.customTranslateTargetIso = 'en',
    this.customTranslateTargetLabel = '→ EN',
    this.defaultEnhanceStyleCode = 'cleanOnly',
    this.primaryUseCases = const <String>['WhatsApp & Chat', 'Emails & Work'],
  });

  final RocVoiceLanguage voiceLanguage;
  final RocKeyboardHeight height;
  final RocKeyboardThemeChoice theme;
  final bool showNumberRow;
  final bool hapticKeyClick;
  final bool autoCapitalize;
  final bool doubleSpacePeriod;
  final bool polishEnglishGrammar;
  final String customTranslateTargetIso;
  final String customTranslateTargetLabel;
  final String defaultEnhanceStyleCode;
  final List<String> primaryUseCases;

  RocKeyboardPreferences copyWith({
    RocVoiceLanguage? voiceLanguage,
    RocKeyboardHeight? height,
    RocKeyboardThemeChoice? theme,
    bool? showNumberRow,
    bool? hapticKeyClick,
    bool? autoCapitalize,
    bool? doubleSpacePeriod,
    bool? polishEnglishGrammar,
    String? customTranslateTargetIso,
    String? customTranslateTargetLabel,
    String? defaultEnhanceStyleCode,
    List<String>? primaryUseCases,
  }) {
    return RocKeyboardPreferences(
      voiceLanguage: voiceLanguage ?? this.voiceLanguage,
      height: height ?? this.height,
      theme: theme ?? this.theme,
      showNumberRow: showNumberRow ?? this.showNumberRow,
      hapticKeyClick: hapticKeyClick ?? this.hapticKeyClick,
      autoCapitalize: autoCapitalize ?? this.autoCapitalize,
      doubleSpacePeriod: doubleSpacePeriod ?? this.doubleSpacePeriod,
      polishEnglishGrammar: polishEnglishGrammar ?? this.polishEnglishGrammar,
      customTranslateTargetIso:
          customTranslateTargetIso ?? this.customTranslateTargetIso,
      customTranslateTargetLabel:
          customTranslateTargetLabel ?? this.customTranslateTargetLabel,
      defaultEnhanceStyleCode:
          defaultEnhanceStyleCode ?? this.defaultEnhanceStyleCode,
      primaryUseCases: primaryUseCases ?? this.primaryUseCases,
    );
  }

  Map<String, dynamic> toNativeMap() => <String, dynamic>{
        'voiceLanguage': voiceLanguage.bcp47Tag,
        'whisperLangCode': voiceLanguage.whisperCode,
        'languageShortLabel': voiceLanguage.shortPillLabel,
        'keyboardHeightPts': height.points,
        'keyboardHeightCode': height.code,
        'themeCode': theme.code,
        'showNumberRow': showNumberRow,
        'hapticKeyClick': hapticKeyClick,
        'autoCapitalize': autoCapitalize,
        'doubleSpacePeriod': doubleSpacePeriod,
        'polishEnglishGrammar': polishEnglishGrammar,
        'customTranslateTargetIso': customTranslateTargetIso,
        'customTranslateTargetLabel': customTranslateTargetLabel,
        'defaultEnhanceStyleCode': defaultEnhanceStyleCode,
        'primaryUseCases': primaryUseCases,
      };
}

class KeyboardPreferencesNotifier extends Notifier<RocKeyboardPreferences> {
  static const MethodChannel _imeChannel =
      MethodChannel(RocConstants.methodChannelIme);
  static const String _storageKey = 'roctype_kb_prefs_v1';

  final FlutterSecureStorage _storage = const FlutterSecureStorage();

  @override
  RocKeyboardPreferences build() => const RocKeyboardPreferences();

  Future<void> loadSaved() async {
    try {
      final raw = await _storage.read(key: _storageKey);
      if (raw == null || raw.isEmpty) {
        _syncToNative(state);
        return;
      }
      final map = jsonDecode(raw) as Map<String, dynamic>;
      final parsedLang = RocVoiceLanguage.fromCode(
        map['voiceLanguage'] as String?,
      );
      final rawUseCases = map['primaryUseCases'];
      final parsedUseCases = rawUseCases is List
          ? rawUseCases.map((e) => e.toString()).toList(growable: false)
          : const <String>['WhatsApp & Chat', 'Emails & Work'];
      final loaded = RocKeyboardPreferences(
        voiceLanguage: parsedLang == RocVoiceLanguage.auto
            ? RocVoiceLanguage.english
            : parsedLang,
        height: RocKeyboardHeight.fromCode(map['keyboardHeightCode'] as String?),
        theme: RocKeyboardThemeChoice.fromCode(map['themeCode'] as String?),
        showNumberRow: map['showNumberRow'] as bool? ?? true,
        hapticKeyClick: map['hapticKeyClick'] as bool? ?? true,
        autoCapitalize: map['autoCapitalize'] as bool? ?? true,
        doubleSpacePeriod: map['doubleSpacePeriod'] as bool? ?? true,
        polishEnglishGrammar: map['polishEnglishGrammar'] as bool? ?? true,
        customTranslateTargetIso:
            map['customTranslateTargetIso'] as String? ?? 'en',
        customTranslateTargetLabel:
            map['customTranslateTargetLabel'] as String? ?? '→ EN',
        defaultEnhanceStyleCode:
            map['defaultEnhanceStyleCode'] as String? ?? 'cleanOnly',
        primaryUseCases: parsedUseCases,
      );
      state = loaded;
      ref.read(activeVoiceLanguageProvider.notifier).select(loaded.voiceLanguage);
      _syncToNative(loaded);
    } catch (_) {
      _syncToNative(state);
    }
  }

  void setVoiceLanguage(RocVoiceLanguage language) {
    final resolved = language == RocVoiceLanguage.auto
        ? RocVoiceLanguage.english
        : language;
    _update(state.copyWith(voiceLanguage: resolved));
    ref.read(activeVoiceLanguageProvider.notifier).select(resolved);
  }

  void setHeight(RocKeyboardHeight height) =>
      _update(state.copyWith(height: height));

  void setTheme(RocKeyboardThemeChoice theme) =>
      _update(state.copyWith(theme: theme));

  void setShowNumberRow(bool value) =>
      _update(state.copyWith(showNumberRow: value));

  void setHapticKeyClick(bool value) =>
      _update(state.copyWith(hapticKeyClick: value));

  void setAutoCapitalize(bool value) =>
      _update(state.copyWith(autoCapitalize: value));

  void setDoubleSpacePeriod(bool value) =>
      _update(state.copyWith(doubleSpacePeriod: value));

  void setPolishEnglishGrammar(bool value) =>
      _update(state.copyWith(polishEnglishGrammar: value));

  void setDefaultEnhanceStyleCode(String styleCode) =>
      _update(state.copyWith(defaultEnhanceStyleCode: styleCode));

  void setPrimaryUseCases(List<String> useCases) =>
      _update(state.copyWith(primaryUseCases: List<String>.unmodifiable(useCases)));

  void setCustomTranslateTarget({
    required String isoCode,
    required String shortLabel,
  }) =>
      _update(
        state.copyWith(
          customTranslateTargetIso: isoCode,
          customTranslateTargetLabel: '→ $shortLabel',
        ),
      );

  void _update(RocKeyboardPreferences next) {
    state = next;
    unawaited(_persistAndSync(next));
  }

  Future<void> _persistAndSync(RocKeyboardPreferences prefs) async {
    try {
      await _storage.write(
        key: _storageKey,
        value: jsonEncode(prefs.toNativeMap()),
      );
    } catch (_) {}
    _syncToNative(prefs);
  }

  void _syncToNative(RocKeyboardPreferences prefs) {
    if (kIsWeb) return;
    unawaited(
      _imeChannel
          .invokeMethod<void>('syncKeyboardPreferences', prefs.toNativeMap())
          .catchError((_) {}),
    );
  }
}

final keyboardPreferencesProvider =
    NotifierProvider<KeyboardPreferencesNotifier, RocKeyboardPreferences>(
  KeyboardPreferencesNotifier.new,
);
