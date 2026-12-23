import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/core/security/privacy_guard.dart';
import 'package:roc_type/features/memory_engine/phonetic_encoder.dart';
import 'package:roc_type/features/memory_engine/roc_memory_retriever.dart';

final class VocabularyLearningSuggestion {
  const VocabularyLearningSuggestion({
    required this.canonicalTerm,
    required this.spokenMishearingCue,
    required this.occurrenceCount,
    required this.autoSavedToDatabase,
  });

  final String canonicalTerm;
  final String spokenMishearingCue;
  final int occurrenceCount;
  final bool autoSavedToDatabase;
}

/// Passive Self-Learning Loop (Part 4.3):
/// Detects proper-noun edits between `polishedText` and `userEditedFinal`.
/// - Strictly no-ops whenever `PrivacyGuard` disables `allowMemoryLearning`.
/// - Stages a 1-tap suggestion (`Remember "Kozhikode"?`) on first edit, and
///   automatically promotes to `memory_vocabulary` on second edit or explicit confirmation.
final class PassiveMemoryLearner {
  PassiveMemoryLearner({
    required RocDatabase database,
    required RocMemoryRetriever retriever,
  })  : _db = database,
        // ignore: prefer_initializing_formals
        _retriever = retriever;

  final RocDatabase _db;
  final RocMemoryRetriever _retriever;

  // Tracks first-time proper-noun corrections before automatic 2nd-hit promotion
  final Map<String, int> _observedProperNounEdits = <String, int>{};

  Future<List<VocabularyLearningSuggestion>> observeUserEdit({
    required String originalPolishedText,
    required String userEditedText,
    PrivacyDecision privacy = PrivacyDecision.standardAllowed,
    bool userConfirmedImmediately = false,
  }) async {
    if (!privacy.allowMemoryLearning) {
      return const <VocabularyLearningSuggestion>[];
    }

    final origTokens = _extractWordTokens(originalPolishedText);
    final editTokens = _extractWordTokens(userEditedText);
    if (origTokens.isEmpty || editTokens.isEmpty) {
      return const <VocabularyLearningSuggestion>[];
    }

    final suggestions = <VocabularyLearningSuggestion>[];

    // Align common prefix and suffix tokens to isolate the localized edit span
    var prefix = 0;
    while (prefix < origTokens.length &&
        prefix < editTokens.length &&
        origTokens[prefix] == editTokens[prefix]) {
      prefix++;
    }

    var origEnd = origTokens.length - 1;
    var editEnd = editTokens.length - 1;
    while (origEnd >= prefix &&
        editEnd >= prefix &&
        origTokens[origEnd] == editTokens[editEnd]) {
      origEnd--;
      editEnd--;
    }

    if (origEnd < prefix || editEnd < prefix) {
      return const <VocabularyLearningSuggestion>[];
    }

    final replacedSpanTokens = origTokens.sublist(prefix, origEnd + 1);
    final newSpanTokens = editTokens.sublist(prefix, editEnd + 1);

    // Focus on compact proper-noun corrections (1 to 3 words, capitalized by user)
    if (replacedSpanTokens.length <= 3 &&
        newSpanTokens.length <= 3 &&
        _looksLikeProperNoun(newSpanTokens)) {
      final spokenCue = replacedSpanTokens.join(' ').toLowerCase();
      final canonical = newSpanTokens.join(' ');

      if (spokenCue != canonical.toLowerCase() &&
          PhoneticEncoder.phoneticSimilarity(spokenCue, canonical) >= 0.42) {
        final key = '$spokenCue=>${canonical.toLowerCase()}';
        final count = (_observedProperNounEdits[key] ?? 0) + 1;
        _observedProperNounEdits[key] = count;

        final shouldPersist = userConfirmedImmediately || count >= 2;
        if (shouldPersist) {
          await _db.upsertVocabularyTerm(
            canonicalTerm: canonical,
            category: VocabCategory.custom,
            phoneticCues: <String>[spokenCue],
            privacy: privacy,
          );
          await _retriever.refreshIndex();
        }

        suggestions.add(
          VocabularyLearningSuggestion(
            canonicalTerm: canonical,
            spokenMishearingCue: spokenCue,
            occurrenceCount: count,
            autoSavedToDatabase: shouldPersist,
          ),
        );
      }
    }

    return suggestions;
  }

  Future<void> confirmSuggestion(
    VocabularyLearningSuggestion suggestion, {
    VocabCategory category = VocabCategory.custom,
    PrivacyDecision privacy = PrivacyDecision.standardAllowed,
  }) async {
    if (!privacy.allowMemoryLearning) return;
    await _db.upsertVocabularyTerm(
      canonicalTerm: suggestion.canonicalTerm,
      category: category,
      phoneticCues: <String>[suggestion.spokenMishearingCue],
      privacy: privacy,
    );
    await _retriever.refreshIndex();
  }

  static List<String> _extractWordTokens(String text) {
    return RegExp(r"[A-Za-z0-9']+")
        .allMatches(text)
        .map((m) => m.group(0)!)
        .toList();
  }

  static bool _looksLikeProperNoun(List<String> tokens) {
    if (tokens.isEmpty) return false;
    return tokens.any((tok) {
      if (tok.length < 2) return false;
      final first = tok.codeUnitAt(0);
      return first >= 65 && first <= 90; // Uppercase A-Z
    });
  }
}
