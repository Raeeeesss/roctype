import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/security/privacy_guard.dart';
import 'package:roc_type/features/gec_rewriter/gec_models.dart';
import 'package:roc_type/features/gec_rewriter/roc_polish_pipeline.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

/// Handles Clipboard Copy, Universal Cross-App Share, System Keyboard Setup,
/// and Bidirectional Native Keyboard Voice & Text Polish IPC (`RocTypeImeService`
/// on Android and `RocTypeKeyboard` + `KeyboardAudioHandoff` on iOS).
final class RocShareAndKeyboardService {
  RocShareAndKeyboardService(this._pipeline, this._voiceEngine) {
    _bindNativeImeMethodHandler();
  }

  final RocPolishPipeline _pipeline;
  final RocVoiceCaptureEngine _voiceEngine;
  final MethodChannel _imeChannel =
      const MethodChannel(RocConstants.methodChannelIme);

  void Function(String tone, String lang)? onExternalDictationDeepLink;

  void _bindNativeImeMethodHandler() {
    if (kIsWeb) return;
    _imeChannel.setMethodCallHandler((call) async {
      switch (call.method) {
        case 'polishFromIme':
          final args = Map<String, dynamic>.from(
            (call.arguments as Map<Object?, Object?>?) ??
                const <Object?, Object?>{},
          );
          final rawText = (args['rawText'] as String?) ?? '';
          final toneRaw = (args['tone'] as String?) ?? 'EXECUTIVE';
          final polishGrammar = (args['polishGrammar'] as bool?) ?? true;
          final hostPkg = args['hostPackage'] as String?;
          final inputType = (args['androidInputType'] as int?) ?? 0;
          final imeOptions = (args['androidImeOptions'] as int?) ?? 0;

          final privacy = PrivacyGuard.evaluate(
            androidInputType: inputType,
            androidImeOptions: imeOptions,
            candidateTranscript: rawText,
          );
          if (privacy.isSensitiveField && !privacy.allowVoiceCapture) {
            return <String, dynamic>{
              'polishedText': '',
              'blockedByPrivacyGuard': true,
            };
          }

          if (!polishGrammar) {
            final cleanVerbatim = rawText.trim();
            return <String, dynamic>{
              'polishedText': cleanVerbatim,
              'appliedTone': toneRaw,
              'latencyMs': 0,
              'blockedByPrivacyGuard': false,
            };
          }

          final result = await _pipeline.polish(
            PolishRequest(
              rawSpokenText: rawText,
              requestedTone: RocTone.fromDb(toneRaw),
              hostAppPackage: hostPkg,
              useAppMemoryToneIfUnset: args['tone'] == null,
              privacy: privacy,
            ),
          );
          return <String, dynamic>{
            'polishedText': result.polishedText,
            'appliedTone': result.appliedTone.dbValue,
            'latencyMs': result.latencyMs,
            'blockedByPrivacyGuard': false,
          };

        case 'startIosKeyboardWhisperSession':
          final args = Map<String, dynamic>.from(
            (call.arguments as Map<Object?, Object?>?) ??
                const <Object?, Object?>{},
          );
          final langRaw = (args['lang'] as String?) ?? 'auto';
          final toneRaw = (args['tone'] as String?) ?? 'EXECUTIVE';
          final lang = RocVoiceLanguage.fromCode(langRaw);
          onExternalDictationDeepLink?.call(toneRaw, lang.bcp47Tag);
          return true;

        case 'stopIosKeyboardWhisperSession':
          final raw = await _voiceEngine.stopAndRelease();
          if (raw.isEmpty) return '';
          final polished = await _pipeline.polish(
            PolishRequest(rawSpokenText: raw),
          );
          return polished.polishedText;

        case 'onIosKeyboardDictationHandoff':
          final tone = (call.arguments as String?) ?? 'EXECUTIVE';
          onExternalDictationDeepLink?.call(tone, 'auto');
          return true;
      }
      return null;
    });
  }

  Future<void> copyPolishedText(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    await Clipboard.setData(ClipboardData(text: clean));
    await RocHaptics.tapLight();
  }

  Future<void> shareAnywhere(String text) async {
    final clean = text.trim();
    if (clean.isEmpty) return;
    await RocHaptics.tapLight();
    try {
      await SharePlus.instance.share(ShareParams(text: clean));
    } catch (_) {
      await copyPolishedText(clean);
    }
  }

  /// Opens Android System Input Method Settings or iOS RocType App Settings
  /// (`UIApplication.openSettingsURLString` via native bridge) so the user can
  /// enable the `RocType` keyboard in 1 tap.
  Future<bool> openSystemKeyboardSetup() async {
    if (kIsWeb) return false;
    try {
      if (Platform.isAndroid) {
        final ok =
            await _imeChannel.invokeMethod<bool>('openAndroidImeSettings');
        return ok ?? false;
      }
      if (Platform.isIOS) {
        final ok = await _imeChannel.invokeMethod<bool>('openIosAppSettings');
        if (ok == true) return true;
        final settingsUri = Uri.parse('app-settings:');
        if (await canLaunchUrl(settingsUri)) {
          return await launchUrl(settingsUri);
        }
      }
    } catch (_) {
      return false;
    }
    return false;
  }

  Future<bool> showAndroidKeyboardPicker() async {
    if (kIsWeb || !Platform.isAndroid) return false;
    try {
      final ok =
          await _imeChannel.invokeMethod<bool>('showAndroidImePicker');
      return ok ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<bool> isRocKeyboardEnabled() async {
    if (kIsWeb) return false;
    try {
      final enabled =
          await _imeChannel.invokeMethod<bool>('isRocKeyboardEnabled');
      return enabled ?? false;
    } catch (_) {
      return false;
    }
  }
}

final rocShareAndKeyboardServiceProvider =
    Provider<RocShareAndKeyboardService>((ref) {
  final pipeline = ref.watch(rocPolishPipelineProvider);
  final voice = ref.watch(rocVoiceCaptureEngineProvider);
  return RocShareAndKeyboardService(pipeline, voice);
});
