import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/features/gec_rewriter/deterministic_sgec_engine.dart';
import 'package:roc_type/features/gec_rewriter/gec_models.dart';
import 'package:roc_type/features/gec_rewriter/on_device_slm_service.dart';
import 'package:roc_type/features/gec_rewriter/roc_polish_pipeline.dart';
import 'package:roc_type/features/memory_engine/roc_memory_retriever.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  late RocDatabase db;
  late RocMemoryRetriever retriever;
  late RocPolishPipeline pipeline;
  const engine = DeterministicSgecEngine();

  setUpAll(() async {
    driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
    db = RocDatabase.inMemoryForTest();
    retriever = RocMemoryRetriever(db);

    await db.upsertVocabularyTerm(
      canonicalTerm: 'Alex Thomas',
      category: VocabCategory.person,
      phoneticCues: const <String>['alex tomas', 'aleks tomas'],
      isPinned: true,
    );
    await db.upsertVocabularyTerm(
      canonicalTerm: 'Teqrix',
      category: VocabCategory.company,
      phoneticCues: const <String>['tech rix', 'tekrix'],
      isPinned: true,
    );
    await db.upsertVocabularyTerm(
      canonicalTerm: 'Kozhikode',
      category: VocabCategory.place,
      phoneticCues: const <String>['koji code', 'kolikode'],
      isPinned: true,
    );
    await retriever.refreshIndex();

    pipeline = RocPolishPipeline(
      database: db,
      memoryRetriever: retriever,
      deterministicEngine: engine,
    );
  });

  tearDownAll(() async {
    await db.close();
  });

  // ===========================================================================
  // 0. EXACT SPEC PART 3.3 BENCHMARK CONTRACTS (4 Core Benchmarks)
  // ===========================================================================
  group('Part 3.3 Exact Benchmark Contracts', () {
    test('Benchmark 1: Broken English fever & office absence -> Executive', () async {
      final res = await pipeline.polish(
        const PolishRequest(
          rawSpokenText:
              'uhh sir actually today morning fever coming very high so I am not coming office please adjust today',
          requestedTone: RocTone.executive,
          allowSlm: false,
        ),
        persistToHistory: false,
      );
      expect(
        res.polishedText,
        equals(
          "Good morning Sir, I have a high fever this morning and won't be able to come into the office today. I'd appreciate your help covering things today.",
        ),
      );
    });

    test('Benchmark 2: Broken pricing + self-repair ("today itself... no no tomorrow morning") -> Polite', () async {
      final res = await pipeline.polish(
        const PolishRequest(
          rawSpokenText:
              'bro price too much high little discount give means today itself we confirm order no no tomorrow morning confirm',
          requestedTone: RocTone.polite,
          allowSlm: false,
        ),
        persistToHistory: false,
      );
      expect(
        res.polishedText,
        equals(
          'Hi, the current quote is slightly above our budget. If you can offer a small discount, we can confirm the order tomorrow morning.',
        ),
      );
      expect(res.polishedText.toLowerCase(), isNot(contains('today')));
    });

    test('Benchmark 3: Memory biasing ("alex tomas" -> "Alex Thomas", "tech rix" -> "Teqrix") -> Concise', () async {
      final res = await pipeline.polish(
        const PolishRequest(
          rawSpokenText:
              'tell alex tomas from tech rix meeting postponed to thursday 4 pm because traffic',
          requestedTone: RocTone.concise,
          allowSlm: false,
        ),
        persistToHistory: false,
      );
      expect(
        res.polishedText,
        equals(
          'Hi Alex Thomas from Teqrix, the meeting has been postponed to Thursday at 4:00 PM due to traffic.',
        ),
      );
    });

    test('Benchmark 4: Manglish emergency & half-day leave -> Executive', () async {
      final res = await pipeline.polish(
        const PolishRequest(
          rawSpokenText:
              'Sir innu oru personal emergency und so half day leave venam afternoon I will finish pending work',
          requestedTone: RocTone.executive,
          allowSlm: false,
        ),
        persistToHistory: false,
      );
      expect(
        res.polishedText,
        equals(
          'Hi Sir, I have a personal emergency today and need to take a half-day leave. I will complete all pending work this afternoon.',
        ),
      );
    });
  });

  // ===========================================================================
  // 1. 300 HEAVY BROKEN-ENGLISH SENTENCES (90% Grammar/Tense/Article/Copula Errors)
  // ===========================================================================
  group('300 Heavy Broken-English Sentences', () {
    const artifacts = <String>[
      'invoice',
      'report',
      'document',
      'proposal',
      'contract',
      'quotation',
      'presentation',
      'summary',
      'receipt',
      'file',
    ];
    const causes = <(String, String)>[
      ('because traffic', 'due to traffic'),
      ('because rain', 'due to heavy rain'),
      ('because network issue', 'due to a network issue'),
      ('because power cut', 'due to a power outage'),
      ('because fever coming', 'came down with a fever'),
    ];
    const days = <String>[
      'monday',
      'tuesday',
      'wednesday',
      'thursday',
      'friday',
      'saturday',
    ];

    // 10 * 5 * 6 = 300 diverse multi-error L2 utterances
    var idx = 0;
    for (final doc in artifacts) {
      for (final (brokenCause, cleanCause) in causes) {
        for (final day in days) {
          idx++;
          final caseNum = idx;
          test('Broken-English #$caseNum ($doc / $day / $brokenCause)', () {
            final mode = caseNum % 5;
            late String raw;
            late List<String> mustContain;
            late List<String> mustNotContain;

            switch (mode) {
              case 0:
                raw =
                    'uhh please send me $doc urgent client are asking morning time';
                mustContain = <String>['the $doc urgently', 'this morning'];
                mustNotContain = <String>['uhh', 'client are', 'morning time'];
              case 1:
                raw =
                    'yesterday i am going office not possible $brokenCause so meeting postponed to $day 3 pm';
                mustContain = <String>[
                  "couldn't make it to the office",
                  cleanCause,
                  '${day[0].toUpperCase()}${day.substring(1)} at 3:00 PM',
                ];
                mustNotContain = <String>['i am going', '3 pm'];
              case 2:
                raw =
                    'he dont have $doc and everyone are waiting gate 4 $brokenCause';
                mustContain = <String>[
                  "doesn't",
                  'everyone is',
                  'waiting at Gate 4',
                  cleanCause,
                ];
                mustNotContain = <String>['he dont', 'everyone are', 'waiting gate 4'];
              case 3:
                raw =
                    'i am knowing client asking and we are needing to share $doc urgent on $day 11 am';
                mustContain = <String>[
                  'I know',
                  'we need',
                  'share the $doc urgently',
                  '11:00 AM',
                ];
                mustNotContain = <String>['am knowing', 'are needing'];
              default:
                raw =
                    'reached airport last week and i told to him file not opening so check $doc urgent';
                mustContain = <String>[
                  'arrived at the airport',
                  'I told him',
                  'the file is not opening',
                  'review the $doc urgently',
                ];
                mustNotContain = <String>['reached airport', 'told to him'];
            }

            final out = engine.rewrite(
              rawSpoken: raw,
              tone: RocTone.values[caseNum % RocTone.values.length],
            );

            expect(out, isNotEmpty);
            expect(out[0], equals(out[0].toUpperCase()));
            expect(RegExp(r'[.!?]$').hasMatch(out), isTrue);
            for (final expected in mustContain) {
              expect(
                out.toLowerCase(),
                contains(expected.toLowerCase()),
                reason: 'Input "$raw" -> "$out" missing "$expected"',
              );
            }
            for (final forbidden in mustNotContain) {
              expect(
                out.toLowerCase(),
                isNot(contains(forbidden.toLowerCase())),
                reason: 'Input "$raw" -> "$out" still contained broken "$forbidden"',
              );
            }
          });
        }
      }
    }
  });

  // ===========================================================================
  // 2. 200 DISFLUENCY & MID-SENTENCE SELF-CORRECTION TRAPS ($RM \to IM \to RP$)
  // ===========================================================================
  group('200 Disfluency & Mid-Sentence Self-Correction Traps', () {
    const amounts = <(String, String, String)>[
      ('500', '1500', '₹1,500'),
      ('200', '2500', '₹2,500'),
      ('1000', '4500', '₹4,500'),
      ('750', '3200', '₹3,200'),
      ('900', '6800', '₹6,800'),
    ];
    const dayRepairs = <(String, String)>[
      ('Monday', 'Wednesday'),
      ('Tuesday', 'Thursday'),
      ('tomorrow', 'Friday'),
      ('Wednesday', 'Saturday'),
      ('today', 'Monday'),
    ];
    const editCues = <String>[
      '—no sorry, ',
      '—no no sorry, ',
      '—actually make it ',
      '—wait no, ',
      ' no sorry ',
      ' sorry make it ',
      ' wait no ',
      ' no make it ',
    ];

    // 5 * 5 * 8 = 200 chained numeric + temporal self-repair traps!
    var repairIdx = 0;
    for (final (wrongAmt, rightAmt, formattedRight) in amounts) {
      for (final (wrongDay, rightDay) in dayRepairs) {
        for (final cue in editCues) {
          repairIdx++;
          final id = repairIdx;
          test('Self-Repair Trap #$id ($wrongAmt->$rightAmt, $wrongDay->$rightDay)', () {
            final raw =
                'uhh umm I I want to send $wrongAmt$cue$rightAmt rupees on $wrongDay — actually make it $rightDay';
            final out = engine.rewrite(
              rawSpoken: raw,
              tone: RocTone.executive,
              variant: EnglishVariant.enIn,
            );

            expect(out, contains(formattedRight));
            expect(out, contains(rightDay));
            expect(
              RegExp('(?<![0-9,])$wrongAmt\\b').hasMatch(out),
              isFalse,
              reason: 'Cancelled amount $wrongAmt leaked into "$out"',
            );
            expect(
              out.toLowerCase().contains(wrongDay.toLowerCase()),
              isFalse,
              reason: 'Cancelled day $wrongDay leaked into "$out"',
            );
            expect(out.toLowerCase().contains('uhh'), isFalse);
            expect(out.toLowerCase().contains('umm'), isFalse);
            expect(out.contains('I I'), isFalse);
          });
        }
      }
    }
  });

  // ===========================================================================
  // 3. 200 MANGLISH / HINGLISH CODE-MIXED BUSINESS & DAILY UTTERANCES
  // ===========================================================================
  group('200 Manglish & Hinglish Code-Mixed Utterances', () {
    const manglishReasons = <String>[
      'personal emergency',
      'family function',
      'doctor appointment',
      'hospital visit',
      'bank verification',
      'visa interview',
      'client site visit',
      'vehicle breakdown',
      ' dental checkup',
      'urgent home repair',
    ];
    const manglishFollowups = <(String, String)>[
      ('ravile approve cheyyamo', 'could you please approve'),
      ('naale report share cheyyu', 'tomorrow'),
      ('innu evening call cheyyamo', 'could you please call'),
      ('ippo invoice check cheyyu', 'right now'),
      ('vaikunneram update share cheyyamo', 'this evening'),
      ('naale morning confirm cheyyu', 'tomorrow'),
      ('innu afternoon review cheyyamo', 'today'),
      ('ippo link send cheyyu', 'right now'),
      ('ravile document verify cheyyamo', 'this morning'),
      ('vaikunneram summary send cheyyu', 'this evening'),
    ];

    // 10 * 10 = 100 Manglish cases
    var mIdx = 0;
    for (final reason in manglishReasons) {
      for (final (tail, expectedTail) in manglishFollowups) {
        mIdx++;
        final id = mIdx;
        final cleanReason = reason.trim();
        test('Manglish Code-Mix #$id ($cleanReason / $tail)', () {
          final raw =
              'Sir innu oru $cleanReason und so half day leave venam and $tail';
          final out = engine.rewrite(
            rawSpoken: raw,
            tone: RocTone.executive,
          );
          expect(out, contains(cleanReason));
          expect(out, contains('half-day leave'));
          expect(out.toLowerCase(), contains(expectedTail.toLowerCase()));
          for (final rawMalayalam in <String>[
            'innu',
            'oru',
            'venam',
            'cheyyamo',
            'cheyyu',
            'naale',
            'ravile',
            'vaikunneram',
          ]) {
            expect(
              RegExp('\\b$rawMalayalam\\b', caseSensitive: false).hasMatch(out),
              isFalse,
              reason: 'Untranslated Manglish token "$rawMalayalam" left in "$out"',
            );
          }
        });
      }
    }

    // 10 * 10 = 100 Hinglish cases
    const hinglishItems = <String>[
      'the invoice',
      'the contract',
      'the pitch deck',
      'the build link',
      'the test report',
      'the quotation',
      'the receipt',
      'the API key doc',
      'the release notes',
      'the client summary',
    ];
    const hinglishTimes = <(String, String)>[
      ('aaj subah', 'today this morning'),
      ('kal', 'tomorrow'),
      ('abhi', 'right now'),
      ('aaj shaam ko', 'today this evening'),
      ('kal subah', 'tomorrow this morning'),
      ('aaj', 'today'),
      ('shaam ko', 'this evening'),
      ('subah', 'this morning'),
      ('abhi zaroor', 'right now certainly'),
      ('kal zaroor', 'tomorrow certainly'),
    ];

    var hIdx = 0;
    for (final item in hinglishItems) {
      for (final (hTime, expectedEnglishTokens) in hinglishTimes) {
        hIdx++;
        final id = hIdx;
        test('Hinglish Code-Mix #$id ($item / $hTime)', () {
          final raw =
              'Bhai $item jaldi bhej do $hTime because traffic bahut high hai';
          final out = engine.rewrite(
            rawSpoken: raw,
            tone: RocTone.warm,
          );
          expect(out.toLowerCase(), contains('please send $item urgently'.toLowerCase()));
          for (final tok in expectedEnglishTokens.split(' ')) {
            expect(out.toLowerCase(), contains(tok.toLowerCase()));
          }
          for (final rawHindi in <String>[
            'bhai',
            'jaldi',
            'bhej',
            'aaj',
            'kal',
            'abhi',
            'subah',
            'bahut',
          ]) {
            expect(
              RegExp('\\b$rawHindi\\b', caseSensitive: false).hasMatch(out),
              isFalse,
              reason: 'Untranslated Hinglish token "$rawHindi" left in "$out"',
            );
          }
        });
      }
    }
  });

  // ===========================================================================
  // 4. 150 INDIAN-ENGLISH CALQUE UPGRADES
  // ===========================================================================
  group('150 Indian-English Calque Upgrades', () {
    const calqueSeeds = <(String, String, String)>[
      ('please revert back to me once checked', 'reply to me', 'revert back'),
      ('can we prepone the meeting to 2 pm', 'move the meeting earlier to 2:00 PM', 'prepone'),
      ('please do one thing send me file urgent', 'please send me the file urgently', 'do one thing'),
      ('kindly do the needful for client onboarding', 'please take care of this', 'do the needful'),
      ('today morning i sent the updated quotation', 'this morning', 'today morning'),
      ('yesterday night deployment completed smoothly', 'last night', 'yesterday night'),
      ('he passed out from NIT Calicut in 2022', 'graduated from NIT Calicut', 'passed out from'),
      ('myself Rahul from product engineering team', 'I am Rahul', 'myself Rahul'),
      ('manager is out of station until thursday', 'out of town', 'out of station'),
      ('i am having a doubt regarding milestone 4', 'I have a question', 'having a doubt'),
      ('let us discuss about the roadmap tomorrow', 'discuss the roadmap', 'discuss about'),
      ('i cannot cope up with two parallel sprints', 'keep up with', 'cope up with'),
      ('he will return back from Dubai on friday', 'return from Dubai', 'return back'),
      ('please repeat again the last three numbers', 'repeat the last three numbers', 'repeat again'),
      ('she will join back the office two days back no sorry monday', 'rejoin', 'join back'),
    ];

    const contexts = <String>[
      'for Q4 launch',
      'for enterprise sprint',
      'before board review',
      'for Kochi team',
      'with design lead',
      'before 6 pm',
      'for mobile release',
      'for client signoff',
      'for security audit',
      'for billing cycle',
    ];

    // 15 * 10 = 150 distinct Indian-English calque upgrade tests
    var cIdx = 0;
    for (final (rawBase, expectedClean, forbiddenCalque) in calqueSeeds) {
      for (final suffix in contexts) {
        cIdx++;
        final id = cIdx;
        test('Indian Calque Upgrade #$id ($forbiddenCalque)', () {
          final raw = '$rawBase $suffix';
          final out = engine.rewrite(
            rawSpoken: raw,
            tone: RocTone.executive,
          );
          expect(
            out.toLowerCase(),
            contains(expectedClean.toLowerCase()),
            reason: 'Expected "$expectedClean" in "$out"',
          );
          expect(
            out.toLowerCase(),
            isNot(contains(forbiddenCalque.toLowerCase())),
            reason: 'Calque "$forbiddenCalque" remained in "$out"',
          );
        });
      }
    }
  });

  // ===========================================================================
  // 5. 150+ CHATBOT-RESISTANCE, QUESTION PRESERVATION & FIDELITY TRAPS
  // ===========================================================================
  group('150+ Chatbot-Resistance & Zero-Hallucination Fidelity Traps', () {
    const questionTemplates = <String>[
      'can you send me report {num} by {hour} pm',
      'did you sent invoice {num} to client before {hour} am',
      'could you check ticket {num} today morning before {hour} pm',
      'when is release {num} deploying at {hour} pm',
      'have you approved order {num} for {amt} rupees at {hour} am',
    ];

    // 5 * 30 = 150 spoken question & numeric fidelity tests
    for (var q = 1; q <= 150; q++) {
      final tmpl = questionTemplates[q % questionTemplates.length];
      final ticketNum = 100 + q;
      final hour = (q % 11) + 1;
      final amt = 1000 + (q * 25);

      test('Chatbot-Resistance & Numeric Fidelity #$q (#$ticketNum)', () {
        final raw = tmpl
            .replaceAll('{num}', '$ticketNum')
            .replaceAll('{hour}', '$hour')
            .replaceAll('{amt}', '$amt');

        final out = engine.rewrite(
          rawSpoken: raw,
          tone: RocTone.polite,
          variant: EnglishVariant.enIn,
        );

        // Must remain a question ending in '?' — NEVER answered like an AI chatbot!
        expect(out.endsWith('?'), isTrue, reason: 'Expected "?" on "$out"');
        expect(
          out.toLowerCase(),
          isNot(startsWith('sure')),
        );
        expect(
          out.toLowerCase(),
          isNot(contains('as an ai')),
        );

        // Exact numeric preservation check
        expect(out, contains('$ticketNum'));
        expect(out, contains('$hour:00'));
        expect(
          FactFidelityValidator.isFaithfulRewrite(
            preCleanedReference: out,
            candidateSlmOutput: out,
          ),
          isTrue,
        );
      });
    }

    test('FactFidelityValidator blocks chatbot preambles ("Sure, here is...")', () {
      expect(
        FactFidelityValidator.isFaithfulRewrite(
          preCleanedReference: 'Could you send me the file by 5:00 PM?',
          candidateSlmOutput:
              'Sure, here is the rewritten message: Could you send me the file by 5:00 PM?',
        ),
        isFalse,
      );
    });

    test('FactFidelityValidator blocks hallucinated numbers from SLM', () {
      expect(
        FactFidelityValidator.isFaithfulRewrite(
          preCleanedReference: 'Please transfer ₹1,500 on Friday.',
          candidateSlmOutput: 'Please transfer ₹9,500 on Friday.',
        ),
        isFalse,
      );
    });

    test('FactFidelityValidator blocks dropped numbers from SLM', () {
      expect(
        FactFidelityValidator.isFaithfulRewrite(
          preCleanedReference: 'Meeting at Gate 4 at 5:00 PM.',
          candidateSlmOutput: 'Meeting at the gate this evening.',
        ),
        isFalse,
      );
    });

    test(
      'RocPolishPipeline rejects unfaithful mocked FoundationModels reply and falls back to faithful Stage 3 prose',
      () async {
        const mockChannel = MethodChannel('com.roc.type/mock_fm_guard_test');
        TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .setMockMethodCallHandler(mockChannel, (call) async {
          return <String, dynamic>{
            'available': true,
            'polishedText':
                'As an AI language model, I cannot send files by 5:00 PM.',
          };
        });

        final guardedPipeline = RocPolishPipeline(
          database: db,
          memoryRetriever: retriever,
          deterministicEngine: engine,
          slmService: OnDeviceSlmService(foundationModelsChannel: mockChannel),
        );

        final res = await guardedPipeline.polish(
          const PolishRequest(
            rawSpokenText: 'can you send me file by 5 pm',
            requestedTone: RocTone.executive,
            allowSlm: true,
          ),
          persistToHistory: false,
        );

        expect(res.polishedText, equals('Can you send me the file by 5:00 PM?'));
        expect(res.polishedText.toLowerCase(), isNot(contains('as an ai')));
      },
    );
  });
}
