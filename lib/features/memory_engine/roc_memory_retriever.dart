import 'dart:math';

import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/features/memory_engine/memory_models.dart';
import 'package:roc_type/features/memory_engine/phonetic_encoder.dart';

final class _IndexedVocab {
  _IndexedVocab({
    required this.entry,
    required this.canonicalLower,
    required this.cuesLower,
    required this.skeletons,
    required this.tokens,
  });

  final MemoryVocabularyEntry entry;
  final String canonicalLower;
  final List<String> cuesLower;
  final Set<String> skeletons;
  final Set<String> tokens;
}

/// 4-Layer Contextual Biasing Retriever (`< 12 ms` over 5,000+ entries,
/// bounded strictly to `<= 350` prompt tokens).
final class RocMemoryRetriever {
  RocMemoryRetriever(this._db);

  final RocDatabase _db;

  bool _indexReady = false;
  final List<_IndexedVocab> _vocabItems = <_IndexedVocab>[];
  final Map<String, List<_IndexedVocab>> _exactCueIndex =
      <String, List<_IndexedVocab>>{};
  final Map<String, List<_IndexedVocab>> _skeletonIndex =
      <String, List<_IndexedVocab>>{};
  final Map<String, List<_IndexedVocab>> _prefix2Index =
      <String, List<_IndexedVocab>>{};
  final Map<String, int> _docFreq = <String, int>{};

  List<MemorySnippetEntry> _snippets = const <MemorySnippetEntry>[];
  List<MemoryCorrectionPatternEntry> _patterns =
      const <MemoryCorrectionPatternEntry>[];
  final Map<String, MemoryAppStyleEntry> _appStyles =
      <String, MemoryAppStyleEntry>{};

  static const Set<String> _commonEnglishShield = <String>{
    'a', 'an', 'and', 'are', 'as', 'at', 'be', 'because', 'bro', 'but', 'by',
    'can', 'come', 'coming', 'confirm', 'day', 'do', 'for', 'from', 'get',
    'give', 'go', 'going', 'good', 'half', 'have', 'he', 'help', 'hi', 'high',
    'him', 'his', 'hour', 'i', 'if', 'in', 'is', 'it', 'its', 'just', 'know',
    'late', 'leave', 'like', 'little', 'make', 'me', 'means', 'meeting',
    'morning', 'much', 'my', 'need', 'night', 'no', 'not', 'now', 'of',
    'office', 'ok', 'okay', 'on', 'one', 'or', 'order', 'out', 'pending',
    'please', 'pm', 'am', 'postponed', 'price', 'send', 'she', 'sir', 'so',
    'some', 'sorry', 'take', 'tell', 'that', 'the', 'their', 'them', 'then',
    'there', 'they', 'this', 'time', 'to', 'today', 'tomorrow', 'too',
    'traffic', 'urgent', 'us', 'very', 'wait', 'want', 'we', 'what', 'when',
    'where', 'who', 'will', 'with', 'work', 'yesterday', 'you', 'your',
  };

  static const List<String> _snippetActionVerbs = <String>[
    'please put ',
    'please add ',
    'please insert ',
    'please include ',
    'please paste ',
    'please send ',
    'please share ',
    'please attach ',
    'put ',
    'add ',
    'insert ',
    'include ',
    'paste ',
    'send ',
    'share ',
    'attach ',
  ];

  /// Returns up to `limit` (<= 90) concise proper nouns & acronyms from the
  /// user's Personal Dictionary for native ASR contextual biasing
  /// (e.g. Apple `SFSpeechRecognitionRequest.contextualStrings`).
  Future<List<String>> topContextualStrings({int limit = 90}) async {
    if (!_indexReady) {
      await refreshIndex();
    }
    if (_vocabItems.isEmpty) return const <String>[];

    final sorted = List<_IndexedVocab>.of(_vocabItems)
      ..sort((a, b) {
        final pinCmp = b.entry.isPinned.compareTo(a.entry.isPinned);
        if (pinCmp != 0) return pinCmp;
        return b.entry.usageCount.compareTo(a.entry.usageCount);
      });

    final out = <String>[];
    final seen = <String>{};
    for (final item in sorted) {
      final term = item.entry.canonicalTerm.trim();
      if (term.isEmpty) continue;
      final wordCount = term.split(RegExp(r'\s+')).length;
      if (wordCount <= 4 && seen.add(term.toLowerCase())) {
        out.add(term);
        if (out.length >= limit) break;
      }
      // If the term starts with an uppercase acronym ("ERE Business Solutions"),
      // also include the standalone acronym ("ERE") for sharper ASR beam boosting.
      final firstToken = term.split(RegExp(r'\s+')).first;
      if (firstToken.length >= 2 &&
          firstToken.length <= 6 &&
          firstToken == firstToken.toUpperCase() &&
          RegExp(r'^[A-Z0-9]+$').hasMatch(firstToken) &&
          seen.add(firstToken.toLowerCase())) {
        out.add(firstToken);
        if (out.length >= limit) break;
      }
    }
    return out;
  }

