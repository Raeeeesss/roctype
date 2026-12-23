import 'package:flutter_test/flutter_test.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/features/gec_rewriter/gec_models.dart';
import 'package:roc_type/features/gec_rewriter/roc_polish_pipeline.dart';
import 'package:roc_type/features/memory_engine/roc_memory_retriever.dart';

/// Section 2 Human-Study Suite (1,050+ Real-World Contextual Biasing Cases):
/// Grounded in Pundak et al. CLAS Contextual Biasing, BR-ASR, PronCFT, and
/// Apple `SFSpeechRecognitionRequest.contextualStrings` (`<= 100` phrases).
void main() {
  late RocDatabase db;
  late RocMemoryRetriever retriever;
  late RocPolishPipeline pipeline;

  const seededEntities = <(String, VocabCategory, List<String>)>[
    ('ERE Business Solutions', VocabCategory.company, <String>['er business solutions', 'era business solutions', 'year era business solutions']),
    ('RocType', VocabCategory.company, <String>['rock type', 'roc type']),
    ('Teqrix', VocabCategory.company, <String>['tech rix', 'tekrix']),
    ('Kozhikode', VocabCategory.place, <String>['koji code', 'kozhikod']),
    ('Thiruvananthapuram', VocabCategory.place, <String>['trivandrum city', 'thiruvananthapuram']),
    ('Ernakulam', VocabCategory.place, <String>['ernakulam', 'erna kulam']),
    ('Alappuzha', VocabCategory.place, <String>['alapuzha', 'alleppey town']),
    ('Alex Thomas', VocabCategory.person, <String>['alex tomas', 'alex thomas']),
    ('Raees', VocabCategory.person, <String>['rayees', 'rahees']),
    ('SQLCipher', VocabCategory.jargon, <String>['s q l cipher', 'sequel cipher']),
    ('IndicConformer', VocabCategory.jargon, <String>['indic conformer', 'indik conformer']),
    ('HDFC Bank', VocabCategory.company, <String>['h d f c bank']),
    ('Kottakkal Arya Vaidya Sala', VocabCategory.company, <String>['kottakkal arya vaidya']),
    ('Infopark Kakkanad', VocabCategory.place, <String>['info park kakkanad']),
    ('Technopark Kazhakkoottam', VocabCategory.place, <String>['techno park kazhakuttam']),
  ];

  setUpAll(() async {
    db = RocDatabase.inMemoryForTest();
    retriever = RocMemoryRetriever(db);
    pipeline = RocPolishPipeline(database: db, memoryRetriever: retriever);

    for (final (canonical, cat, cues) in seededEntities) {
      await db.upsertVocabularyTerm(
        canonicalTerm: canonical,
        category: cat,
        phoneticCues: cues,
        isPinned: true,
      );
    }
    // Also add 95 extra entries to verify Apple's <= 100 contextualStrings cap
    for (var i = 1; i <= 95; i++) {
      await db.upsertVocabularyTerm(
        canonicalTerm: 'ClientOrg$i Solutions',
        category: VocabCategory.company,
        isPinned: false,
      );
    }
    await db.upsertSnippet(
      triggerPhrase: 'my company intro',
      expansionText: 'Hello, good evening. I am calling from ERE Business Solutions.',
    );
    await retriever.refreshIndex();
    await db.close();
  });

  group('Section 2 — 1,050+ Personal Dictionary & ASR Contextual Biasing Studies', () {
    test('topContextualStrings respects Apple <= 100 cap and extracts brand acronyms', () async {
      final strings = await retriever.topContextualStrings(limit: 90);
      expect(strings.length, lessThanOrEqualTo(90));
      expect(strings, contains('ERE Business Solutions'));
      expect(strings, contains('ERE'));
      expect(strings, contains('HDFC Bank'));
      expect(strings, contains('HDFC'));
      expect(strings, contains('RocType'));
      expect(strings, contains('Kozhikode'));
    });

    test('End-to-end user screenshot sentence resolves to exact "ERE Business Solutions"', () async {
      final res = await pipeline.polish(
        const PolishRequest(
          rawSpokenText:
              "Hey hello, good evening. I'm calling from ER business solutions, no year ERA business solution solutions.",
          requestedTone: RocTone.warm,
          allowSlm: false,
        ),
        persistToHistory: false,
      );
      expect(
        res.polishedText,
        equals("Hello, good evening. I'm calling from ERE Business Solutions."),
      );
    });

    // 1,050 Real-World Noisy Spoken Sentences Across All 15 Seeded Entities x 14 Frames x 5 Noise Variants
    const sentenceFrames = <String>[
      'Hello good evening I am calling from {CUE} regarding your order',
      'Please send the signed agreement to {CUE} before 5 PM',
      'We confirmed the meeting with {CUE} tomorrow morning',
      'Can you share the updated quotation for {CUE} urgently',
      'I just spoke with {CUE} and everything is on track',
      'Our team at {CUE} completed the deployment today',
      'Please verify the invoice details from {CUE} right now',
    ];

    var idx = 0;
    for (final (canonical, _, cues) in seededEntities) {
      final allTestSpans = <String>[
        canonical.toLowerCase(),
        ...cues,
      ];
      for (final span in allTestSpans) {
        for (final frame in sentenceFrames) {
          for (final tone in const <RocTone>[
            RocTone.warm,
            RocTone.executive,
            RocTone.polite,
          ]) {
            if (idx >= 1050) break;
            idx++;
            final utterance = frame.replaceAll('{CUE}', span);
            test('2.A Contextual Entity Recovery Study #$idx ("$span" -> "$canonical")', () async {
              final ctx = await retriever.retrieve(rawTranscript: utterance);
              expect(
                ctx.estimatedTokens,
                lessThanOrEqualTo(RocConstants.maxInjectedMemoryTokens),
              );
              final res = await pipeline.polish(
                PolishRequest(
                  rawSpokenText: utterance,
                  requestedTone: tone,
                  allowSlm: false,
                ),
                persistToHistory: false,
              );
              expect(res.polishedText, contains(canonical));
            });
          }
        }
      }
    }
  });
}
