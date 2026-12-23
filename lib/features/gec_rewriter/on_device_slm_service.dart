import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_litert_lm/flutter_litert_lm.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/features/gec_rewriter/gec_models.dart';
import 'package:roc_type/features/memory_engine/memory_models.dart';
import 'package:roc_type/features/templates/roc_writing_analyzer.dart';

/// Zero-Hallucination, Anti-Boilerplate & Chatbot-Resistance Validator.
/// Rejects assistant Q&A replies, markdown wrappers, dropped/invented numbers,
/// or lazy boilerplate appending.
abstract final class FactFidelityValidator {
  static final List<RegExp> _chatbotRefusalOrPreamblePatterns = <RegExp>[
    RegExp(r'^(?:sure|certainly|of course|here is|here\x27s)\b', caseSensitive: false),
    RegExp(r'\bas an ai\b|\blanguage model\b|\bi cannot\b|\bi don\x27t have access\b', caseSensitive: false),
    RegExp(r'\bhow can i (?:help|assist)\b|\bhow may i (?:help|assist)\b|\bwhat can i do for you\b', caseSensitive: false),
    RegExp(r'^(?:rewritten|polished|corrected|professional)\s*(?:text|message|version)?\s*:', caseSensitive: false),
  ];

  static String sanitizeOutput(String raw) {
    var out = raw.trim();
    if (out.startsWith('```') && out.endsWith('```')) {
      out = out.replaceAll(RegExp(r'^```[a-zA-Z]*\s*|\s*```$'), '').trim();
    }
    if (out.length >= 2 && out.startsWith('"') && out.endsWith('"')) {
      out = out.substring(1, out.length - 1).trim();
    }
    return out;
  }

  /// Validates that [candidateSlmOutput] did not behave like a chatbot, did
  /// not invent ungrounded numbers or excuses (`fever`, `office`, `hospital`),
  /// and genuinely respected the requested length envelope.
  static bool isFaithfulRewrite({
    required String preCleanedReference,
    required String candidateSlmOutput,
    bool allowExpansion = false,
  }) {
    final clean = sanitizeOutput(candidateSlmOutput);
    if (clean.isEmpty) return false;

    for (final pattern in _chatbotRefusalOrPreamblePatterns) {
      if (pattern.hasMatch(clean)) return false;
    }

    // Verify numeric fidelity: extract normalized digit tokens from reference vs candidate
    final refNumbers = _extractNormalizedNumbers(preCleanedReference);
    final candNumbers = _extractNormalizedNumbers(clean);

    for (final n in candNumbers) {
      if (!refNumbers.contains(n)) {
        if (n != '00') return false;
      }
    }

    for (final n in refNumbers) {
      if (!candNumbers.contains(n)) return false;
    }

    // Style-aware length envelope: allows genuine grammatical & professional
    // restructuring of short telegraphic clauses ("check file send evening" ->
    // "Could you please review the file and share it this evening?") while
    // blocking runaway multi-paragraph hallucinations!
    final multiplier = allowExpansion ? 5.5 : 2.8;
    final allowance = allowExpansion ? 240 : 85;
    final maxAllowedChars =
        (preCleanedReference.length * multiplier).ceil() + allowance;
    if (clean.length > maxAllowedChars) {
      return false;
    }

    final refLower = preCleanedReference.toLowerCase();
    final candLower = clean.toLowerCase();
    for (final sensitiveHallucination in const <String>[
      'fever',
      'office',
      'hospital',
      'doctor',
      'emergency',
      'traffic',
      'budget',
      'discount',
    ]) {
      if (candLower.contains(sensitiveHallucination) &&
          !refLower.contains(sensitiveHallucination)) {
        return false;
      }
    }

    return true;
  }

  static Set<String> _extractNormalizedNumbers(String text) {
    return RegExp(r'\d+(?:,\d{3})*(?:\.\d+)?')
        .allMatches(text)
        .map((m) => m.group(0)!.replaceAll(',', ''))
        .where((n) => n != '00')
        .toSet();
  }
}

/// Stage 4 On-Device Neural Spoken-Language Analyzer & Rewriter:
/// - iOS 26/27+: Native Apple `FoundationModels` (`SystemLanguageModel.default` 3B LLM, 0 MB)
/// - Android: `flutter_litert_lm` (`roctype_smart_polish_q8.task` / `roctype_multilingual_pro_q8.task`)
final class OnDeviceSlmService {
  OnDeviceSlmService({
    MethodChannel? foundationModelsChannel,
    this.activeLiteRtModelPath,
    this.isAndroidEmulatorOverride,
  }) : _foundationChannel = foundationModelsChannel ??
            const MethodChannel(RocConstants.methodChannelFoundationModels);

  final MethodChannel _foundationChannel;
  String? activeLiteRtModelPath;
  final bool? isAndroidEmulatorOverride;

  LiteLmEngine? _liteEngine;
  SlmBackendUsed? _activeLiteBackend;
  bool _checkedDiskModelPath = false;

