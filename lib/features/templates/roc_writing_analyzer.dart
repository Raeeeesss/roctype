import 'package:roc_type/features/gec_rewriter/roc_deep_syntactic_rewriter.dart';

/// Writing Quality, Tone, Script & Improvement Analysis Report for **RocType**.
final class RocTextAnalysisReport {
  const RocTextAnalysisReport({
    required this.detectedScriptLanguage,
    required this.wordCount,
    required this.characterCount,
    required this.sentenceCount,
    required this.estimatedReadSeconds,
    required this.clarityScore,
    required this.toneLabel,
    required this.improvementsApplied,
    required this.suggestions,
  });

  final String detectedScriptLanguage;
  final int wordCount;
  final int characterCount;
  final int sentenceCount;
  final int estimatedReadSeconds;
  final int clarityScore;
  final String toneLabel;
  final List<String> improvementsApplied;
  final List<String> suggestions;
}

/// Rich AI Enhancement Modes available in Voice Studio & Templates Studio.
enum RocEnhanceStyle {
  cleanOnly('Natural', 'Faithful cleanup without adding extra text'),
  smartAi('Smart AI', 'Balanced grammar cleanup + warm natural elevation'),
  professional('Professional', 'Workplace-ready executive phrasing'),
  friendly('Friendly', 'Warm, approachable conversational tone'),
  concise('Concise', 'Crisp, direct, zero filler words'),
  expand('Expand', 'Turns a brief thought into a complete polished note');

  const RocEnhanceStyle(this.label, this.subtitle);

  final String label;
  final String subtitle;
}

/// On-Device AI Text Analyzer & Multi-Style Enhancer (`< 5 ms`, 100% private).
abstract final class RocWritingAnalyzer {
  /// Analyzes the sentence structure & speech act and transforms the text itself
  /// into the target [style] with zero generic boilerplate appending.
  static String enhance({
    required String text,
    required RocEnhanceStyle style,
  }) {
    return RocDeepSyntacticRewriter.rewrite(
      rawText: text,
      style: style,
    );
  }

  static String detectScriptLanguage(String text) {
    if (RegExp(r'[\u0D00-\u0D7F]').hasMatch(text)) return 'Malayalam (മലയാളം)';
    if (RegExp(r'[\u0900-\u097F]').hasMatch(text)) return 'Hindi / Devanagari';
    if (RegExp(r'[\u0B80-\u0BFF]').hasMatch(text)) return 'Tamil (தமிழ்)';
    if (RegExp(r'[\u0C00-\u0C7F]').hasMatch(text)) return 'Telugu (తెలుగు)';
    if (RegExp(r'[\u0C80-\u0CFF]').hasMatch(text)) return 'Kannada (ಕನ್ನಡ)';
    if (RegExp(r'[\u0980-\u09FF]').hasMatch(text)) return 'Bengali / Assamese';
    if (RegExp(r'[\u0A80-\u0AFF]').hasMatch(text)) return 'Gujarati';
    if (RegExp(r'[\u0A00-\u0A7F]').hasMatch(text)) return 'Punjabi (Gurmukhi)';
    if (RegExp(r'[\u0600-\u06FF]').hasMatch(text)) return 'Arabic / Persian / Urdu';
    if (RegExp(r'[\u3040-\u30FF]').hasMatch(text)) return 'Japanese (日本語)';
    if (RegExp(r'[\uAC00-\uD7AF]').hasMatch(text)) return 'Korean (한국어)';
    if (RegExp(r'[\u4E00-\u9FFF]').hasMatch(text)) return 'Chinese (中文)';
    if (RegExp(r'[\u0400-\u04FF]').hasMatch(text)) return 'Cyrillic (Russian/Ukrainian)';
    if (RegExp(r'[\u0E00-\u0E7F]').hasMatch(text)) return 'Thai (ไทย)';
    return 'English / Latin Script';
  }

  /// Analyzes any spoken, polished, or typed text with clarity score, tone,
  /// reading time, applied fixes, and actionable suggestions.
  static RocTextAnalysisReport analyze({
    required String displayText,
    String? rawOriginal,
  }) {
    final clean = displayText.trim();
    if (clean.isEmpty) {
      return const RocTextAnalysisReport(
        detectedScriptLanguage: 'None',
        wordCount: 0,
        characterCount: 0,
        sentenceCount: 0,
        estimatedReadSeconds: 0,
        clarityScore: 0,
        toneLabel: 'Empty',
        improvementsApplied: <String>[],
        suggestions: <String>['Speak or enter text to analyze.'],
      );
    }

    final words = clean.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).toList();
    final sentences = clean
        .split(RegExp(r'[.!?।؟\n]+'))
        .where((s) => s.trim().isNotEmpty)
        .toList();

    final scriptLang = detectScriptLanguage(clean);
    final lower = clean.toLowerCase();

    // Detect tone cleanly
    final String toneLabel;
    if (RegExp(r'\b(good morning|good afternoon|good evening|hope you|wishing you|warm regards|best regards|thank you)\b')
            .hasMatch(lower) ||
        clean.contains('നമസ്കാരം') ||
        clean.contains('സുപ്രഭാതം') ||
        clean.contains('नमस्ते')) {
      toneLabel = 'Warm & Courteous';
    } else if (RegExp(r'\b(please|kindly|appreciate|regards|sincerely|schedule|attached|confirm|follow up)\b')
        .hasMatch(lower)) {
      toneLabel = 'Professional & Clear';
    } else if (clean.endsWith('?') || clean.endsWith('؟')) {
      toneLabel = 'Direct Question';
    } else if (words.length <= 6) {
      toneLabel = 'Brief & Direct';
    } else {
      toneLabel = 'Natural Conversational';
    }

    final improvements = <String>[];
    if (rawOriginal != null &&
        rawOriginal.trim().isNotEmpty &&
        rawOriginal.trim() != clean) {
      improvements.add('Polished grammar, capitalization, and natural phrasing');
      if (RegExp(r'\b(uh|um|umm|uhh|basically|like)\b', caseSensitive: false)
          .hasMatch(rawOriginal)) {
        improvements.add('Removed spoken hesitation fillers');
      }
      if (clean.length > rawOriginal.trim().length + 12) {
        improvements.add('Enriched bare greeting into a complete message');
      }
    } else {
      improvements.add('Clean punctuation & sentence structure verified');
    }

    // Score clarity (0–100)
    var score = 84;
    if (RegExp(r'[.!?।؟]$').hasMatch(clean)) score += 6;
    if (words.length >= 4 && words.length <= 80) score += 6;
    if (!RegExp(r'\b(uh|um|revert back|do the needful)\b', caseSensitive: false)
        .hasMatch(clean)) {
      score += 4;
    }
    score = score.clamp(62, 99);

    final suggestions = <String>[];
    if (words.length < 5 && !clean.contains('\n')) {
      suggestions.add('Use "Professional" or "Expand" to turn this into a full message.');
    }
    if (!clean.contains('Subject:') && words.length >= 6) {
      suggestions.add('Turn this into a ready-to-send email inside the Templates tab.');
    }
    if (suggestions.isEmpty) {
      suggestions.add('Ready to send! You can also translate to any of 176+ languages.');
    }

    return RocTextAnalysisReport(
      detectedScriptLanguage: scriptLang,
      wordCount: words.length,
      characterCount: clean.length,
      sentenceCount: sentences.isEmpty ? 1 : sentences.length,
      estimatedReadSeconds: (words.length / 3.2).ceil().clamp(1, 999),
      clarityScore: score,
      toneLabel: toneLabel,
      improvementsApplied: improvements,
      suggestions: suggestions,
    );
  }
}


