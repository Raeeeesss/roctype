import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/constants/roc_language_catalog.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/account/roc_account_service.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';
import 'package:roc_type/features/settings/keyboard_preferences.dart';
import 'package:roc_type/features/studio/widgets/roc_editorial_widgets.dart';
import 'package:roc_type/features/templates/roc_template_generator.dart';
import 'package:roc_type/features/templates/roc_writing_analyzer.dart';
import 'package:roc_type/features/translation/roc_translation_service.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';
import 'package:url_launcher/url_launcher.dart';

/// Dedicated **AI Email & Message Templates Studio** (`Templates` Tab) for **RocType**.
/// Speak or type a 1-line idea in ANY language -> live instant preview + full
/// 209+ language generation, Clarity Analysis, Copy, Open in Mail, or Share in 1 tap!
class AiTemplatesScreen extends ConsumerStatefulWidget {
  const AiTemplatesScreen({
    super.key,
    this.embeddedInTab = false,
  });

  final bool embeddedInTab;

  /// Builds an RFC-6068 compliant `mailto:` URI using `%20` percent-encoding
  /// (never `+`, which Apple Mail and Gmail on iOS display as literal `+` signs!).
  static Uri buildRfc6068MailtoUri({
    String? subject,
    required String body,
  }) {
    final segments = <String>[
      if (subject != null && subject.trim().isNotEmpty)
        'subject=${Uri.encodeComponent(subject.trim())}',
      'body=${Uri.encodeComponent(body)}',
    ];
    return Uri.parse('mailto:?${segments.join('&')}');
  }

  @override
  ConsumerState<AiTemplatesScreen> createState() => _AiTemplatesScreenState();
}

class _AiTemplatesScreenState extends ConsumerState<AiTemplatesScreen> {
  static const String _sessionOwner = 'templates_tab';

  RocTemplateCategory? _selectedCategory;
  RocTemplateSpec _selectedTemplate = RocTemplateLibrary.templates.first;
  RocEnhanceStyle _selectedStyle = RocEnhanceStyle.professional;
  RocLanguageEntry _spokenLanguage = RocLanguageCatalog.byCode('en');
  RocLanguageEntry _outputLanguage = RocLanguageCatalog.byCode('en');

  final TextEditingController _briefController = TextEditingController();
  final TextEditingController _recipientController = TextEditingController();
  final FocusNode _briefFocusNode = FocusNode();
  final FocusNode _recipientFocusNode = FocusNode();
  final ScrollController _scrollController = ScrollController();
  final GlobalKey _outputCardKey = GlobalKey();

  StreamSubscription<String>? _rawVoiceSub;
  StreamSubscription<VoiceAmplitudeFrame>? _ampVoiceSub;
  StreamSubscription<String>? _errVoiceSub;
  Timer? _typingDebounce;

  bool _isDictatingBrief = false;
  bool _isGenerating = false;
  bool _hasInputFocus = false;
  String? _voiceStatusHint;
  VoiceAmplitudeFrame _amplitudeFrame = VoiceAmplitudeFrame.idle();
  RocGeneratedTemplateOutput? _generated;
  RocTextAnalysisReport? _analysis;

  @override
  void initState() {
    super.initState();
    _bindTemplateVoiceStreams();
    _briefFocusNode.addListener(_onFocusChanged);
    _recipientFocusNode.addListener(_onFocusChanged);

    WidgetsBinding.instance.addPostFrameCallback((_) {
      final prefLang = ref.read(keyboardPreferencesProvider).voiceLanguage;
      final code = prefLang.whisperCode.isEmpty ? 'en' : prefLang.whisperCode;
      if (mounted) {
        setState(() {
          _spokenLanguage = RocLanguageCatalog.byCode(code);
        });
        _refreshInstantLocalPreview();
      }
    });
  }

  void _onFocusChanged() {
    if (!mounted) return;
    final focused = _briefFocusNode.hasFocus || _recipientFocusNode.hasFocus;
    if (focused != _hasInputFocus) {
      setState(() => _hasInputFocus = focused);
    }
  }