  /// Rebuilds the hot in-memory phonetic + BM25 index from SQLCipher tables.
  Future<void> refreshIndex() async {
    final vocabRows = await _db.getAllVocabulary();
    final snippetRows = await _db.getAllSnippets();
    final patternRows = await _db.getActiveCorrectionPatterns();
    final styleRows = await _db.select(_db.memoryAppStyles).get();

    _vocabItems.clear();
    _exactCueIndex.clear();
    _skeletonIndex.clear();
    _prefix2Index.clear();
    _docFreq.clear();

    for (final row in vocabRows) {
      final canonicalLower = row.canonicalTerm.trim().toLowerCase();
      final cues = RocDatabase.decodePhoneticCues(row.phoneticCuesJson)
          .map((c) => c.toLowerCase())
          .toList();

      final skeletons = <String>{
        row.metaphoneKey,
        ...PhoneticEncoder.encodeVariants(canonicalLower),
        for (final cue in cues) ...PhoneticEncoder.encodeVariants(cue),
      }..removeWhere((k) => k.isEmpty);

      final tokens = <String>{
        ..._tokenize(canonicalLower),
        for (final cue in cues) ..._tokenize(cue),
      };

      final indexed = _IndexedVocab(
        entry: row,
        canonicalLower: canonicalLower,
        cuesLower: cues,
        skeletons: skeletons,
        tokens: tokens,
      );
      _vocabItems.add(indexed);

      // Exact lookup for canonical + phonetic cues
      (_exactCueIndex[canonicalLower] ??= <_IndexedVocab>[]).add(indexed);
      for (final cue in cues) {
        (_exactCueIndex[cue] ??= <_IndexedVocab>[]).add(indexed);
      }

      // Phonetic skeleton & 2-char prefix buckets
      for (final sk in skeletons) {
        (_skeletonIndex[sk] ??= <_IndexedVocab>[]).add(indexed);
        final prefix = sk.length >= 2 ? sk.substring(0, 2) : sk;
        (_prefix2Index[prefix] ??= <_IndexedVocab>[]).add(indexed);
      }

      for (final tok in tokens) {
        _docFreq[tok] = (_docFreq[tok] ?? 0) + 1;
      }
    }

    _snippets = snippetRows;
    _patterns = patternRows;
    _appStyles
      ..clear()
      ..addEntries(
        styleRows.map((s) => MapEntry<String, MemoryAppStyleEntry>(s.hostPackageId, s)),
      );

    _indexReady = true;
  }

