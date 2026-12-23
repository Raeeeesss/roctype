import 'dart:async';

import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/constants/roc_language_catalog.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/gec_rewriter/roc_deep_syntactic_rewriter.dart';
import 'package:roc_type/features/gec_rewriter/roc_polish_pipeline.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';
import 'package:roc_type/features/memory_engine/passive_memory_learner.dart';
import 'package:roc_type/features/paywall/roc_entitlement_service.dart';
import 'package:roc_type/features/settings/keyboard_preferences.dart';
import 'package:roc_type/features/studio/widgets/roc_editorial_widgets.dart';
import 'package:roc_type/features/templates/roc_writing_analyzer.dart';
import 'package:roc_type/features/translation/roc_translation_service.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

/// Focused **176+ Languages Voice, Auto-Translate, AI Polish & Writing Analyzer**
/// Canvas (`Voice` Tab & `/dictate` Keyboard Handoff) for **RocType**.
class LiveDictationScreen extends ConsumerStatefulWidget {
  const LiveDictationScreen({
    super.key,
    this.embeddedInTab = false,
    this.initialTone = RocTone.executive,
    this.initialLanguage,
    this.initialSeedBrokenSpeech,
    this.autoStartCapture = false,
    this.fromKeyboardHandoff = false,
  });

  final bool embeddedInTab;
  final RocTone initialTone;
  final RocVoiceLanguage? initialLanguage;
  final String? initialSeedBrokenSpeech;
  final bool autoStartCapture;
  final bool fromKeyboardHandoff;

  @override
  ConsumerState<LiveDictationScreen> createState() =>
      _LiveDictationScreenState();
}

class _LiveDictationScreenState extends ConsumerState<LiveDictationScreen> {
  static const MethodChannel _imeChannel =
      MethodChannel(RocConstants.methodChannelIme);

  RocEnhanceStyle _enhanceStyle = RocEnhanceStyle.cleanOnly;
  RocLanguageEntry _spokenEntry = RocLanguageCatalog.byCode('en');
  String _translateTargetIso = 'same'; // 'same' OR any of 200+ ISO codes

  bool _isRecording = false;
  bool _isProcessingFinal = false;
  bool _isTranslating = false;
  bool _isAiAnalyzingLive = false;
  bool _showRawSpoken = false;
  bool _isEditingInline = false;
  bool _editingExistingTranscript = false;
  bool _quotaUpgradeNeeded = false;
  bool _permissionActionNeeded = false;
  bool _universalDownloadNeeded = false;
  bool _isDownloadingUniversalPack = false;
  double _universalDownloadProgress = 0.0;
  int _polishGenerationSeq = 0;
  Timer? _liveStreamPolishDebounce;
  Timer? _inlineTypingPolishDebounce;
  String _liveInlinePreview = '';
  String? _statusHint;
  String? _lastHistoryRecordId;

  String _rawSpokenText = '';
  String _polishedText = '';
  String _translatedText = '';
  VocabularyLearningSuggestion? _pendingMemorySuggestion;

  VoiceAmplitudeFrame _amplitudeFrame = VoiceAmplitudeFrame.idle();
  StreamSubscription<VoiceAmplitudeFrame>? _ampSub;
  StreamSubscription<String>? _rawSub;
  StreamSubscription<void>? _pauseSub;
  StreamSubscription<String>? _errSub;

  final ScrollController _scrollController = ScrollController();
  final TextEditingController _inlineEditController = TextEditingController();

  @override
  void initState() {
    super.initState();
    if (widget.initialTone == RocTone.polite) {
      _enhanceStyle = RocEnhanceStyle.professional;
    } else if (widget.initialTone == RocTone.concise) {
      _enhanceStyle = RocEnhanceStyle.concise;
    }
    _bindVoiceEngineStreams();

    WidgetsBinding.instance.addPostFrameCallback((_) async {
      final prefs = ref.read(keyboardPreferencesProvider);
      if (widget.embeddedInTab) {
        _enhanceStyle = switch (prefs.defaultEnhanceStyleCode) {
          'smartAi' => RocEnhanceStyle.smartAi,
          'professional' => RocEnhanceStyle.professional,
          'friendly' => RocEnhanceStyle.friendly,
          'concise' => RocEnhanceStyle.concise,
          'expand' => RocEnhanceStyle.expand,
          _ => RocEnhanceStyle.cleanOnly,
        };
      }
      if (widget.initialLanguage != null) {
        ref
            .read(keyboardPreferencesProvider.notifier)
            .setVoiceLanguage(widget.initialLanguage!);
        _spokenEntry = RocLanguageCatalog.byCode(
          widget.initialLanguage!.whisperCode.isEmpty
              ? 'en'
              : widget.initialLanguage!.whisperCode,
        );
      } else {
        _spokenEntry = RocLanguageCatalog.byCode(
          prefs.voiceLanguage.whisperCode.isEmpty
              ? 'en'
              : prefs.voiceLanguage.whisperCode,
        );
      }
      if (mounted) setState(() {});

      final seed = widget.initialSeedBrokenSpeech;
      if (seed != null && seed.trim().isNotEmpty) {
        _rawSpokenText = seed.trim();
        await _runLivePolish(persistFinal: true);
      } else if (widget.autoStartCapture) {
        await _toggleRecording();
      }
    });
  }

  String get _sessionOwner =>
      widget.fromKeyboardHandoff ? 'keyboard_handoff' : 'voice_tab';

  void _bindVoiceEngineStreams() {
    final voice = ref.read(rocVoiceCaptureEngineProvider);
    _ampSub = voice.amplitudeStream.listen((frame) {
      if (!mounted || voice.activeSessionOwner != _sessionOwner) return;
      setState(() => _amplitudeFrame = frame);
    });

    _rawSub = voice.rawTranscriptStream.listen((raw) {
      if (!mounted || voice.activeSessionOwner != _sessionOwner) return;
      final trimmedRaw = raw.trim();
      final prefs = ref.read(keyboardPreferencesProvider);
      // Instant < 3 ms live syntactic AI rewrite word-by-word as the user speaks!
      final instantLiveRewrite = prefs.polishEnglishGrammar && trimmedRaw.isNotEmpty
          ? RocDeepSyntacticRewriter.rewrite(
              rawText: trimmedRaw,
              style: _enhanceStyle,
            )
          : trimmedRaw;

      setState(() {
        _rawSpokenText = raw;
        if (instantLiveRewrite.isNotEmpty) {
          _polishedText = instantLiveRewrite;
        }
        _statusHint = null;
        _permissionActionNeeded = false;
      });

      // Debounced real-time Neural AI SLM + Live Translation pass while speaking!
      _liveStreamPolishDebounce?.cancel();
      if (trimmedRaw.isNotEmpty) {
        _liveStreamPolishDebounce = Timer(
          const Duration(milliseconds: 340),
          () {
            if (!mounted || _rawSpokenText.trim().isEmpty) return;
            unawaited(_runLivePolish(persistFinal: false));
          },
        );
      }
    });

    _pauseSub = voice.clausePauseStream.listen((_) {
      if (!mounted ||
          voice.activeSessionOwner != _sessionOwner ||
          _rawSpokenText.trim().isEmpty) {
        return;
      }
      unawaited(_runLivePolish(persistFinal: false));
    });

    _errSub = voice.errorStream.listen((err) {
      if (!mounted || voice.activeSessionOwner != _sessionOwner) return;
      setState(() {
        _statusHint = err;
        _permissionActionNeeded = err.toLowerCase().contains('permission') ||
            err.toLowerCase().contains('settings') ||
            err.toLowerCase().contains('access');
      });
    });
  }