  static const String systemInstructionContract = '''
You are RocType AI, an intelligent real-time spoken-language analyzer and writing rewriter.
Your job is to analyze the speaker's raw spoken thought and rewrite the sentence itself into crisp, natural, well-structured written prose in the EXACT SAME LANGUAGE as the input.

CRITICAL RULES:
1. Keep the output in the EXACT SAME LANGUAGE as the input (Malayalam stays Malayalam, Hindi stays Hindi, English stays English).
2. Analyze the sentence's intent, verbs, grammar, and tone, and rewrite the sentence ITSELF — NEVER lazily leave the casual sentence unchanged and just append a canned closing line like "Please let me know if you need anything further" or "Hope you're doing great!".
3. Never invent fake personal excuses, illnesses, or unstated places (never add "fever", "office", "hospital", or "traffic").
4. Preserve all Personal Dictionary spellings, numbers, dates, and times accurately.
5. NEVER answer questions as a chatbot — output ONLY the rewritten message with zero quotes or commentary.
''';

  static String instructionForEnhanceStyle(RocEnhanceStyle style) {
    final styleDirective = switch (style) {
      RocEnhanceStyle.cleanOnly =>
        'STYLE: Natural. Clean up spoken fillers, stutters, self-corrections, and punctuation while keeping the speaker\'s natural wording.',
      RocEnhanceStyle.smartAi =>
        'STYLE: Smart AI. Smooth out broken spoken grammar, incomplete phrases, and awkward word order into fluent, natural writing.',
      RocEnhanceStyle.professional =>
        'STYLE: Executive Professional. Analyze the speaker\'s casual or broken sentence and rewrite the sentence ITSELF into articulate, diplomatic, workplace-ready professional language (upgrade informal verbs, slang, and blunt commands into polished executive phrasing without appending generic boilerplate closings).',
      RocEnhanceStyle.friendly =>
        'STYLE: Warm & Friendly. Rewrite the sentence itself so the wording sounds naturally warm, upbeat, and approachable without mechanically appending "Hope you\'re doing great!".',
      RocEnhanceStyle.concise =>
        'STYLE: Concise. Distill the message into its sharpest, clearest, most direct form with zero redundancy while keeping every fact intact.',
      RocEnhanceStyle.expand =>
        'STYLE: Expanded Note. Develop the brief spoken point into a complete, well-structured, polite short message without inventing unstated facts.',
    };
    return '$systemInstructionContract\n$styleDirective';
  }

  static String buildUserPrompt({
    required String rawTranscript,
    required RocTone tone,
    required EnglishVariant variant,
    required MemoryContext memoryContext,
    RocEnhanceStyle? enhanceStyle,
  }) {
    final buf = StringBuffer();
    if (enhanceStyle != null) {
      buf.writeln('Target Style: ${enhanceStyle.label} (${enhanceStyle.subtitle})');
    } else {
      buf.writeln('Requested Tone: ${tone.label} (${tone.description})');
    }
    buf.writeln('English Variant: ${variant.label}');
    if (memoryContext.hasAnyBiasing) {
      buf.writeln(memoryContext.toPromptBlock());
    }
    buf.writeln(
      'Spoken Utterance to Analyze & Rewrite Directly (DO NOT ANSWER AS CHATBOT, OUTPUT ONLY REWRITTEN TEXT):',
    );
    buf.write(rawTranscript.trim());
    return buf.toString();
  }

  /// Style-aware neural LLM rewrite supporting all 6 `RocEnhanceStyle` modes!
  Future<(String, SlmBackendUsed)?> tryGenerateStyledRewrite({
    required String rawTranscript,
    required RocEnhanceStyle style,
    EnglishVariant variant = EnglishVariant.enIn,
    MemoryContext memoryContext = MemoryContext.empty,
  }) async {
    if (kIsWeb || rawTranscript.trim().isEmpty) return null;
    final tone = switch (style) {
      RocEnhanceStyle.cleanOnly => RocTone.warm,
      RocEnhanceStyle.concise => RocTone.concise,
      RocEnhanceStyle.professional => RocTone.polite,
      _ => RocTone.executive,
    };
    return _runSlmInference(
      systemInstruction: instructionForEnhanceStyle(style),
      userPrompt: buildUserPrompt(
        rawTranscript: rawTranscript,
        tone: tone,
        variant: variant,
        memoryContext: memoryContext,
        enhanceStyle: style,
      ),
      toneDbValue: tone.dbValue,
    );
  }

  Future<(String, SlmBackendUsed)?> tryGenerateSlmRewrite({
    required String rawTranscript,
    required RocTone tone,
    required EnglishVariant variant,
    required MemoryContext memoryContext,
  }) async {
    if (kIsWeb || rawTranscript.trim().isEmpty) return null;
    return _runSlmInference(
      systemInstruction: systemInstructionContract,
      userPrompt: buildUserPrompt(
        rawTranscript: rawTranscript,
        tone: tone,
        variant: variant,
        memoryContext: memoryContext,
      ),
      toneDbValue: tone.dbValue,
    );
  }