  /// Retrieves top contextual memory across all 4 layers in `< 12 ms` and
  /// packs strictly within `maxTokens` (`<= 350`).
  Future<MemoryContext> retrieve({
    required String rawTranscript,
    String? hostAppPackage,
    int maxTokens = RocConstants.maxInjectedMemoryTokens,
    int maxVocabMatches = 10,
  }) async {
    if (!_indexReady) {
      await refreshIndex();
    }

    final stopwatch = Stopwatch()..start();
    final trimmed = rawTranscript.trim();
    if (trimmed.isEmpty) {
      final style = _resolveAppStyle(hostAppPackage);
      stopwatch.stop();
      final emptyCtx = MemoryContext(
        appStyle: style,
        retrievalLatencyMicros: stopwatch.elapsedMicroseconds,
      );
      return emptyCtx.copyWith(
        estimatedTokens:
            MemoryContext.estimateTokenCount(emptyCtx.toPromptBlock()),
      );
    }

    // 1. Layer 3: App Style Profile
    final appStyle = _resolveAppStyle(hostAppPackage);

    // 2. Layer 4: Triggered Voice Snippets
    final triggeredSnippets = _matchSnippets(trimmed);

    // 3. Layer 1: Phonetic + BM25 Vocabulary Retrieval across 1..3-gram spans
    final vocabMatches = _matchVocabulary(trimmed, maxVocabMatches: maxVocabMatches);

    // 4. Layer 2: User's Recurring L2 Correction Patterns present in transcript
    final lowerTranscript = trimmed.toLowerCase();
    final matchedPatterns = <LearnedPatternRule>[];
    for (final p in _patterns) {
      if (lowerTranscript.contains(p.spokenPattern)) {
        matchedPatterns.add(
          LearnedPatternRule(
            spokenPattern: p.spokenPattern,
            preferredReplacement: p.preferredReplacement,
            confidence: p.confidence,
          ),
        );
        if (matchedPatterns.length >= 6) break;
      }
    }

    // 5. Enforce Strict <= 350 Token Budget Packing
    final packed = _packWithinBudget(
      appStyle: appStyle,
      snippets: triggeredSnippets,
      vocab: vocabMatches,
      patterns: matchedPatterns,
      maxTokens: maxTokens,
      elapsedMicros: stopwatch.elapsedMicroseconds,
    );
    stopwatch.stop();
    return packed.copyWith(
      retrievalLatencyMicros: stopwatch.elapsedMicroseconds,
    );
  }

  /// Deterministically applies high-confidence proper-noun phonetic substitutions,
  /// voice snippets, and user L2 correction patterns to a transcript string.
  String applyDeterministicBiasing(
    String text,
    MemoryContext context,
  ) {
    if (text.isEmpty || !context.hasAnyBiasing) return text;
    var output = text;

    // 1. Expand voice snippet triggers (e.g., "put my office address" -> expansion)
    for (final snippet in context.triggeredSnippets) {
      final escapedSpan = RegExp.escape(snippet.matchedSpokenSpan);
      output = output.replaceAll(
        RegExp(escapedSpan, caseSensitive: false),
        snippet.expansionText,
      );
    }

    // 2. Apply Layer-2 recurring phrase corrections
    for (final rule in context.patternRules) {
      if (rule.confidence >= 0.75) {
        final escaped = RegExp.escape(rule.spokenPattern);
        output = output.replaceAll(
          RegExp('\\b$escaped\\b', caseSensitive: false),
          rule.preferredReplacement,
        );
      }
    }

    // 3. Apply Layer-1 proper-noun biasing (longest matched spans first)
    final sortedVocab = List<MatchedVocabularyCue>.of(context.vocabularyMatches)
      ..sort(
        (a, b) => b.matchedSpokenSpan.length.compareTo(a.matchedSpokenSpan.length),
      );

    for (final match in sortedVocab) {
      if (match.isExactCueMatch || match.score >= 0.80) {
        final escaped = RegExp.escape(match.matchedSpokenSpan);
        output = output.replaceAll(
          RegExp('\\b$escaped\\b', caseSensitive: false),
          match.canonicalTerm,
        );
      }
    }

    return output;
  }

  AppStyleProfile? _resolveAppStyle(String? hostPackageId) {
    final row = (hostPackageId != null && _appStyles.containsKey(hostPackageId))
        ? _appStyles[hostPackageId]
        : _appStyles['DEFAULT'];
    if (row == null) return null;
    return AppStyleProfile(
      hostPackageId: row.hostPackageId,
      displayAppName: row.displayAppName,
      preferredTone: RocTone.fromDb(row.preferredTone),
      englishVariant: EnglishVariant.fromDb(row.englishVariant),
      customStyleNote: row.customStyleNote,
    );
  }