  @override
  void dispose() {
    _liveStreamPolishDebounce?.cancel();
    _inlineTypingPolishDebounce?.cancel();
    _ampSub?.cancel();
    _rawSub?.cancel();
    _pauseSub?.cancel();
    _errSub?.cancel();
    _scrollController.dispose();
    _inlineEditController.dispose();
    super.dispose();
  }

  Future<void> _selectSpokenLanguage(RocLanguageEntry entry) async {
    await RocHaptics.tapLight();
    if (_isRecording) {
      await ref.read(rocVoiceCaptureEngineProvider).stopAndRelease();
      if (mounted) setState(() => _isRecording = false);
    }
    setState(() {
      _spokenEntry = entry;
      _statusHint = null;
      _permissionActionNeeded = false;
      _universalDownloadNeeded = false;
    });
    // Sync standard quick language preference when applicable
    final parsed = RocVoiceLanguage.fromCode(entry.isoCode);
    if (parsed != RocVoiceLanguage.auto) {
      ref.read(keyboardPreferencesProvider.notifier).setVoiceLanguage(parsed);
    }
  }

  Future<void> _openAllSpokenLanguagesPicker() async {
    final code = await RocLanguagePickerSheet.show(
      context,
      title: 'Spoken Language',
      selectedIsoCode: _spokenEntry.isoCode,
    );
    if (code != null && mounted) {
      await _selectSpokenLanguage(RocLanguageCatalog.byCode(code));
    }
  }

  Future<void> _selectTranslateTargetIso(String isoCode) async {
    await RocHaptics.tapLight();
    setState(() {
      _translateTargetIso = isoCode;
      if (isoCode == 'same') {
        _translatedText = '';
        _statusHint = null;
      }
    });

    if (isoCode != 'same') {
      final targetEntry = RocLanguageCatalog.byCode(isoCode);
      ref.read(keyboardPreferencesProvider.notifier).setCustomTranslateTarget(
            isoCode: targetEntry.isoCode,
            shortLabel: targetEntry.shortLabel,
          );
    }

    final base = _polishedText.isNotEmpty ? _polishedText : _rawSpokenText;
    if (isoCode != 'same' && base.trim().isNotEmpty) {
      await _applyTranslationTo(base.trim());
    }
  }

  Future<void> _openAllTranslateTargetsPicker() async {
    final code = await RocLanguagePickerSheet.show(
      context,
      title: 'Translate Output',
      selectedIsoCode: _translateTargetIso,
      includeSameLanguageOption: true,
    );
    if (code != null && mounted) {
      await _selectTranslateTargetIso(code);
    }
  }

  Future<void> _toggleRecording() async {
    final voice = ref.read(rocVoiceCaptureEngineProvider);
    final privacy = ref.read(activePrivacyDecisionProvider);

    if (_isRecording) {
      setState(() {
        _isProcessingFinal = true;
        _statusHint = _spokenEntry.isoCode == 'ml'
            ? 'Finishing Malayalam transcription…'
            : 'Polishing…';
      });
      await RocHaptics.polishCompleted();
      final finalRaw = await voice.stopAndRelease();
      if (!mounted) return;
      setState(() {
        _isRecording = false;
        _isProcessingFinal = false;
        if (finalRaw.isNotEmpty) {
          _rawSpokenText = finalRaw;
        }
      });

      if (_rawSpokenText.trim().isNotEmpty) {
        await _runLivePolish(persistFinal: true);
        final outputForKb = _translatedText.trim().isNotEmpty
            ? _translatedText.trim()
            : _polishedText.trim();
        if (widget.fromKeyboardHandoff && outputForKb.isNotEmpty) {
          try {
            await _imeChannel.invokeMethod<void>(
              'enqueuePolishedForIosKeyboard',
              outputForKb,
            );
          } catch (_) {}
        }
      } else {
        setState(() {
          _statusHint = _spokenEntry.isoCode == 'ml'
              ? 'വ്യക്തമായ ശബ്ദം ലഭിച്ചില്ല. Speak അമർത്തി സ്വാഭാവികമായി സംസാരിക്കുക.'
              : 'No clear speech detected. Tap Speak and talk naturally.';
        });
      }
      return;
    }

    setState(() {
      _isEditingInline = false;
      _permissionActionNeeded = false;
      _universalDownloadNeeded = false;
      _pendingMemorySuggestion = null;
      _rawSpokenText = '';
      _polishedText = '';
      _translatedText = '';
      _statusHint =
          'Listening (${_spokenEntry.nativeName})… Speak now, then tap Finish.';
    });

    await RocHaptics.dictationStarted();
    final dictTerms = await ref
        .read(rocMemoryRetrieverProvider)
        .topContextualStrings(limit: 90);
    final started = await voice.startCaptureForLanguageEntry(
      _spokenEntry,
      privacy: privacy,
      sessionOwner: _sessionOwner,
      contextualVocabulary: dictTerms,
    );

    if (!mounted) return;
    if (!started) {
      final err = voice.lastError ??
          'Please allow Microphone and Speech Recognition permissions in Settings.';
      setState(() {
        _isRecording = false;
        _statusHint = err;
        _universalDownloadNeeded = voice.needsUniversalPackDownload;
        _permissionActionNeeded = !voice.needsUniversalPackDownload &&
            (err.toLowerCase().contains('permission') ||
                err.toLowerCase().contains('settings') ||
                err.toLowerCase().contains('turned off'));
      });
      return;
    }

    setState(() => _isRecording = true);
  }

