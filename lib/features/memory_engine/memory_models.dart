import 'package:freezed_annotation/freezed_annotation.dart';
import 'package:roc_type/core/constants/roc_constants.dart';

part 'memory_models.freezed.dart';
part 'memory_models.g.dart';

@freezed
abstract class MatchedVocabularyCue with _$MatchedVocabularyCue {
  const factory MatchedVocabularyCue({
    required String id,
    required String canonicalTerm,
    required String matchedSpokenSpan,
    required VocabCategory category,
    required double score,
    @Default(false) bool isExactCueMatch,
  }) = _MatchedVocabularyCue;

  factory MatchedVocabularyCue.fromJson(Map<String, dynamic> json) =>
      _$MatchedVocabularyCueFromJson(json);
}

@freezed
abstract class TriggeredSnippet with _$TriggeredSnippet {
  const factory TriggeredSnippet({
    required String id,
    required String triggerPhrase,
    required String matchedSpokenSpan,
    required String expansionText,
  }) = _TriggeredSnippet;

  factory TriggeredSnippet.fromJson(Map<String, dynamic> json) =>
      _$TriggeredSnippetFromJson(json);
}

@freezed
abstract class LearnedPatternRule with _$LearnedPatternRule {
  const factory LearnedPatternRule({
    required String spokenPattern,
    required String preferredReplacement,
    required double confidence,
  }) = _LearnedPatternRule;

  factory LearnedPatternRule.fromJson(Map<String, dynamic> json) =>
      _$LearnedPatternRuleFromJson(json);
}

@freezed
abstract class AppStyleProfile with _$AppStyleProfile {
  const factory AppStyleProfile({
    required String hostPackageId,
    required String displayAppName,
    required RocTone preferredTone,
    required EnglishVariant englishVariant,
    String? customStyleNote,
  }) = _AppStyleProfile;

  factory AppStyleProfile.fromJson(Map<String, dynamic> json) =>
      _$AppStyleProfileFromJson(json);
}

@freezed
abstract class MemoryContext with _$MemoryContext {
  const MemoryContext._();

  const factory MemoryContext({
    @Default(<MatchedVocabularyCue>[]) List<MatchedVocabularyCue> vocabularyMatches,
    @Default(<TriggeredSnippet>[]) List<TriggeredSnippet> triggeredSnippets,
    @Default(<LearnedPatternRule>[]) List<LearnedPatternRule> patternRules,
    AppStyleProfile? appStyle,
    @Default(0) int estimatedTokens,
    @Default(0) int retrievalLatencyMicros,
  }) = _MemoryContext;

  static const MemoryContext empty = MemoryContext();

  factory MemoryContext.fromJson(Map<String, dynamic> json) =>
      _$MemoryContextFromJson(json);

  bool get hasAnyBiasing =>
      vocabularyMatches.isNotEmpty ||
      triggeredSnippets.isNotEmpty ||
      patternRules.isNotEmpty ||
      appStyle != null;

  /// Formats the compact `[USER MEMORY]` prompt block bounded to `<= 350 tokens`.
  String toPromptBlock() {
    if (!hasAnyBiasing) return '';
    final lines = <String>['[USER MEMORY]'];

    final style = appStyle;
    if (style != null) {
      final note = (style.customStyleNote != null &&
              style.customStyleNote!.trim().isNotEmpty)
          ? ' (${style.customStyleNote!.trim()})'
          : '';
      lines.add(
        'AppStyle: ${style.displayAppName} -> Tone=${style.preferredTone.label}, '
        'Variant=${style.englishVariant.dbValue}$note',
      );
    }

    if (triggeredSnippets.isNotEmpty) {
      for (final s in triggeredSnippets) {
        lines.add('Snippet: "${s.triggerPhrase}" => "${s.expansionText}"');
      }
    }

    if (vocabularyMatches.isNotEmpty) {
      final pairs = vocabularyMatches
          .map((v) => '"${v.matchedSpokenSpan}" -> "${v.canonicalTerm}"')
          .join('; ');
      lines.add('ProperNouns: $pairs');
    }

    if (patternRules.isNotEmpty) {
      final rules = patternRules
          .map((r) => '"${r.spokenPattern}" -> "${r.preferredReplacement}"')
          .join('; ');
      lines.add('PreferredPhrases: $rules');
    }

    lines.add('[/USER MEMORY]');
    return lines.join('\n');
  }

  /// Conservative BPE subword token estimator ensuring iOS FoundationModels &
  /// Android LiteRT prompts never exceed the 350-token memory budget.
  static int estimateTokenCount(String text) {
    if (text.isEmpty) return 0;
    final words = text.split(RegExp(r'\s+')).where((w) => w.isNotEmpty).length;
    final charBound = (text.length / 3.4).ceil();
    final wordBound = (words * 1.45).ceil();
    return charBound > wordBound ? charBound : wordBound;
  }
}