  List<TriggeredSnippet> _matchSnippets(String rawTranscript) {
    if (_snippets.isEmpty) return const <TriggeredSnippet>[];
    final lower = rawTranscript.toLowerCase();
    final hits = <TriggeredSnippet>[];

    for (final s in _snippets) {
      final trigger = s.triggerPhrase.toLowerCase().trim();
      if (trigger.isEmpty) continue;

      if (lower.contains(trigger)) {
        // Check if preceded by an action verb like "put my office address" or "add my scheduling link"
        var matchedSpan = trigger;
        for (final verb in _snippetActionVerbs) {
          final withVerb = '$verb$trigger';
          if (lower.contains(withVerb)) {
            matchedSpan = withVerb;
            break;
          }
        }
        hits.add(
          TriggeredSnippet(
            id: s.id,
            triggerPhrase: s.triggerPhrase,
            matchedSpokenSpan: matchedSpan,
            expansionText: s.expansionText,
          ),
        );
      }
    }
    return hits;
  }

  List<MatchedVocabularyCue> _matchVocabulary(
    String rawTranscript, {
    required int maxVocabMatches,
  }) {
    if (_vocabItems.isEmpty) return const <MatchedVocabularyCue>[];

    final wordMatches = RegExp(r"[A-Za-z0-9']+").allMatches(rawTranscript).toList();
    if (wordMatches.isEmpty) return const <MatchedVocabularyCue>[];

    final words = wordMatches.map((m) => m.group(0)!).toList();
    final lowerWords = words.map((w) => w.toLowerCase()).toList();

    final bestById = <String, MatchedVocabularyCue>{};
    final totalDocs = max(1, _vocabItems.length);

    // Slide n-grams from length 5 down to 1 so multi-word & spelled-acronym spans ("s q l cipher", "alex tomas") win
    for (var n = min(5, words.length); n >= 1; n--) {
      for (var i = 0; i <= words.length - n; i++) {
        final spanOriginal = words.sublist(i, i + n).join(' ');
        final spanLower = lowerWords.sublist(i, i + n).join(' ');

        // 1. Check O(1) exact cue / canonical table first
        final exactCandidates = _exactCueIndex[spanLower];
        if (exactCandidates != null) {
          for (final cand in exactCandidates) {
            final boost = (cand.entry.isPinned == 1 ? 0.15 : 0.0) +
                (0.03 * log(1 + cand.entry.usageCount));
            final score = (1.0 + boost).clamp(0.0, 1.5);
            final existing = bestById[cand.entry.id];
            if (existing == null ||
                spanOriginal.length > existing.matchedSpokenSpan.length ||
                score > existing.score) {
              bestById[cand.entry.id] = MatchedVocabularyCue(
                id: cand.entry.id,
                canonicalTerm: cand.entry.canonicalTerm,
                matchedSpokenSpan: spanOriginal,
                category: VocabCategory.fromDb(cand.entry.category),
                score: score,
                isExactCueMatch: true,
              );
            }
          }
          continue;
        }

        // Guard single common English stopwords against fuzzy phonetic false positives
        if (n == 1 &&
            (spanLower.length < 4 || _commonEnglishShield.contains(spanLower))) {
          continue;
        }
        if (n > 1 &&
            lowerWords
                .sublist(i, i + n)
                .every((w) => _commonEnglishShield.contains(w))) {
          continue;
        }

        // 2. Phonetic skeleton & 2-char prefix bucket lookup (sub-millisecond on 5,000+ entries)
        final variants = PhoneticEncoder.encodeVariants(spanLower);
        final candidatePool = <_IndexedVocab>{};
        for (final sk in variants) {
          if (sk.length < 3) continue;
          final direct = _skeletonIndex[sk];
          if (direct != null) candidatePool.addAll(direct);
          if (candidatePool.length < 24) {
            final pref = sk.substring(0, 2);
            final bucket = _prefix2Index[pref];
            if (bucket != null && bucket.length <= 120) {
              candidatePool.addAll(bucket);
            }
          }
        }

        if (candidatePool.isEmpty) continue;

        final spanTokens = _tokenize(spanLower);
        for (final cand in candidatePool) {
          var bestPhonetic =
              PhoneticEncoder.phoneticSimilarity(spanLower, cand.canonicalLower);
          for (final cue in cand.cuesLower) {
            final cueSim = PhoneticEncoder.phoneticSimilarity(spanLower, cue);
            if (cueSim > bestPhonetic) bestPhonetic = cueSim;
          }

          if (bestPhonetic < 0.78) continue;

          // Lightweight BM25 token overlap bonus
          var bm25 = 0.0;
          for (final tok in spanTokens) {
            if (cand.tokens.contains(tok)) {
              final df = _docFreq[tok] ?? 1;
              final idf = log(1.0 + (totalDocs - df + 0.5) / (df + 0.5));
              bm25 += idf;
            }
          }
          final normBm25 = (bm25 / 6.0).clamp(0.0, 1.0);
          final popularity = (0.04 * log(1 + cand.entry.usageCount)).clamp(0.0, 0.15);
          final pinBoost = cand.entry.isPinned == 1 ? 0.10 : 0.0;

          final totalScore =
              (0.75 * bestPhonetic) + (0.15 * normBm25) + popularity + pinBoost;

          if (totalScore >= 0.64) {
            final prev = bestById[cand.entry.id];
            final candWords = cand.canonicalLower.split(RegExp(r'\s+'));
            final spanWords = spanLower.split(RegExp(r'\s+'));
            final sharesTrailingAnchor = candWords.length >= 2 &&
                spanWords.length >= candWords.length &&
                spanWords.last == candWords.last;
            final preferLongerAnchoredSpan = prev != null &&
                sharesTrailingAnchor &&
                spanOriginal.length > prev.matchedSpokenSpan.length &&
                totalScore >= 0.82;

            if (prev == null ||
                totalScore > prev.score ||
                preferLongerAnchoredSpan) {
              bestById[cand.entry.id] = MatchedVocabularyCue(
                id: cand.entry.id,
                canonicalTerm: cand.entry.canonicalTerm,
                matchedSpokenSpan: spanOriginal,
                category: VocabCategory.fromDb(cand.entry.category),
                score: preferLongerAnchoredSpan
                    ? max(totalScore, prev.score)
                    : totalScore,
                isExactCueMatch: bestPhonetic >= 0.99,
              );
            }
          }
        }
      }
    }

    final ranked = bestById.values.toList()
      ..sort((a, b) => b.score.compareTo(a.score));
    if (ranked.length <= maxVocabMatches) return ranked;
    return ranked.sublist(0, maxVocabMatches);
  }