  Future<void> _downloadUniversalVoicePackAndStart() async {
    if (_isDownloadingUniversalPack) return;
    final voice = ref.read(rocVoiceCaptureEngineProvider);
    setState(() {
      _isDownloadingUniversalPack = true;
      _universalDownloadProgress = 0.02;
      _statusHint = 'Downloading Offline 200+ Language Voice Engine…';
    });

    final ok = await voice.downloadUniversalVoicePack(
      onProgress: (progress, label) {
        if (!mounted) return;
        setState(() {
          _universalDownloadProgress = progress;
          _statusHint = label;
        });
      },
    );

    if (!mounted) return;
    setState(() {
      _isDownloadingUniversalPack = false;
      if (ok) {
        _universalDownloadNeeded = false;
        _statusHint = 'Offline 200+ Language Voice Engine ready!';
      }
    });

    if (ok) {
      await _toggleRecording();
    }
  }

  Future<void> _runLivePolish({required bool persistFinal}) async {
    final raw = _rawSpokenText.trim();
    if (raw.isEmpty) return;

    final requestSeq = ++_polishGenerationSeq;
    final prefs = ref.read(keyboardPreferencesProvider);
    final pipeline = ref.read(rocPolishPipelineProvider);
    final privacy = ref.read(activePrivacyDecisionProvider);
    final entitlement = ref.read(rocEntitlementProvider);

    final quotaExhaustedForStyledAi =
        !entitlement.canPolishNow && _enhanceStyle != RocEnhanceStyle.cleanOnly;
    final effectiveStyle =
        quotaExhaustedForStyledAi ? RocEnhanceStyle.cleanOnly : _enhanceStyle;

    if (mounted) {
      setState(() {
        _quotaUpgradeNeeded = quotaExhaustedForStyledAi;
        if (effectiveStyle != RocEnhanceStyle.cleanOnly) {
          _isAiAnalyzingLive = true;
        }
      });
    }

    String outputText;

    if (!prefs.polishEnglishGrammar) {
      outputText = raw;
    } else {
      final isNonLatin = RegExp(
        r'[\u0900-\u0D7F\u0600-\u06FF\u3040-\u9FFF\uAC00-\uD7AF\u0400-\u04FF\u0E00-\u0E7F]',
      ).hasMatch(raw);

      // 1. Multilingual AI Analyze & Rewrite (Malayalam, Hindi, Arabic, Tamil, 209+ languages!):
      //    First apply instant native syntactic register transform, then pivot through
      //    full Neural FoundationModels + Deep Syntactic Rewriter so the sentence ITSELF
      //    is restructured into proper Professional / Smart AI / Friendly / Concise / Expand prose!
      if (isNonLatin &&
          (effectiveStyle == RocEnhanceStyle.professional ||
              effectiveStyle == RocEnhanceStyle.friendly ||
              effectiveStyle == RocEnhanceStyle.concise ||
              effectiveStyle == RocEnhanceStyle.expand ||
              (effectiveStyle == RocEnhanceStyle.smartAi &&
                  _translateTargetIso != 'same'))) {
        final dictTerms = await ref
            .read(rocMemoryRetrieverProvider)
            .topContextualStrings(limit: 90);
        final translator = ref.read(rocTranslationServiceProvider);

        // Start with instant native register upgrade in case device is offline
        final nativeFallback = RocDeepSyntacticRewriter.rewrite(
          rawText: raw,
          style: effectiveStyle,
        );

        final toEn = await translator.translateToIsoCode(
          text: raw,
          targetIsoCode: 'en',
          sourceIsoCode: _spokenEntry.isoCode,
          protectedEntities: dictTerms,
        );
        if (!mounted || requestSeq != _polishGenerationSeq) return;

        if (toEn.didTranslate && toEn.translatedText.isNotEmpty) {
          final neuralEn = await pipeline.polishWithEnhanceStyle(
            rawSpokenText: toEn.translatedText,
            style: effectiveStyle,
            privacy: privacy,
            allowSlm: true,
            persistToHistory: false,
          );
          if (!mounted || requestSeq != _polishGenerationSeq) return;

          final elevatedEn = neuralEn.polishedText;
          final targetIso = _translateTargetIso == 'same'
              ? _spokenEntry.isoCode
              : _translateTargetIso;
          if (targetIso == 'en') {
            outputText = elevatedEn;
          } else {
            final back = await translator.translateToIsoCode(
              text: elevatedEn,
              targetIsoCode: targetIso,
              sourceIsoCode: 'en',
              protectedEntities: dictTerms,
            );
            if (!mounted || requestSeq != _polishGenerationSeq) return;
            outputText = back.didTranslate ? back.translatedText : nativeFallback;
          }
          setState(() {
            _isAiAnalyzingLive = false;
            _polishedText =
                _translateTargetIso == 'same' ? outputText : nativeFallback;
            _translatedText =
                _translateTargetIso == 'same' ? '' : outputText;
            if (!_isEditingInline) {
              _inlineEditController.text = outputText;
            }
            _statusHint = quotaExhaustedForStyledAi
                ? 'Free daily AI style quota used (${RocConstants.freeDailyPolishesLimit}/day). Kept faithful Natural dictation.'
                : null;
          });
          if (persistFinal) {
            await ref.read(rocEntitlementProvider.notifier).refreshDailyQuota();
          }
          return;
        }
        outputText = nativeFallback;
      } else {
        // 2. Full Neural AI SLM (iOS FoundationModels 3B / Android LiteRT-LM) +
        //    Deep Syntactic Speech-Act Clause Rewriter for ALL 6 styles!
        final result = await pipeline.polishWithEnhanceStyle(
          rawSpokenText: raw,
          style: effectiveStyle,
          privacy: privacy,
          allowSlm: effectiveStyle != RocEnhanceStyle.cleanOnly,
          persistToHistory: persistFinal,
        );
        if (!mounted || requestSeq != _polishGenerationSeq) return;
        outputText = result.polishedText;
        if (result.historyRecordId != null) {
          _lastHistoryRecordId = result.historyRecordId;
        }
      }
    }

    if (!mounted || requestSeq != _polishGenerationSeq) return;
    setState(() {
      _isAiAnalyzingLive = false;
      _polishedText = outputText;
      if (_translateTargetIso == 'same') {
        _translatedText = '';
      }
      if (!_isEditingInline) {
        _inlineEditController.text = outputText;
      }
      _statusHint = quotaExhaustedForStyledAi
          ? 'Free daily AI style quota used (${RocConstants.freeDailyPolishesLimit}/day). Kept faithful Natural dictation.'
          : null;
    });

    if (_translateTargetIso != 'same' && outputText.isNotEmpty) {
      await _applyTranslationTo(outputText, generationSeq: requestSeq);
    }

    if (persistFinal) {
      await ref.read(rocEntitlementProvider.notifier).refreshDailyQuota();
    }
  }