  void _bindTemplateVoiceStreams() {
    final voice = ref.read(rocVoiceCaptureEngineProvider);
    _rawVoiceSub = voice.rawTranscriptStream.listen((liveText) {
      if (!mounted || voice.activeSessionOwner != _sessionOwner) return;
      final trimmed = liveText.trim();
      if (trimmed.isEmpty) return;
      setState(() {
        _briefController.value = TextEditingValue(
          text: trimmed,
          selection: TextSelection.collapsed(offset: trimmed.length),
        );
        _voiceStatusHint = null;
      });
      _scheduleLivePreview();
    });

    _ampVoiceSub = voice.amplitudeStream.listen((frame) {
      if (!mounted || voice.activeSessionOwner != _sessionOwner) return;
      setState(() => _amplitudeFrame = frame);
    });

    _errVoiceSub = voice.errorStream.listen((err) {
      if (!mounted || voice.activeSessionOwner != _sessionOwner) return;
      setState(() {
        _isDictatingBrief = false;
        _voiceStatusHint = err;
      });
    });
  }

  @override
  void dispose() {
    _typingDebounce?.cancel();
    _rawVoiceSub?.cancel();
    _ampVoiceSub?.cancel();
    _errVoiceSub?.cancel();
    _briefFocusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _recipientFocusNode
      ..removeListener(_onFocusChanged)
      ..dispose();
    _scrollController.dispose();
    _briefController.dispose();
    _recipientController.dispose();
    super.dispose();
  }

  List<RocTemplateSpec> get _filteredTemplates {
    if (_selectedCategory == null) return RocTemplateLibrary.templates;
    return RocTemplateLibrary.templates
        .where((t) => t.category == _selectedCategory)
        .toList();
  }

  void _scheduleLivePreview() {
    _typingDebounce?.cancel();
    _typingDebounce = Timer(const Duration(milliseconds: 120), () {
      if (!mounted) return;
      _refreshInstantLocalPreview();
    });
  }

  /// Instant `< 3 ms` local preview updated live as the user types or switches
  /// templates/styles so the screen ALWAYS responds immediately!
  void _refreshInstantLocalPreview() {
    final account = ref.read(rocAccountProvider);
    final briefText = _briefController.text.trim();
    final preview = RocTemplateLibrary.generate(
      template: _selectedTemplate,
      rawBrief: briefText,
      recipientName: _recipientController.text.trim(),
      senderName: account.displayName ?? '',
      style: _selectedStyle,
    );
    setState(() {
      _generated = preview;
      _analysis = null;
    });
  }

  Future<void> _pickSpokenLanguage() async {
    final code = await RocLanguagePickerSheet.show(
      context,
      title: 'Speak Brief In',
      selectedIsoCode: _spokenLanguage.isoCode,
    );
    if (code != null && mounted) {
      if (_isDictatingBrief) {
        await ref.read(rocVoiceCaptureEngineProvider).stopAndRelease();
      }
      setState(() {
        _isDictatingBrief = false;
        _spokenLanguage = RocLanguageCatalog.byCode(code);
        _voiceStatusHint = null;
      });
    }
  }

  Future<void> _toggleDictateBrief() async {
    FocusScope.of(context).unfocus();
    final voice = ref.read(rocVoiceCaptureEngineProvider);
    final privacy = ref.read(activePrivacyDecisionProvider);

    if (_isDictatingBrief) {
      setState(() {
        _voiceStatusHint = 'Finishing ${_spokenLanguage.nativeName} voice…';
      });
      await RocHaptics.polishCompleted();
      final text = await voice.stopAndRelease();
      if (!mounted) return;
      setState(() {
        _isDictatingBrief = false;
        _voiceStatusHint = text.trim().isEmpty
            ? 'No clear speech heard. Tap Mic and speak your idea.'
            : null;
        if (text.trim().isNotEmpty) {
          _briefController.value = TextEditingValue(
            text: text.trim(),
            selection: TextSelection.collapsed(offset: text.trim().length),
          );
        }
      });
      if (_briefController.text.trim().isNotEmpty) {
        await _generateTemplate(scrollToOutput: true);
      }
      return;
    }

    setState(() {
      _voiceStatusHint =
          'Listening (${_spokenLanguage.nativeName})… Speak your idea, then tap Stop.';
    });
    await RocHaptics.dictationStarted();
    final dictTerms = await ref
        .read(rocMemoryRetrieverProvider)
        .topContextualStrings(limit: 90);
    final started = await voice.startCaptureForLanguageEntry(
      _spokenLanguage,
      privacy: privacy,
      sessionOwner: _sessionOwner,
      contextualVocabulary: dictTerms,
    );
    if (!mounted) return;
    setState(() {
      _isDictatingBrief = started;
      if (!started) {
        _voiceStatusHint = voice.lastError ??
            'Please allow Microphone and Speech permissions in Settings.';
      }
    });
  }