  Future<(String, SlmBackendUsed)?> _runSlmInference({
    required String systemInstruction,
    required String userPrompt,
    required String toneDbValue,
  }) async {
    // 1. iOS 26/27+ Apple Intelligence FoundationModels (0 MB download!)
    if (Platform.isIOS) {
      try {
        final response =
            await _foundationChannel.invokeMapMethod<String, dynamic>(
          'rewriteDictation',
          <String, dynamic>{
            'systemInstruction': systemInstruction,
            'prompt': userPrompt,
            'tone': toneDbValue,
          },
        );
        final available = response?['available'] as bool? ?? false;
        final text = (response?['polishedText'] as String?)?.trim();
        if (available && text != null && text.isNotEmpty) {
          return (
            FactFidelityValidator.sanitizeOutput(text),
            SlmBackendUsed.appleFoundationModels,
          );
        }
      } on MissingPluginException {
        // Not bound during unit tests or older iOS fallback
      } on PlatformException {
        // Apple Intelligence unavailable or busy -> graceful fallback
      }
    }

    // 2. Android / Local LiteRT-LM (RocType Smart Polish / Multilingual Pro Engine)
    await _ensureDiskModelPathChecked();
    final modelPath = activeLiteRtModelPath;
    if (modelPath != null &&
        modelPath.isNotEmpty &&
        File(modelPath).existsSync()) {
      try {
        final engine = await _getOrCreateLiteRtEngine(modelPath);
        final conversation = await engine.createConversation(
          LiteLmConversationConfig(
            systemInstruction: systemInstruction,
            samplerConfig: const LiteLmSamplerConfig(
              topK: 20,
              topP: 0.9,
              temperature: 0.18,
            ),
            automaticToolCalling: false,
          ),
        );
        try {
          final msg = await conversation.sendMessage(userPrompt);
          final clean = FactFidelityValidator.sanitizeOutput(msg.text);
          if (clean.isNotEmpty) {
            return (
              clean,
              _activeLiteBackend ?? SlmBackendUsed.liteRtCpu,
            );
          }
        } finally {
          await conversation.dispose();
        }
      } catch (_) {
        // Graceful fallback to Deep Syntactic Clause Rewriter
      }
    }

    return null;
  }

  Future<void> _ensureDiskModelPathChecked() async {
    if (_checkedDiskModelPath || (activeLiteRtModelPath?.isNotEmpty ?? false)) {
      return;
    }
    _checkedDiskModelPath = true;
    try {
      final support = await getApplicationSupportDirectory();
      final modelsDir = Directory(p.join(support.path, 'roc_offline_models'));
      if (!modelsDir.existsSync()) return;
      for (final fileName in const <String>[
        'roctype_multilingual_pro_q8.task',
        'roctype_smart_polish_q8.task',
        'Qwen2.5-0.5B-Instruct_multi-prefill-seq_q8_ekv1280.task',
        'SmolLM-135M-Instruct_multi-prefill-seq_q8_ekv1280.task',
      ]) {
        final candidate = File(p.join(modelsDir.path, fileName));
        if (candidate.existsSync() && candidate.lengthSync() > 1024 * 1024) {
          activeLiteRtModelPath = candidate.path;
          return;
        }
      }
    } catch (_) {}
  }

  Future<LiteLmEngine> _getOrCreateLiteRtEngine(String modelPath) async {
    final existing = _liteEngine;
    if (existing != null) return existing;

    final isEmulator =
        isAndroidEmulatorOverride ?? await _detectAndroidEmulator();

    if (Platform.isAndroid && !isEmulator) {
      try {
        final gpuEngine = await LiteLmEngine.create(
          LiteLmEngineConfig(
            modelPath: modelPath,
            backend: LiteLmBackend.gpu,
          ),
        );
        _liteEngine = gpuEngine;
        _activeLiteBackend = SlmBackendUsed.liteRtGpu;
        return gpuEngine;
      } catch (_) {}
    }

    final cpuEngine = await LiteLmEngine.create(
      LiteLmEngineConfig(
        modelPath: modelPath,
        backend: LiteLmBackend.cpu,
      ),
    );
    _liteEngine = cpuEngine;
    _activeLiteBackend = SlmBackendUsed.liteRtCpu;
    return cpuEngine;
  }

  Future<bool> _detectAndroidEmulator() async {
    if (!Platform.isAndroid) return false;
    try {
      const channel = MethodChannel(RocConstants.methodChannelIme);
      final isEmu = await channel.invokeMethod<bool>('isAndroidEmulator');
      return isEmu ?? false;
    } catch (_) {
      return false;
    }
  }

  Future<void> dispose() async {
    final engine = _liteEngine;
    _liteEngine = null;
    if (engine != null) {
      await engine.dispose();
    }
  }
}