  Future<void> _applyTranslationTo(
    String sourceText, {
    int? generationSeq,
  }) async {
    if (_translateTargetIso == 'same') return;
    final targetEntry = RocLanguageCatalog.byCode(_translateTargetIso);
    setState(() {
      _isTranslating = true;
      if (!_isRecording) {
        _statusHint = 'Translating to ${targetEntry.nativeName}…';
      }
    });

    final dictTerms = await ref
        .read(rocMemoryRetrieverProvider)
        .topContextualStrings(limit: 90);
    final res = await ref.read(rocTranslationServiceProvider).translateToIsoCode(
          text: sourceText,
          targetIsoCode: targetEntry.isoCode,
          sourceIsoCode: _spokenEntry.isoCode,
          protectedEntities: dictTerms,
        );

    if (!mounted ||
        (generationSeq != null && generationSeq != _polishGenerationSeq)) {
      return;
    }
    setState(() {
      _isTranslating = false;
      if (res.didTranslate) {
        _translatedText = res.translatedText;
        if (!_isEditingInline) {
          _inlineEditController.text = res.translatedText;
        }
        _statusHint = null;
      } else {
        _translatedText = '';
        if (!_isRecording) {
          _statusHint = res.errorMessage;
        }
      }
    });
  }

  void _onInlineTextChangedLive(String typed) {
    final clean = typed.trim();
    if (clean.isEmpty) {
      setState(() => _liveInlinePreview = '');
      return;
    }
    setState(() {
      _liveInlinePreview = RocDeepSyntacticRewriter.rewrite(
        rawText: clean,
        style: _enhanceStyle,
      );
    });
    _inlineTypingPolishDebounce?.cancel();
    _inlineTypingPolishDebounce = Timer(const Duration(milliseconds: 280), () async {
      if (!mounted || !_isEditingInline) return;
      final latest = _inlineEditController.text.trim();
      if (latest.isEmpty) return;
      final res = await ref.read(rocPolishPipelineProvider).polishWithEnhanceStyle(
            rawSpokenText: latest,
            style: _enhanceStyle,
            privacy: ref.read(activePrivacyDecisionProvider),
            allowSlm: _enhanceStyle != RocEnhanceStyle.cleanOnly,
            persistToHistory: false,
          );
      if (!mounted || !_isEditingInline) return;
      setState(() => _liveInlinePreview = res.polishedText);
    });
  }

  Future<void> _selectEnhanceStyle(RocEnhanceStyle style) async {
    await RocHaptics.tapLight();
    setState(() => _enhanceStyle = style);
    if (_isEditingInline && _inlineEditController.text.trim().isNotEmpty) {
      _onInlineTextChangedLive(_inlineEditController.text);
      return;
    }
    final sourceToPolish = _rawSpokenText.trim().isNotEmpty
        ? _rawSpokenText.trim()
        : _polishedText.trim();
    if (sourceToPolish.isNotEmpty) {
      if (_rawSpokenText.trim().isEmpty) {
        _rawSpokenText = sourceToPolish;
      }
      await _runLivePolish(persistFinal: false);
    }
  }

  Future<void> _swapSpokenAndTranslateLanguages() async {
    if (_translateTargetIso == 'same') {
      await _openAllTranslateTargetsPicker();
      return;
    }
    await RocHaptics.tapLight();
    final prevSpoken = _spokenEntry;
    final nextSpoken = RocLanguageCatalog.byCode(_translateTargetIso);
    await _selectSpokenLanguage(nextSpoken);
    await _selectTranslateTargetIso(prevSpoken.isoCode);
  }