  Future<void> _generateTemplate({bool scrollToOutput = true}) async {
    FocusScope.of(context).unfocus();
    if (_isDictatingBrief) {
      final finalSpoken =
          await ref.read(rocVoiceCaptureEngineProvider).stopAndRelease();
      if (finalSpoken.trim().isNotEmpty) {
        _briefController.text = finalSpoken.trim();
      }
      _isDictatingBrief = false;
    }

    await RocHaptics.polishCompleted();
    setState(() {
      _isGenerating = true;
      _analysis = null;
      _voiceStatusHint = null;
    });

    final account = ref.read(rocAccountProvider);
    final retriever = ref.read(rocMemoryRetrieverProvider);
    final dictTerms = await retriever.topContextualStrings(limit: 90);

    var briefText = _briefController.text.trim();
    if (briefText.isEmpty) {
      briefText = _selectedTemplate.sampleBrief;
    }

    // Apply user's Personal Dictionary proper nouns & company names to the brief!
    final memCtx = await retriever.retrieve(rawTranscript: briefText);
    if (memCtx.hasAnyBiasing) {
      briefText = retriever.applyDeterministicBiasing(briefText, memCtx);
    }

    final translator = ref.read(rocTranslationServiceProvider);

    // If brief was written/spoken in Malayalam/Hindi/Arabic/Tamil/etc., translate
    // brief cleanly to English so structured email templates build naturally,
    // then translate the finished email/message into `_outputLanguage`!
    if (RegExp(
      r'[\u0900-\u0D7F\u0600-\u06FF\u3040-\u9FFF\uAC00-\uD7AF\u0400-\u04FF\u0E00-\u0E7F]',
    ).hasMatch(briefText)) {
      final enBrief = await translator.translateToIsoCode(
        text: briefText,
        targetIsoCode: 'en',
        sourceIsoCode: _spokenLanguage.isoCode,
        protectedEntities: dictTerms,
      );
      if (enBrief.didTranslate && enBrief.translatedText.isNotEmpty) {
        briefText = enBrief.translatedText;
      }
    }

    var generated = RocTemplateLibrary.generate(
      template: _selectedTemplate,
      rawBrief: briefText,
      recipientName: _recipientController.text.trim(),
      senderName: account.displayName ?? '',
      style: _selectedStyle,
    );

    if (_outputLanguage.isoCode.toLowerCase() != 'en') {
      final bodyTr = await translator.translateToIsoCode(
        text: generated.body,
        targetIsoCode: _outputLanguage.isoCode,
        sourceIsoCode: 'en',
        protectedEntities: dictTerms,
      );
      String? subjTr = generated.subject;
      if (generated.subject != null) {
        final sRes = await translator.translateToIsoCode(
          text: generated.subject!,
          targetIsoCode: _outputLanguage.isoCode,
          sourceIsoCode: 'en',
          protectedEntities: dictTerms,
        );
        if (sRes.didTranslate) subjTr = sRes.translatedText;
      }
      final finalBody =
          bodyTr.didTranslate ? bodyTr.translatedText : generated.body;
      generated = RocGeneratedTemplateOutput(
        subject: subjTr,
        body: finalBody,
        fullCopyText:
            subjTr != null ? 'Subject: $subjTr\n\n$finalBody' : finalBody,
      );
    }

    if (!mounted) return;
    setState(() {
      _isGenerating = false;
      _generated = generated;
    });

    if (scrollToOutput) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final ctx = _outputCardKey.currentContext;
        if (ctx != null) {
          Scrollable.ensureVisible(
            ctx,
            duration: const Duration(milliseconds: 280),
            curve: Curves.easeOutCubic,
            alignment: 0.12,
          );
        }
      });
    }
  }

  Future<void> _openInMailApp() async {
    final gen = _generated;
    if (gen == null) return;
    final uri = AiTemplatesScreen.buildRfc6068MailtoUri(
      subject: gen.subject,
      body: gen.body,
    );
    try {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {}
  }

  Future<void> _pickOutputLanguage() async {
    final code = await RocLanguagePickerSheet.show(
      context,
      title: 'Output Language',
      selectedIsoCode: _outputLanguage.isoCode,
    );
    if (code != null && mounted) {
      setState(() {
        _outputLanguage = RocLanguageCatalog.byCode(code);
      });
      await _generateTemplate(scrollToOutput: false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final shareService = ref.watch(rocShareAndKeyboardServiceProvider);
    final templates = _filteredTemplates;

    return Scaffold(
      backgroundColor: palette.canvas,
      body: RocAmbientCloudBackdrop(
        child: SafeArea(
          bottom: !widget.embeddedInTab,
          child: Column(
            children: <Widget>[
            // Top Header
            Padding(
              padding: const EdgeInsets.fromLTRB(16, 8, 14, 4),
              child: ConstrainedBox(
                constraints: const BoxConstraints(minHeight: 44),
                child: Row(
                  children: <Widget>[
                    const RocTypeMark(size: 26),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        'AI Templates',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: RocTypeTypography.editorialSheetTitle(
                          color: palette.inkPrimary,
                        ).copyWith(fontSize: 21),
                      ),
                    ),
                    InkWell(
                      onTap: _pickOutputLanguage,
                      borderRadius: BorderRadius.circular(999),
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: palette.subtle,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(color: palette.border, width: 0.8),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: <Widget>[
                            RocCustomVectorIcon(
                              kind: RocVectorIconKind.translateBridge,
                              size: 13.5,
                              color: palette.inkPrimary,
                            ),
                            const SizedBox(width: 5),
                            Text(
                              _outputLanguage.shortLabel,
                              style: RocTypeTypography.uiFooterCaption(
                                color: palette.inkPrimary,
                              ).copyWith(fontWeight: FontWeight.w600),
                            ),
                          ],
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ),

            Expanded(
              child: SingleChildScrollView(
                controller: _scrollController,
                keyboardDismissBehavior:
                    ScrollViewKeyboardDismissBehavior.onDrag,
                padding: const EdgeInsets.fromLTRB(16, 6, 16, 28),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    // 1. Category Filter Row with Custom Vector Icons & Glass Styling
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        children: <Widget>[
                          Padding(
                            padding: const EdgeInsets.only(right: 7),
                            child: RocStyleGlassChip(
                              label: 'All',
                              iconKind: RocVectorIconKind.smartSpark,
                              selected: _selectedCategory == null,
                              onTap: () =>
                                  setState(() => _selectedCategory = null),
                            ),
                          ),
                          for (final cat in RocTemplateCategory.values)
                            Padding(
                              padding: const EdgeInsets.only(right: 7),
                              child: RocStyleGlassChip(
                                label: cat.label,
                                iconKind: rocIconForCategoryLabel(cat.label),
                                selected: _selectedCategory == cat,
                                onTap: () {
                                  setState(() {
                                    _selectedCategory = cat;
                                    final matches = _filteredTemplates;
                                    if (matches.isNotEmpty &&
                                        !matches.contains(_selectedTemplate)) {
                                      _selectedTemplate = matches.first;
                                    }
                                  });
                                  _refreshInstantLocalPreview();
                                },
                              ),
                            ),
                        ],
                      ),
                    ),

                    const SizedBox(height: 12),

                    // 2. Visual Frosted-Glass Horizontal Template Picker Cards with Vector Icon Badges
                    SingleChildScrollView(
                      scrollDirection: Axis.horizontal,
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          for (var idx = 0;
                              idx < templates.length;
                              idx++) ...<Widget>[
                            if (idx > 0) const SizedBox(width: 11),
                            Builder(
                              builder: (context) {
                                final item = templates[idx];
                                final selected =
                                    item.id == _selectedTemplate.id;
                                final iconKind =
                                    rocIconForTemplateId(item.id);
                                return SizedBox(
                                  width: 198,
                                  child: RocGlassContainer(
                                    borderRadius: 18,
                                    padding: const EdgeInsets.all(13),
                                    highlighted: selected,
                                    tintColor: selected
                                        ? RocTypeColors.accentTerracotta
                                        : null,
                                    onTap: () {
                                      RocHaptics.tapLight();
                                      setState(() {
                                        _selectedTemplate = item;
                                      });
                                      _refreshInstantLocalPreview();
                                    },
                                    child: Column(
                                      crossAxisAlignment:
                                          CrossAxisAlignment.start,
                                      mainAxisSize: MainAxisSize.min,
                                      children: <Widget>[
                                        Row(
                                          mainAxisAlignment:
                                              MainAxisAlignment.spaceBetween,
                                          children: <Widget>[
                                            RocVectorIconBadge(
                                              kind: iconKind,
                                              size: 34,
                                              active: selected,
                                            ),
                                            const SizedBox(width: 6),
                                            Flexible(
                                              child: FittedBox(
                                                fit: BoxFit.scaleDown,
                                                child: Container(
                                                  padding:
                                                      const EdgeInsets.symmetric(
                                                    horizontal: 7,
                                                    vertical: 3,
                                                  ),
                                                  decoration: BoxDecoration(
                                                    color: selected
                                                        ? RocTypeColors
                                                            .accentTerracotta
                                                            .withValues(
                                                              alpha: 0.16,
                                                            )
                                                        : palette.subtle,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          999,
                                                        ),
                                                  ),
                                                  child: Text(
                                                    item.isEmail
                                                        ? 'Email'
                                                        : 'Message',
                                                    style: RocTypeTypography
                                                        .uiFooterCaption(
                                                      color: selected
                                                          ? RocTypeColors
                                                              .accentTerracotta
                                                          : palette.inkMuted,
                                                    ).copyWith(
                                                      fontSize: 9.5,
                                                      fontWeight:
                                                          FontWeight.w700,
                                                    ),
                                                  ),
                                                ),
                                              ),
                                            ),
                                          ],
                                        ),
                                        const SizedBox(height: 10),
                                        Text(
                                          item.title,
                                          maxLines: 1,
                                          overflow: TextOverflow.ellipsis,
                                          style: RocTypeTypography.uiCardTitle(
                                            color: palette.inkPrimary,
                                          ).copyWith(fontSize: 13.5),
                                        ),
                                        const SizedBox(height: 3),
                                        Text(
                                          item.subtitle,
                                          maxLines: 2,
                                          overflow: TextOverflow.ellipsis,
                                          style:
                                              RocTypeTypography.uiFooterCaption(
                                            color: palette.inkSecondary,
                                          ).copyWith(
                                            fontSize: 11.2,
                                            height: 1.25,
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                              },
                            ),
                          ],
                        ],
                      ),
                    ),

                    const SizedBox(height: 14),

                    // 3. Frosted-Glass Brief Composer Card (Speak in 209+ Languages OR Type 1-Line Idea)
                    RocGlassContainer(
                      padding: const EdgeInsets.all(16),
                      borderRadius: 22,
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: <Widget>[
                          Row(
                            children: <Widget>[
                              RocVectorIconBadge(
                                kind: rocIconForTemplateId(_selectedTemplate.id),
                                size: 30,
                                active: true,
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: Text(
                                  _selectedTemplate.title,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: RocTypeTypography.uiCardTitle(
                                    color: palette.inkPrimary,
                                  ),
                                ),
                              ),
                              if (_hasInputFocus)
                                TextButton(
                                  onPressed: () {
                                    FocusScope.of(context).unfocus();
                                    _generateTemplate(scrollToOutput: false);
                                  },
                                  style: TextButton.styleFrom(
                                    visualDensity: VisualDensity.compact,
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 8,
                                    ),
                                  ),
                                  child: const Text('Done'),
                                ),
                              InkWell(
                                onTap: _pickSpokenLanguage,
                                borderRadius: BorderRadius.circular(999),
                                child: Container(
                                  padding: const EdgeInsets.symmetric(
                                    horizontal: 9,
                                    vertical: 5,
                                  ),
                                  decoration: BoxDecoration(
                                    color: palette.subtle,
                                    borderRadius: BorderRadius.circular(999),
                                    border: Border.all(
                                      color: palette.border,
                                      width: 0.7,
                                    ),
                                  ),
                                  child: Row(
                                    mainAxisSize: MainAxisSize.min,
                                    children: <Widget>[
                                      Text(
                                        _spokenLanguage.shortLabel,
                                        style: RocTypeTypography.uiFooterCaption(
                                          color: palette.inkPrimary,
                                        ).copyWith(
                                          fontSize: 11,
                                          fontWeight: FontWeight.w600,
                                        ),
                                      ),
                                      Icon(
                                        Icons.arrow_drop_down_rounded,
                                        size: 15,
                                        color: palette.inkSecondary,
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                              const SizedBox(width: 6),
                              IconButton.filledTonal(
                                onPressed: _toggleDictateBrief,
                                style: IconButton.styleFrom(
                                  backgroundColor: _isDictatingBrief
                                      ? RocTypeColors.accentTerracotta
                                      : palette.subtle,
                                ),
                                icon: Icon(
                                  _isDictatingBrief
                                      ? Icons.stop_rounded
                                      : Icons.mic_rounded,
                                  size: 19,
                                  color: _isDictatingBrief
                                      ? Colors.white
                                      : palette.inkPrimary,
                                ),
                                tooltip: _isDictatingBrief
                                    ? 'Stop & generate'
                                    : 'Speak your brief',
                              ),
                            ],
                          ),
                          if (_isDictatingBrief || _voiceStatusHint != null) ...<Widget>[
                            const SizedBox(height: 8),
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 12,
                                vertical: 9,
                              ),
                              decoration: BoxDecoration(
                                color: _isDictatingBrief
                                    ? RocTypeColors.accentTerracotta
                                        .withValues(alpha: 0.12)
                                    : palette.subtle,
                                borderRadius: BorderRadius.circular(12),
                              ),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: <Widget>[
                                  Text(
                                    _voiceStatusHint ??
                                        'Listening (${_spokenLanguage.nativeName})…',
                                    style: RocTypeTypography.uiFooterCaption(
                                      color: _isDictatingBrief
                                          ? RocTypeColors.accentTerracotta
                                          : palette.inkSecondary,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  if (_isDictatingBrief) ...<Widget>[
                                    const SizedBox(height: 6),
                                    SymmetricWaveformBarStrip(
                                      bars: _amplitudeFrame.symmetricBars,
                                    ),
                                  ],
                                ],
                              ),
                            ),
                          ],
                          const SizedBox(height: 8),
                          TextField(
                            controller: _briefController,
                            focusNode: _briefFocusNode,
                            minLines: 2,
                            maxLines: 3,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => _scheduleLivePreview(),
                            onSubmitted: (_) =>
                                _generateTemplate(scrollToOutput: true),
                            style: RocTypeTypography.uiBodyMuted(
                              color: palette.inkPrimary,
                            ).copyWith(fontSize: 14.5),
                            decoration: InputDecoration(
                              hintText: _selectedTemplate.briefHint,
                              hintStyle: RocTypeTypography.uiBodyMuted(
                                color: palette.inkMuted,
                              ),
                              suffixIcon: _briefController.text.isNotEmpty
                                  ? IconButton(
                                      onPressed: () {
                                        _briefController.clear();
                                        _refreshInstantLocalPreview();
                                      },
                                      icon: Icon(
                                        Icons.clear_rounded,
                                        size: 18,
                                        color: palette.inkMuted,
                                      ),
                                      tooltip: 'Clear brief',
                                    )
                                  : null,
                              filled: true,
                              fillColor: palette.subtle,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: palette.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(14),
                                borderSide: BorderSide(color: palette.border),
                              ),
                            ),
                          ),
                          const SizedBox(height: 10),
                          TextField(
                            controller: _recipientController,
                            focusNode: _recipientFocusNode,
                            textInputAction: TextInputAction.done,
                            onChanged: (_) => _scheduleLivePreview(),
                            onSubmitted: (_) =>
                                _generateTemplate(scrollToOutput: true),
                            style: RocTypeTypography.uiBodyMuted(
                              color: palette.inkPrimary,
                            ).copyWith(fontSize: 14),
                            decoration: InputDecoration(
                              labelText: 'Recipient Name (Optional)',
                              hintText: 'e.g. Sarah / Rahul',
                              isDense: true,
                              filled: true,
                              fillColor: palette.subtle,
                              border: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: palette.border),
                              ),
                              enabledBorder: OutlineInputBorder(
                                borderRadius: BorderRadius.circular(12),
                                borderSide: BorderSide(color: palette.border),
                              ),
                            ),
                          ),
                          const SizedBox(height: 12),
                          Wrap(
                            spacing: 7,
                            runSpacing: 7,
                            children: const <RocEnhanceStyle>[
                              RocEnhanceStyle.professional,
                              RocEnhanceStyle.smartAi,
                              RocEnhanceStyle.friendly,
                              RocEnhanceStyle.concise,
                            ].map((s) {
                              final sel = _selectedStyle == s;
                              return RocStyleGlassChip(
                                label: s.label,
                                iconKind: rocIconForEnhanceLabel(s.label),
                                selected: sel,
                                useTerracottaSelection: true,
                                onTap: () {
                                  setState(() => _selectedStyle = s);
                                  _refreshInstantLocalPreview();
                                },
                              );
                            }).toList(),
                          ),
                          const SizedBox(height: 14),
                          SizedBox(
                            width: double.infinity,
                            height: 48,
                            child: ElevatedButton.icon(
                              onPressed: _isGenerating
                                  ? null
                                  : () =>
                                      _generateTemplate(scrollToOutput: true),
                              style: ElevatedButton.styleFrom(
                                backgroundColor: palette.ctaFill,
                                foregroundColor: palette.ctaText,
                                elevation: 0,
                                shape: const StadiumBorder(),
                              ),
                              icon: _isGenerating
                                  ? SizedBox(
                                      width: 16,
                                      height: 16,
                                      child: CircularProgressIndicator(
                                        strokeWidth: 2,
                                        color: palette.ctaText,
                                      ),
                                    )
                                  : RocCustomVectorIcon(
                                      kind: RocVectorIconKind
                                          .tabTemplatesCompose,
                                      size: 16.5,
                                      color: palette.ctaText,
                                    ),
                              label: Text(
                                _isGenerating
                                    ? 'Generating…'
                                    : (_selectedTemplate.isEmail
                                        ? 'Generate Email (${_outputLanguage.shortLabel})'
                                        : 'Generate Message (${_outputLanguage.shortLabel})'),
                                style: RocTypeTypography.uiPillCta(
                                  color: palette.ctaText,
                                ),
                              ),
                            ),
                          ),
                        ],
                      ),
                    ),

                    // 4. Live Frosted-Glass Generated Output + Analyze / Copy / Mail / Share
                    if (_generated != null) ...<Widget>[
                      const SizedBox(height: 14),
                      RocGlassContainer(
                        key: _outputCardKey,
                        padding: const EdgeInsets.all(16),
                        borderRadius: 22,
                        highlighted: true,
                        tintColor: RocTypeColors.accentTerracotta,
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: <Widget>[
                            Row(
                              children: <Widget>[
                                const Icon(
                                  Icons.mark_email_read_outlined,
                                  size: 16,
                                  color: RocTypeColors.accentTerracotta,
                                ),
                                const SizedBox(width: 6),
                                Expanded(
                                  child: Text(
                                    _briefController.text.trim().isEmpty
                                        ? 'LIVE SAMPLE PREVIEW'
                                        : 'READY TO SEND • ${_outputLanguage.nativeName.toUpperCase()}',
                                    maxLines: 1,
                                    overflow: TextOverflow.ellipsis,
                                    style: RocTypeTypography.uiFooterCaption(
                                      color: RocTypeColors.accentTerracotta,
                                    ).copyWith(
                                      fontSize: 10.5,
                                      fontWeight: FontWeight.w700,
                                      letterSpacing: 0.5,
                                    ),
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 8),
                            if (_generated!.subject != null) ...<Widget>[
                              Text(
                                'Subject: ${_generated!.subject!}',
                                style: RocTypeTypography.uiCardTitle(
                                  color: palette.inkPrimary,
                                ),
                              ),
                              Divider(height: 18, color: palette.border),
                            ],
                            SelectableText(
                              _generated!.body,
                              style: RocTypeTypography.uiBodyMuted(
                                color: palette.inkPrimary,
                              ).copyWith(fontSize: 14.5, height: 1.55),
                            ),
                            const SizedBox(height: 14),
                            Wrap(
                              spacing: 8,
                              runSpacing: 8,
                              children: <Widget>[
                                OutlinedButton.icon(
                                  onPressed: () async {
                                    await shareService.copyPolishedText(
                                      _generated!.fullCopyText,
                                    );
                                    if (context.mounted) {
                                      ScaffoldMessenger.of(context)
                                          .showSnackBar(
                                        const SnackBar(
                                          content: Text('Copied to clipboard'),
                                          duration: Duration(seconds: 1),
                                        ),
                                      );
                                    }
                                  },
                                  icon: RocCustomVectorIcon(
                                    kind: RocVectorIconKind.actionCopy,
                                    size: 14.5,
                                    color: palette.inkPrimary,
                                  ),
                                  label: const Text('Copy'),
                                ),
                                if (_selectedTemplate.isEmail)
                                  OutlinedButton.icon(
                                    onPressed: _openInMailApp,
                                    icon: RocCustomVectorIcon(
                                      kind: RocVectorIconKind.actionMail,
                                      size: 14.5,
                                      color: palette.inkPrimary,
                                    ),
                                    label: const Text('Open Mail'),
                                  ),
                                OutlinedButton.icon(
                                  onPressed: () {
                                    setState(() {
                                      _analysis = RocWritingAnalyzer.analyze(
                                        displayText: _generated!.body,
                                        rawOriginal: _briefController.text,
                                      );
                                    });
                                  },
                                  icon: RocCustomVectorIcon(
                                    kind: RocVectorIconKind.actionAnalyze,
                                    size: 14.5,
                                    color: palette.inkPrimary,
                                  ),
                                  label: const Text('Analyze'),
                                ),
                                OutlinedButton.icon(
                                  onPressed: () => shareService.shareAnywhere(
                                    _generated!.fullCopyText,
                                  ),
                                  icon: RocCustomVectorIcon(
                                    kind: RocVectorIconKind.actionShare,
                                    size: 14.5,
                                    color: palette.inkPrimary,
                                  ),
                                  label: const Text('Share'),
                                ),
                              ],
                            ),
                            if (_analysis != null) ...<Widget>[
                              const SizedBox(height: 12),
                              Container(
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: palette.subtle,
                                  borderRadius: BorderRadius.circular(14),
                                ),
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: <Widget>[
                                    Text(
                                      'Clarity Score: ${_analysis!.clarityScore}/100  •  ${_analysis!.toneLabel}',
                                      style: RocTypeTypography.uiCardTitle(
                                        color: RocTypeColors.statusSageGreen,
                                      ).copyWith(fontSize: 13),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '${_analysis!.detectedScriptLanguage}  •  ${_analysis!.wordCount} words  •  ~${_analysis!.estimatedReadSeconds}s read',
                                      style: RocTypeTypography.uiFooterCaption(
                                        color: palette.inkSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ],
                        ),
                      ),
                    ],
                  ],
                ),
              ),
            ),
          ],
        ),
        ),
      ),
    );
  }
}