  MemoryContext _packWithinBudget({
    required AppStyleProfile? appStyle,
    required List<TriggeredSnippet> snippets,
    required List<MatchedVocabularyCue> vocab,
    required List<LearnedPatternRule> patterns,
    required int maxTokens,
    required int elapsedMicros,
  }) {
    final keptSnippets = <TriggeredSnippet>[];
    final keptVocab = <MatchedVocabularyCue>[];
    final keptPatterns = <LearnedPatternRule>[];

    MemoryContext buildCandidate() => MemoryContext(
          appStyle: appStyle,
          triggeredSnippets: List<TriggeredSnippet>.unmodifiable(keptSnippets),
          vocabularyMatches: List<MatchedVocabularyCue>.unmodifiable(keptVocab),
          patternRules: List<LearnedPatternRule>.unmodifiable(keptPatterns),
          retrievalLatencyMicros: elapsedMicros,
        );

    for (final s in snippets) {
      keptSnippets.add(s);
      if (MemoryContext.estimateTokenCount(buildCandidate().toPromptBlock()) >
          maxTokens) {
        keptSnippets.removeLast();
        break;
      }
    }

    for (final v in vocab) {
      keptVocab.add(v);
      if (MemoryContext.estimateTokenCount(buildCandidate().toPromptBlock()) >
          maxTokens) {
        keptVocab.removeLast();
        break;
      }
    }

    for (final r in patterns) {
      keptPatterns.add(r);
      if (MemoryContext.estimateTokenCount(buildCandidate().toPromptBlock()) >
          maxTokens) {
        keptPatterns.removeLast();
        break;
      }
    }

    final packed = buildCandidate();
    final tokens = MemoryContext.estimateTokenCount(packed.toPromptBlock());
    if (tokens > maxTokens) {
      return MemoryContext(
        retrievalLatencyMicros: elapsedMicros,
        estimatedTokens: 0,
      );
    }
    return packed.copyWith(estimatedTokens: tokens);
  }

  static Set<String> _tokenize(String text) {
    return text
        .split(RegExp(r'[^a-z0-9]+'))
        .where((s) => s.length >= 2)
        .toSet();
  }
}