  void _showWritingAnalysisSheet(String currentText) {
    final palette = RocEditorialPalette.of(context);
    final report = RocWritingAnalyzer.analyze(
      displayText: currentText,
      rawOriginal: _rawSpokenText,
    );

    showModalBottomSheet<void>(
      context: context,
      backgroundColor: Colors.transparent,
      builder: (ctx) => Container(
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
        ),
        padding: const EdgeInsets.fromLTRB(22, 16, 22, 26),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: <Widget>[
                Row(
                  children: <Widget>[
                    RocCustomVectorIcon(
                      kind: RocVectorIconKind.actionAnalyze,
                      size: 20,
                      color: palette.inkPrimary,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'AI Text Analysis',
                        style: RocTypeTypography.editorialSheetTitle(
                          color: palette.inkPrimary,
                        ).copyWith(fontSize: 20),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: RocTypeColors.statusSageSurface,
                        borderRadius: BorderRadius.circular(999),
                      ),
                      child: Text(
                        '${report.clarityScore}/100 Clarity',
                        style: RocTypeTypography.uiFooterCaption(
                          color: RocTypeColors.statusSageGreen,
                        ).copyWith(fontWeight: FontWeight.w700),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: <Widget>[
                    _StatPill(palette: palette, label: report.detectedScriptLanguage),
                    _StatPill(palette: palette, label: report.toneLabel),
                    _StatPill(palette: palette, label: '${report.wordCount} words'),
                    _StatPill(palette: palette, label: '${report.characterCount} chars'),
                    _StatPill(
                      palette: palette,
                      label: '~${report.estimatedReadSeconds}s read',
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                Text(
                  'Improvements Applied',
                  style: RocTypeTypography.uiCardTitle(color: palette.inkPrimary)
                      .copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 4),
                for (final imp in report.improvementsApplied)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      '• $imp',
                      style: RocTypeTypography.uiBodyMuted(
                        color: palette.inkSecondary,
                      ),
                    ),
                  ),
                const SizedBox(height: 10),
                Text(
                  'Smart Suggestions',
                  style: RocTypeTypography.uiCardTitle(color: palette.inkPrimary)
                      .copyWith(fontSize: 13.5),
                ),
                const SizedBox(height: 4),
                for (final sug in report.suggestions)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 3),
                    child: Text(
                      '• $sug',
                      style: RocTypeTypography.uiBodyMuted(
                        color: palette.inkSecondary,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  /// Commits the user's exact manual tactile edit WITHOUT running an aggressive
  /// GEC overwrite (avoiding the HITL Double-Correction Penalty!), updates the
  /// encrypted history record, and runs `PassiveMemoryLearner` to learn any
  /// corrected proper noun (`"Era"` -> `"Kozhikode"`, `"ERA"` -> `"ERE"`).
  Future<void> _saveExactUserInlineEdit() async {
    final edited = _inlineEditController.text.trim();
    if (edited.isEmpty) {
      setState(() {
        _isEditingInline = false;
        _editingExistingTranscript = false;
      });
      return;
    }

    final baselineBeforeEdit = _translatedText.trim().isNotEmpty
        ? _translatedText.trim()
        : (_polishedText.trim().isNotEmpty
            ? _polishedText.trim()
            : _rawSpokenText.trim());
    final privacy = ref.read(activePrivacyDecisionProvider);

    VocabularyLearningSuggestion? learnedSuggestion;
    if (baselineBeforeEdit.isNotEmpty && baselineBeforeEdit != edited) {
      final suggestions = await ref
          .read(passiveMemoryLearnerProvider)
          .observeUserEdit(
            originalPolishedText: baselineBeforeEdit,
            userEditedText: edited,
            privacy: privacy,
          );
      if (suggestions.isNotEmpty && !suggestions.first.autoSavedToDatabase) {
        learnedSuggestion = suggestions.first;
      }
    }

    if (_lastHistoryRecordId != null) {
      await ref.read(rocDatabaseProvider).saveUserEditedDictation(
            historyId: _lastHistoryRecordId!,
            userEditedFinal: edited,
            privacy: privacy,
          );
    }

    if (!mounted) return;
    setState(() {
      if (_translatedText.trim().isNotEmpty && _translateTargetIso != 'same') {
        _translatedText = edited;
      } else {
        _polishedText = edited;
        if (_rawSpokenText.trim().isEmpty) {
          _rawSpokenText = edited;
        }
      }
      _pendingMemorySuggestion = learnedSuggestion ?? _pendingMemorySuggestion;
      _liveInlinePreview = '';
      _isEditingInline = false;
      _editingExistingTranscript = false;
    });
  }

  Future<void> _commitInlineUserEdit() async {
    final edited = _inlineEditController.text.trim();
    if (edited.isEmpty) {
      setState(() {
        _isEditingInline = false;
        _editingExistingTranscript = false;
      });
      return;
    }

    final baselineBeforeEdit = _polishedText.trim().isNotEmpty
        ? _polishedText.trim()
        : _rawSpokenText.trim();
    final privacy = ref.read(activePrivacyDecisionProvider);
    if (baselineBeforeEdit.isNotEmpty && baselineBeforeEdit != edited) {
      final suggestions = await ref
          .read(passiveMemoryLearnerProvider)
          .observeUserEdit(
            originalPolishedText: baselineBeforeEdit,
            userEditedText: edited,
            privacy: privacy,
          );
      if (suggestions.isNotEmpty &&
          !suggestions.first.autoSavedToDatabase &&
          mounted) {
        _pendingMemorySuggestion = suggestions.first;
      }
    }

    // Treat typed/pasted text as the input to polish & translate into the active style!
    setState(() {
      _rawSpokenText = edited;
      _liveInlinePreview = '';
      _isEditingInline = false;
      _editingExistingTranscript = false;
    });
    await _runLivePolish(persistFinal: true);
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final shareService = ref.watch(rocShareAndKeyboardServiceProvider);

    final hasText = _translatedText.trim().isNotEmpty ||
        _polishedText.trim().isNotEmpty ||
        _rawSpokenText.trim().isNotEmpty;
    final displayText = _showRawSpoken
        ? _rawSpokenText
        : (_translatedText.isNotEmpty
            ? _translatedText
            : (_polishedText.isNotEmpty ? _polishedText : _rawSpokenText));

    final targetEntry = _translateTargetIso == 'same'
        ? null
        : RocLanguageCatalog.byCode(_translateTargetIso);
    final targetLabel = targetEntry?.nativeName;

    return Scaffold(
      backgroundColor: palette.canvas,
      body: RocAmbientCloudBackdrop(
        child: SafeArea(
          bottom: !widget.embeddedInTab,
          child: Stack(
            children: <Widget>[
              Positioned(
                left: 0,
                right: 0,
                bottom: 0,
                child: TerracottaBreathingAura(
                  normalizedLevel: _amplitudeFrame.normalizedLevel,
                  isActive: _isRecording,
                ),
              ),
            Column(
              children: <Widget>[
                // Top Brand Header
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 8, 14, 4),
                  child: ConstrainedBox(
                    constraints: const BoxConstraints(minHeight: 42),
                    child: Row(
                      children: <Widget>[
                        if (widget.embeddedInTab) ...<Widget>[
                          const RocTypeMark(size: 26),
                          const SizedBox(width: 9),
                          Expanded(
                            child: Text(
                              'RocType',
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RocTypeTypography.editorialSheetTitle(
                                color: palette.inkPrimary,
                              ).copyWith(fontSize: 21),
                            ),
                          ),
                        ] else ...<Widget>[
                          IconButton(
                            onPressed: () async {
                              await ref
                                  .read(rocVoiceCaptureEngineProvider)
                                  .stopAndRelease();
                              if (context.mounted) {
                                if (context.canPop()) {
                                  context.pop();
                                } else {
                                  context.go('/');
                                }
                              }
                            },
                            icon: Icon(
                              Icons.close_rounded,
                              size: 21,
                              color: palette.inkPrimary,
                            ),
                            tooltip: 'Close',
                          ),
                          Expanded(
                            child: Text(
                              widget.fromKeyboardHandoff
                                  ? 'Keyboard Voice'
                                  : 'Voice Dictation',
                              textAlign: TextAlign.center,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: RocTypeTypography.uiCardTitle(
                                color: palette.inkPrimary,
                              ),
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),

                // 1. Sleek Frosted-Glass Symmetrical Dual-Language Card: [ Speak ▾ ] ⇄ [ Output ▾ ]
                Padding(
                  padding: const EdgeInsets.fromLTRB(16, 4, 16, 8),
                  child: RocGlassContainer(
                    padding: const EdgeInsets.all(6),
                    borderRadius: 20,
                    highlighted: targetEntry != null,
                    child: Row(
                      children: <Widget>[
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: _openAllSpokenLanguagesPicker,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                gradient: LinearGradient(
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                  colors: <Color>[
                                    palette.subtle.withValues(alpha: 0.92),
                                    palette.card.withValues(alpha: 0.76),
                                  ],
                                ),
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: palette.border.withValues(alpha: 0.55),
                                  width: 0.7,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Row(
                                    children: <Widget>[
                                      const RocCustomVectorIcon(
                                        kind: RocVectorIconKind.dialectGlobe,
                                        size: 11,
                                        color: RocTypeColors.accentTerracotta,
                                      ),
                                      const SizedBox(width: 4),
                                      Expanded(
                                        child: Text(
                                          'SPEAK IN',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: RocTypeTypography.uiFooterCaption(
                                            color: palette.inkMuted,
                                          ).copyWith(
                                            fontSize: 9.5,
                                            fontWeight: FontWeight.w700,
                                            letterSpacing: 0.5,
                                          ),
                                        ),
                                      ),
                                    ],
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          _spokenEntry.nativeName,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: RocTypeTypography.uiCardTitle(
                                            color: palette.inkPrimary,
                                          ).copyWith(fontSize: 14),
                                        ),
                                      ),
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 16,
                                        color: palette.inkSecondary,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                        Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 6),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(999),
                            onTap: _swapSpokenAndTranslateLanguages,
                            child: Container(
                              width: 36,
                              height: 36,
                              decoration: BoxDecoration(
                                color: targetEntry != null
                                    ? palette.ctaFill
                                    : palette.subtle,
                                shape: BoxShape.circle,
                              ),
                              child: Center(
                                child: RocCustomVectorIcon(
                                  kind: RocVectorIconKind.translateBridge,
                                  size: 15,
                                  color: targetEntry != null
                                      ? palette.ctaText
                                      : palette.inkPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                        Expanded(
                          child: InkWell(
                            borderRadius: BorderRadius.circular(14),
                            onTap: _openAllTranslateTargetsPicker,
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 8,
                              ),
                              decoration: BoxDecoration(
                                color: palette.subtle,
                                borderRadius: BorderRadius.circular(14),
                                border: Border.all(
                                  color: targetEntry != null
                                      ? palette.inkPrimary.withValues(alpha: 0.28)
                                      : palette.border.withValues(alpha: 0.55),
                                  width: targetEntry != null ? 1.0 : 0.7,
                                ),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: <Widget>[
                                  Text(
                                    'TRANSLATE TO',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: RocTypeTypography.uiFooterCaption(
                                      color: palette.inkMuted,
                                    ).copyWith(
                                      fontSize: 9.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                  const SizedBox(height: 2),
                                  Row(
                                    children: <Widget>[
                                      Expanded(
                                        child: Text(
                                          targetLabel ?? 'Same Language',
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: RocTypeTypography.uiCardTitle(
                                            color: palette.inkPrimary,
                                          ).copyWith(fontSize: 14),
                                        ),
                                      ),
                                      Icon(
                                        Icons.keyboard_arrow_down_rounded,
                                        size: 16,
                                        color: palette.inkSecondary,
                                      ),
                                    ],
                                  ),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                // 2. Frosted-Glass & Custom-Vector-Icon AI Rewrite Style Bar
                SingleChildScrollView(
                  scrollDirection: Axis.horizontal,
                  padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 2),
                  child: Row(
                    children: <Widget>[
                      for (final style in RocEnhanceStyle.values)
                        Padding(
                          padding: const EdgeInsets.only(right: 7),
                          child: RocStyleGlassChip(
                            label: style.label,
                            iconKind: rocIconForEnhanceLabel(style.label),
                            selected: _enhanceStyle == style,
                            onTap: () => _selectEnhanceStyle(style),
                          ),
                        ),
                    ],
                  ),
                ),

                Padding(
                  padding: const EdgeInsets.only(top: 4, bottom: 2),
                  child: Text(
                    _isTranslating
                        ? 'Translating live to ${targetLabel ?? ''}…'
                        : (_isAiAnalyzingLive
                            ? '✦ Live AI Rewriting (${_enhanceStyle.label})…'
                            : '${_spokenEntry.nativeName} • ${_enhanceStyle == RocEnhanceStyle.cleanOnly ? _spokenEntry.voiceCapabilityBadge : 'Live AI ${_enhanceStyle.label}'}'),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: RocTypeTypography.uiFooterCaption(
                      color: _isAiAnalyzingLive
                          ? RocTypeColors.accentTerracotta
                          : palette.inkMuted,
                    ).copyWith(fontSize: 11),
                  ),
                ),

                // Main Transcript Canvas
                Expanded(
                  child: Padding(
                    padding: const EdgeInsets.fromLTRB(22, 10, 22, 8),
                    child: _isEditingInline
                        ? Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: <Widget>[
                              Expanded(
                                child: TextField(
                                  controller: _inlineEditController,
                                  maxLines: null,
                                  autofocus: true,
                                  onChanged: _onInlineTextChangedLive,
                                  style: RocTypeTypography.editorialTranscript(
                                    color: palette.inkPrimary,
                                  ),
                                  decoration: const InputDecoration(
                                    hintText:
                                        'Type or paste text — Live AI rewrites as you type…',
                                    border: InputBorder.none,
                                  ),
                                ),
                              ),
                              if (_liveInlinePreview.trim().isNotEmpty &&
                                  _liveInlinePreview.trim() !=
                                      _inlineEditController.text.trim()) ...<Widget>[
                                RocGlassContainer(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 12,
                                    vertical: 10,
                                  ),
                                  borderRadius: 14,
                                  highlighted: true,
                                  child: Column(
                                    crossAxisAlignment: CrossAxisAlignment.start,
                                    children: <Widget>[
                                      Text(
                                        '✦ LIVE AI ${_enhanceStyle.label.toUpperCase()} PREVIEW',
                                        style: RocTypeTypography.uiFooterCaption(
                                          color: RocTypeColors.accentTerracotta,
                                        ).copyWith(
                                          fontSize: 9.5,
                                          fontWeight: FontWeight.w700,
                                          letterSpacing: 0.5,
                                        ),
                                      ),
                                      const SizedBox(height: 3),
                                      Text(
                                        _liveInlinePreview,
                                        maxLines: 3,
                                        overflow: TextOverflow.ellipsis,
                                        style: RocTypeTypography.uiBodyMuted(
                                          color: palette.inkPrimary,
                                        ).copyWith(fontSize: 13.5),
                                      ),
                                    ],
                                  ),
                                ),
                                const SizedBox(height: 8),
                              ],
                              Wrap(
                                alignment: WrapAlignment.end,
                                spacing: 8,
                                runSpacing: 6,
                                children: <Widget>[
                                  TextButton(
                                    onPressed: () {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      setState(() {
                                        _liveInlinePreview = '';
                                        _isEditingInline = false;
                                        _editingExistingTranscript = false;
                                      });
                                    },
                                    child: const Text('Hide Keyboard'),
                                  ),
                                  if (_editingExistingTranscript)
                                    OutlinedButton(
                                      onPressed: () {
                                        FocusManager.instance.primaryFocus
                                            ?.unfocus();
                                        _saveExactUserInlineEdit();
                                      },
                                      style: OutlinedButton.styleFrom(
                                        foregroundColor: palette.inkPrimary,
                                        side: BorderSide(color: palette.border),
                                        shape: const StadiumBorder(),
                                      ),
                                      child: const Text('Save Edit'),
                                    ),
                                  FilledButton(
                                    onPressed: () {
                                      FocusManager.instance.primaryFocus
                                          ?.unfocus();
                                      _commitInlineUserEdit();
                                    },
                                    style: FilledButton.styleFrom(
                                      backgroundColor: palette.ctaFill,
                                      foregroundColor: palette.ctaText,
                                    ),
                                    child: const Text('Apply AI Polish'),
                                  ),
                                ],
                              ),
                            ],
                          )
                        : SingleChildScrollView(
                            controller: _scrollController,
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.stretch,
                              children: <Widget>[
                                if (displayText.isEmpty) ...<Widget>[
                                  const SizedBox(height: 28),
                                  Text(
                                    _spokenEntry.isoCode == 'ml'
                                        ? 'Speak അമർത്തി മലയാളത്തിൽ സംസാരിക്കുക.\n200+ ഭാഷകളിലേക്ക് ട്രാൻസ്ലേറ്റ് ചെയ്യാനും പോളിഷ് ചെയ്യാനും സാധിക്കും.'
                                        : 'Tap Speak in ${_spokenEntry.englishName} or paste text.\nFaithful speech-to-text, polish, or instant translation.',
                                    style: RocTypeTypography.editorialTranscript(
                                      color: palette.inkMuted,
                                    ).copyWith(fontSize: 20),
                                  ),
                                  const SizedBox(height: 16),
                                  Align(
                                    alignment: Alignment.centerLeft,
                                    child: OutlinedButton.icon(
                                      onPressed: () {
                                        _inlineEditController.clear();
                                        setState(() {
                                          _editingExistingTranscript = false;
                                          _isEditingInline = true;
                                        });
                                      },
                                      style: OutlinedButton.styleFrom(
                                        shape: const StadiumBorder(),
                                        side: BorderSide(color: palette.border),
                                      ),
                                      icon: RocCustomVectorIcon(
                                        kind: RocVectorIconKind.actionEdit,
                                        size: 16,
                                        color: palette.inkPrimary,
                                      ),
                                      label: const Text(
                                        'Type or Paste Text to Polish / Translate',
                                      ),
                                    ),
                                  ),
                                ] else ...<Widget>[
                                  if (!_showRawSpoken &&
                                      _rawSpokenText.trim().isNotEmpty &&
                                      displayText.trim() !=
                                          _rawSpokenText.trim() &&
                                      (_translateTargetIso != 'same' ||
                                          _enhanceStyle !=
                                              RocEnhanceStyle.cleanOnly)) ...<Widget>[
                                    Container(
                                      margin: const EdgeInsets.only(bottom: 12),
                                      padding: const EdgeInsets.symmetric(
                                        horizontal: 12,
                                        vertical: 9,
                                      ),
                                      decoration: BoxDecoration(
                                        color: palette.subtle,
                                        borderRadius: BorderRadius.circular(14),
                                        border: Border.all(
                                          color: palette.border,
                                          width: 0.7,
                                        ),
                                      ),
                                      child: Column(
                                        crossAxisAlignment:
                                            CrossAxisAlignment.start,
                                        children: <Widget>[
                                          Text(
                                            'HEARD • ${_spokenEntry.nativeName.toUpperCase()}',
                                            style:
                                                RocTypeTypography.uiFooterCaption(
                                              color: palette.inkMuted,
                                            ).copyWith(
                                              fontSize: 9.5,
                                              fontWeight: FontWeight.w700,
                                              letterSpacing: 0.5,
                                            ),
                                          ),
                                          const SizedBox(height: 3),
                                          SelectableText(
                                            _rawSpokenText.trim(),
                                            style: RocTypeTypography.uiBodyMuted(
                                              color: palette.inkSecondary,
                                            ).copyWith(fontSize: 14),
                                          ),
                                        ],
                                      ),
                                    ),
                                  ],
                                  SelectableText(
                                    displayText,
                                    style: _isRecording && _polishedText.isEmpty
                                        ? RocTypeTypography
                                            .editorialStreamingInterim(
                                            color: palette.inkPrimary,
                                          )
                                        : RocTypeTypography.editorialTranscript(
                                            color: palette.inkPrimary,
                                          ),
                                  ),
                                ],
                                if (_statusHint != null) ...<Widget>[
                                  const SizedBox(height: 14),
                                  Container(
                                    padding: const EdgeInsets.all(14),
                                    decoration: BoxDecoration(
                                      color: palette.card,
                                      borderRadius: BorderRadius.circular(16),
                                      border: Border.all(
                                        color: _permissionActionNeeded ||
                                                _universalDownloadNeeded
                                            ? RocTypeColors.accentTerracotta
                                            : palette.border,
                                      ),
                                    ),
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      children: <Widget>[
                                        Text(
                                          _statusHint!,
                                          style: RocTypeTypography.uiBodyMuted(
                                            color: _permissionActionNeeded
                                                ? RocTypeColors.accentTerracotta
                                                : palette.inkSecondary,
                                          ),
                                        ),
                                        if (_isDownloadingUniversalPack) ...<Widget>[
                                          const SizedBox(height: 10),
                                          ClipRRect(
                                            borderRadius:
                                                BorderRadius.circular(999),
                                            child: LinearProgressIndicator(
                                              value: _universalDownloadProgress,
                                              minHeight: 6,
                                              color:
                                                  RocTypeColors.accentTerracotta,
                                              backgroundColor: palette.subtle,
                                            ),
                                          ),
                                        ] else if (_universalDownloadNeeded) ...<Widget>[
                                          const SizedBox(height: 10),
                                          FilledButton.icon(
                                            onPressed:
                                                _downloadUniversalVoicePackAndStart,
                                            style: FilledButton.styleFrom(
                                              backgroundColor: palette.ctaFill,
                                              foregroundColor: palette.ctaText,
                                            ),
                                            icon: const Icon(
                                              Icons.download_rounded,
                                              size: 16,
                                            ),
                                            label: Text(
                                              'Download ${_spokenEntry.englishName} Voice Engine',
                                            ),
                                          ),
                                        ],
                                        if (_quotaUpgradeNeeded) ...<Widget>[
                                          const SizedBox(height: 8),
                                          FilledButton(
                                            onPressed: () =>
                                                context.push('/paywall'),
                                            style: FilledButton.styleFrom(
                                              backgroundColor: palette.ctaFill,
                                              foregroundColor: palette.ctaText,
                                            ),
                                            child: const Text(
                                              'Unlock Unlimited RocType Pro',
                                            ),
                                          ),
                                        ],
                                        if (_permissionActionNeeded) ...<Widget>[
                                          const SizedBox(height: 8),
                                          TextButton.icon(
                                            onPressed: () => shareService
                                                .openSystemKeyboardSetup(),
                                            icon: const Icon(
                                              Icons.settings_rounded,
                                              size: 16,
                                            ),
                                            label: const Text('Open Settings'),
                                          ),
                                        ],
                                      ],
                                    ),
                                  ),
                                ],
                                if (_pendingMemorySuggestion != null) ...<Widget>[
                                  const SizedBox(height: 12),
                                  Container(
                                    padding: const EdgeInsets.all(12),
                                    decoration: BoxDecoration(
                                      color: palette.card,
                                      borderRadius: BorderRadius.circular(14),
                                      border: Border.all(color: palette.border),
                                    ),
                                    child: Row(
                                      children: <Widget>[
                                        Expanded(
                                          child: Text(
                                            'Save "${_pendingMemorySuggestion!.canonicalTerm}" to Personal Dictionary?',
                                            style:
                                                RocTypeTypography.uiFooterCaption(
                                              color: palette.inkPrimary,
                                            ),
                                          ),
                                        ),
                                        TextButton(
                                          onPressed: () async {
                                            final s = _pendingMemorySuggestion!;
                                            await ref
                                                .read(rocDatabaseProvider)
                                                .upsertVocabularyTerm(
                                                  canonicalTerm: s.canonicalTerm,
                                                  category: VocabCategory.custom,
                                                  phoneticCues: <String>[
                                                    s.spokenMishearingCue,
                                                  ],
                                                  isPinned: true,
                                                );
                                            await ref
                                                .read(rocMemoryRetrieverProvider)
                                                .refreshIndex();
                                            if (mounted) {
                                              setState(() {
                                                _pendingMemorySuggestion = null;
                                              });
                                            }
                                          },
                                          child: const Text('Save'),
                                        ),
                                      ],
                                    ),
                                  ),
                                ],
                              ],
                            ),
                          ),
                  ),
                ),

                // Quick Copy / Share / Analyze / Edit / Raw / Clear Bar
                if (hasText && !_isRecording)
                  Padding(
                    padding: const EdgeInsets.fromLTRB(14, 0, 14, 10),
                    child: Wrap(
                      spacing: 7,
                      runSpacing: 6,
                      alignment: WrapAlignment.center,
                      children: <Widget>[
                        _MiniActionPill(
                          palette: palette,
                          iconKind: RocVectorIconKind.actionCopy,
                          label: 'Copy',
                          onTap: () async {
                            await shareService.copyPolishedText(displayText);
                            if (context.mounted) {
                              ScaffoldMessenger.of(context).showSnackBar(
                                const SnackBar(
                                  content: Text('Copied to clipboard'),
                                  duration: Duration(seconds: 1),
                                ),
                              );
                            }
                          },
                        ),
                        _MiniActionPill(
                          palette: palette,
                          iconKind: RocVectorIconKind.actionAnalyze,
                          label: 'Analyze',
                          onTap: () => _showWritingAnalysisSheet(displayText),
                        ),
                        _MiniActionPill(
                          palette: palette,
                          iconKind: RocVectorIconKind.actionShare,
                          label: 'Share',
                          onTap: () => shareService.shareAnywhere(displayText),
                        ),
                        _MiniActionPill(
                          palette: palette,
                          iconKind: RocVectorIconKind.actionEdit,
                          label: 'Edit',
                          onTap: () => setState(() {
                            _inlineEditController.text = displayText;
                            _editingExistingTranscript = true;
                            _isEditingInline = true;
                          }),
                        ),
                        if (_rawSpokenText.isNotEmpty &&
                            displayText != _rawSpokenText)
                          _MiniActionPill(
                            palette: palette,
                            iconKind: _showRawSpoken
                                ? RocVectorIconKind.smartSpark
                                : RocVectorIconKind.actionRawLines,
                            label: _showRawSpoken ? 'Polished' : 'Raw',
                            onTap: () => setState(
                              () => _showRawSpoken = !_showRawSpoken,
                            ),
                          ),
                        _MiniActionPill(
                          palette: palette,
                          iconKind: RocVectorIconKind.actionTrash,
                          label: 'Clear',
                          onTap: () => setState(() {
                            _rawSpokenText = '';
                            _polishedText = '';
                            _translatedText = '';
                            _statusHint = null;
                          }),
                        ),
                      ],
                    ),
                  ),

                // Floating Frosted-Glass Symmetric Waveform Dock + Speak / Finish Pill
                Padding(
                  padding: const EdgeInsets.fromLTRB(18, 0, 18, 12),
                  child: RocGlassContainer(
                    borderRadius: 28,
                    blurSigma: 16,
                    highlighted: _isRecording,
                    padding: const EdgeInsets.fromLTRB(16, 14, 16, 14),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: <Widget>[
                        SymmetricWaveformBarStrip(
                          bars: _amplitudeFrame.symmetricBars,
                        ),
                        const SizedBox(height: 12),
                        SizedBox(
                          height: 46,
                          child: ElevatedButton.icon(
                            onPressed:
                                _isProcessingFinal ? null : _toggleRecording,
                            style: ElevatedButton.styleFrom(
                              backgroundColor: palette.ctaFill,
                              foregroundColor: palette.ctaText,
                              elevation: 0,
                              padding:
                                  const EdgeInsets.symmetric(horizontal: 28),
                              shape: const StadiumBorder(),
                            ),
                            icon: _isProcessingFinal
                                ? SizedBox(
                                    width: 16,
                                    height: 16,
                                    child: CircularProgressIndicator(
                                      strokeWidth: 2,
                                      color: palette.ctaText,
                                    ),
                                  )
                                : (_isRecording
                                    ? const Icon(
                                        Icons.stop_circle_outlined,
                                        size: 19,
                                        color: RocTypeColors.accentTerracotta,
                                      )
                                    : RocCustomVectorIcon(
                                        kind: RocVectorIconKind.tabVoiceMic,
                                        size: 17,
                                        color: palette.ctaText,
                                      )),
                            label: Text(
                              _isProcessingFinal
                                  ? 'Processing…'
                                  : (_isRecording ? 'Finish' : 'Speak'),
                              style: RocTypeTypography.uiPillCta(
                                color: palette.ctaText,
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ],
        ),
        ),
      ),
    );
  }
}

class _StatPill extends StatelessWidget {
  const _StatPill({required this.palette, required this.label});

  final RocEditorialPalette palette;
  final String label;

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: palette.subtle,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        label,
        style: RocTypeTypography.uiFooterCaption(color: palette.inkPrimary)
            .copyWith(fontWeight: FontWeight.w600),
      ),
    );
  }
}

class _MiniActionPill extends StatelessWidget {
  const _MiniActionPill({
    required this.palette,
    required this.iconKind,
    required this.label,
    required this.onTap,
  });

  final RocEditorialPalette palette;
  final RocVectorIconKind iconKind;
  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: palette.border, width: 0.85),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            RocCustomVectorIcon(
              kind: iconKind,
              size: 14,
              color: palette.inkPrimary,
            ),
            const SizedBox(width: 5.5),
            Text(
              label,
              style: RocTypeTypography.uiFooterCaption(
                color: palette.inkPrimary,
              ).copyWith(fontWeight: FontWeight.w600),
            ),
          ],
        ),
      ),
    );
  }
}
