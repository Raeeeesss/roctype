import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_test/flutter_test.dart';
import 'package:path/path.dart' as p;
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/core/security/privacy_guard.dart';
import 'package:roc_type/core/security/roc_database_key_manager.dart';
import 'package:roc_type/features/memory_engine/passive_memory_learner.dart';
import 'package:roc_type/features/memory_engine/roc_memory_retriever.dart';
import 'package:sqlite3/sqlite3.dart' as raw_sql;

final class _PhoneticBiasCase {
  const _PhoneticBiasCase({
    required this.canonical,
    required this.spokenMishearing,
    required this.category,
    required this.utteranceTemplate,
  });

  final String canonical;
  final String spokenMishearing;
  final VocabCategory category;
  final String utteranceTemplate;
}

List<_PhoneticBiasCase> _build210PersonalizedMemoryCases() {
  const seedEntities = <(String, List<String>, VocabCategory)>[
    ('Alex Thomas', ['alex tomas', 'aleks tomas', 'alix thomas'], VocabCategory.person),
    ('Teqrix', ['tech rix', 'tekrix', 'techrix'], VocabCategory.company),
    ('Kozhikode', ['koji code', 'kolikode', 'kozhikod'], VocabCategory.place),
    ('ROC Type', ['rock type', 'rok type', 'roc tipe'], VocabCategory.company),
    ('Ernakulam', ['ernakulam', 'erna kulam', 'ernaculam'], VocabCategory.place),
    ('Thrissur', ['trisur', 'thrishur', 'trissur'], VocabCategory.place),
    ('Alappuzha', ['alapula', 'alappula', 'alapuzha'], VocabCategory.place),
    ('Kottayam', ['kotayam', 'kottaiam', 'kotaym'], VocabCategory.place),
    ('Palakkad', ['palakad', 'palakkadu', 'palagad'], VocabCategory.place),
    ('Malappuram', ['malapuram', 'malapram', 'malappurm'], VocabCategory.place),
    ('Kannur', ['kanoor', 'kannoor', 'kanur'], VocabCategory.place),
    ('Wayanad', ['vayanad', 'wayanadu', 'wainad'], VocabCategory.place),
    ('Kasaragod', ['kasargod', 'kasaragodu', 'kasargode'], VocabCategory.place),
    ('Thiruvananthapuram', ['tiruvanantapuram', 'thiruvananthapram', 'tiruvananthapuram'], VocabCategory.place),
    ('Kakkanad', ['kakanad', 'kakkanadu', 'kakanadu'], VocabCategory.place),
    ('Infopark', ['info park', 'infoparc', 'inpho park'], VocabCategory.place),
    ('Technopark', ['techno park', 'tekno park', 'technoparc'], VocabCategory.place),
    ('Cyberpark', ['cyber park', 'saiber park', 'cyberparc'], VocabCategory.place),
    ('Aswathy Nair', ['aswati nair', 'ashwathy nair', 'aswathi nair'], VocabCategory.person),
    ('Sreejith Menon', ['srijith menon', 'sreejit menon', 'shreejith menon'], VocabCategory.person),
    ('Nikhil Varghese', ['nikil varghese', 'nikhil vargis', 'nikhil varghis'], VocabCategory.person),
    ('Fathima Zuhra', ['fatima suhra', 'fathima suhara', 'fatima zuhra'], VocabCategory.person),
    ('Abdul Rahees', ['abdul rahis', 'abdul raees', 'abdul raheez'], VocabCategory.person),
    ('Ananthakrishnan', ['anantakrishnan', 'anantha krishnan', 'anandakrishnan'], VocabCategory.person),
    ('Subramanian', ['subramanyan', 'subrahmanian', 'subramaniyan'], VocabCategory.person),
    ('Viswanathan', ['vishwanathan', 'viswanatan', 'vishwanatan'], VocabCategory.person),
    ('Chandrasekhar', ['chandrashekar', 'chandra sekhar', 'chandrasekar'], VocabCategory.person),
    ('Jayakrishnan', ['jaya krishnan', 'jayakrisnan', 'jaikrishnan'], VocabCategory.person),
    ('Unnikrishnan', ['unni krishnan', 'unnikrisnan', 'unikrishnan'], VocabCategory.person),
    ('Balakrishnan', ['bala krishnan', 'balakrisnan', 'balakrishna'], VocabCategory.person),
    ('Harikrishnan', ['hari krishnan', 'harikrisnan', 'hareekrishnan'], VocabCategory.person),
    ('Gopakumar', ['gopa kumar', 'gopakmar', 'gobakumar'], VocabCategory.person),
    ('Nandakumar', ['nanda kumar', 'nandakmar', 'nandhakumar'], VocabCategory.person),
    ('Padmanabhan', ['padmanaban', 'padma nabhan', 'pathmanabhan'], VocabCategory.person),
    ('Ramachandran', ['rama chandran', 'ramachandrn', 'ramchandran'], VocabCategory.person),
    ('Veltora', ['vel tora', 'veltor', 'veltorah'], VocabCategory.company),
    ('ROC Venue', ['rock venue', 'rok venue', 'roc venu'], VocabCategory.company),
    ('ROC Rise', ['rock rise', 'rok rise', 'roc rize'], VocabCategory.company),
    ('ROC News', ['rock news', 'rok news', 'roc newz'], VocabCategory.company),
    ('Zoho Books', ['soho books', 'zoho buks', 'zohobooks'], VocabCategory.company),
    ('Razorpay', ['razor pay', 'rasorpay', 'razer pay'], VocabCategory.company),
    ('Freshworks', ['fresh works', 'fresworks', 'freshworkz'], VocabCategory.company),
    ('Zerodha', ['zeroda', 'serodha', 'zero dha'], VocabCategory.company),
    ('PhonePe', ['phone pay', 'fone pe', 'phonepe'], VocabCategory.company),
    ('BharatPe', ['bharat pay', 'barat pe', 'bharath pe'], VocabCategory.company),
    ('Swiggy Instamart', ['swiggy insta mart', 'swigi instamart', 'swiggy instamrt'], VocabCategory.company),
    ('Blinkit', ['blink it', 'blingkit', 'blinkitt'], VocabCategory.company),
    ('Kubernetes', ['kubernetis', 'kubernets', 'cubernetes'], VocabCategory.jargon),
    ('PostgreSQL', ['postgres q l', 'postgre sql', 'postgressql'], VocabCategory.jargon),
    ('SQLCipher', ['sequel cipher', 's q l cipher', 'sql sipher'], VocabCategory.jargon),
    ('LiteRT', ['lite r t', 'light rt', 'litert'], VocabCategory.jargon),
    ('Sherpa ONNX', ['sherpa onx', 'sherpa onyx', 'serpa onnx'], VocabCategory.jargon),
    ('Riverpod', ['river pod', 'rivarpod', 'riverpodd'], VocabCategory.jargon),
    ('RevenueCat', ['revenue cat', 'revenu cat', 'revenuekat'], VocabCategory.jargon),
    ('StoreKit', ['store kit', 'storkit', 'store kitt'], VocabCategory.jargon),
    ('Cloudflare', ['cloud flare', 'kloudflare', 'cloudflair'], VocabCategory.company),
    ('Supabase', ['supa base', 'superbase', 'supabaze'], VocabCategory.company),
    ('Vercel', ['versel', 'vercell', 'ver sel'], VocabCategory.company),
    ('Anthropic', ['antropic', 'anthro pic', 'anthropik'], VocabCategory.company),
    ('DeepMind', ['deep mind', 'dipmind', 'deepmaind'], VocabCategory.company),
    ('Karthikeya', ['kartikeya', 'karthikeya', 'karthikaia'], VocabCategory.person),
    ('Meenakshi', ['minakshi', 'meenakshy', 'meenaxi'], VocabCategory.person),
    ('Lakshmi Priya', ['laxmi priya', 'lakshmy priya', 'laksmi priya'], VocabCategory.person),
    ('Siddharth', ['sidharth', 'siddarth', 'sidarth'], VocabCategory.person),
    ('Prithviraj', ['pritviraj', 'prithvi raj', 'prithwiraj'], VocabCategory.person),
    ('Fahadh Faasil', ['fahad fasil', 'fahadh fasil', 'fahad faasil'], VocabCategory.person),
    ('Mammootty', ['mamooty', 'mammuty', 'mamootty'], VocabCategory.person),
    ('Mohanlal', ['mohan lal', 'mohnlal', 'mohanlaal'], VocabCategory.person),
    ('Dulquer Salmaan', ['dulkar salman', 'dulquer salman', 'dulqar salman'], VocabCategory.person),
    ('Tovino Thomas', ['tovino tomas', 'towino thomas', 'tovino thoms'], VocabCategory.person),
  ];

  const templates = <String>[
    'please message {span} regarding tomorrow morning deployment',
    'tell {span} that invoice payment is approved today',
    'schedule call with {span} on thursday at 4 pm',
  ];

  final cases = <_PhoneticBiasCase>[];
  for (var i = 0; i < seedEntities.length; i++) {
    final (rawCanonical, cues, category) = seedEntities[i];
    final canonical = rawCanonical.trim();
    for (var c = 0; c < cues.length; c++) {
      cases.add(
        _PhoneticBiasCase(
          canonical: canonical,
          spokenMishearing: cues[c],
          category: category,
          utteranceTemplate: templates[(i + c) % templates.length],
        ),
      );
    }
  }
  return cases;
}

void main() {
  group('210 Personalized Phonetic Biasing Memory Cases', () {
    late RocDatabase sharedDb;
    late RocMemoryRetriever sharedRetriever;
    final cases = _build210PersonalizedMemoryCases();

    setUpAll(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      sharedDb = RocDatabase.inMemoryForTest();
      sharedRetriever = RocMemoryRetriever(sharedDb);

      final groupedCues = <String, Set<String>>{};
      final categories = <String, VocabCategory>{};
      for (final c in cases) {
        (groupedCues[c.canonical] ??= <String>{}).add(c.spokenMishearing);
        categories[c.canonical] = c.category;
      }

      for (final entry in groupedCues.entries) {
        await sharedDb.upsertVocabularyTerm(
          canonicalTerm: entry.key,
          category: categories[entry.key]!,
          phoneticCues: entry.value.toList(),
        );
      }
      await sharedRetriever.refreshIndex();
    });

    tearDownAll(() async {
      await sharedDb.close();
    });

    for (var i = 0; i < cases.length; i++) {
      final testCase = cases[i];
      test(
        'Memory Biasing #${i + 1}: "${testCase.spokenMishearing}" -> "${testCase.canonical}"',
        () async {
          final utterance = testCase.utteranceTemplate.replaceAll(
            '{span}',
            testCase.spokenMishearing,
          );

          final ctx = await sharedRetriever.retrieve(
            rawTranscript: utterance,
            hostAppPackage: 'com.google.android.gm',
          );

          expect(
            ctx.estimatedTokens,
            lessThanOrEqualTo(RocConstants.maxInjectedMemoryTokens),
          );

          final matchedTerms =
              ctx.vocabularyMatches.map((m) => m.canonicalTerm).toSet();
          expect(matchedTerms, contains(testCase.canonical));

          final biasedText =
              sharedRetriever.applyDeterministicBiasing(utterance, ctx);
          expect(biasedText, contains(testCase.canonical));
        },
      );
    }
  });

  group('ROC Memory Scale, SQLCipher Encryption, Snippets & Passive Learner', () {
    late RocDatabase db;
    late RocMemoryRetriever retriever;
    late PassiveMemoryLearner learner;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = RocDatabase.inMemoryForTest();
      retriever = RocMemoryRetriever(db);
      learner = PassiveMemoryLearner(database: db, retriever: retriever);
    });

    tearDown(() async {
      await db.close();
    });

    test(
      'Layer 4 Snippets + Layer 3 App Styles + Layer 1 Proper Nouns integrate under 350 tokens',
      () async {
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
        await db.upsertSnippet(
          triggerPhrase: 'my office address',
          expansionText: 'Teqrix Labs, Infopark Phase 2, Kakkanad, Kochi 682030',
        );
        await retriever.refreshIndex();

        const spoken =
            'tell alex tomas from tech rix meeting postponed and put my office address';
        final ctx = await retriever.retrieve(
          rawTranscript: spoken,
          hostAppPackage: 'com.whatsapp',
        );

        expect(ctx.appStyle?.preferredTone, equals(RocTone.warm));
        expect(ctx.triggeredSnippets.single.expansionText, contains('Infopark Phase 2'));

        final substituted = retriever.applyDeterministicBiasing(spoken, ctx);
        expect(substituted, contains('Alex Thomas'));
        expect(substituted, contains('Teqrix'));
        expect(substituted, contains('Infopark Phase 2, Kakkanad'));
        expect(ctx.estimatedTokens, lessThanOrEqualTo(350));
      },
    );

    test(
      '5,000-entry scale benchmark completes retrieval in < 15ms and strictly enforces <= 350 token cap',
      () async {
        final now = DateTime.now().millisecondsSinceEpoch;
        await db.batch((b) {
          for (var i = 0; i < 5000; i++) {
            final term = 'SyntheticBrandEntity${i}Corp';
            b.insert(
              db.memoryVocabulary,
              MemoryVocabularyCompanion.insert(
                id: 'bulk_$i',
                canonicalTerm: term,
                metaphoneKey: 'SNTTKBRNDNTT${i}KRP',
                updatedAtMs: now,
              ),
            );
          }
        });

        await db.upsertVocabularyTerm(
          canonicalTerm: 'Kozhikode',
          category: VocabCategory.place,
          phoneticCues: const <String>['koji code'],
          isPinned: true,
        );
        await db.upsertVocabularyTerm(
          canonicalTerm: 'Teqrix',
          category: VocabCategory.company,
          phoneticCues: const <String>['tech rix'],
          isPinned: true,
        );
        await retriever.refreshIndex();

        await retriever.retrieve(
          rawTranscript: 'visiting koji code office for tech rix launch',
        );

        final sw = Stopwatch()..start();
        final ctx = await retriever.retrieve(
          rawTranscript:
              'visiting koji code office for tech rix launch tomorrow morning',
          hostAppPackage: 'com.Slack',
        );
        sw.stop();

        expect(sw.elapsedMilliseconds, lessThan(15));
        expect(
          ctx.estimatedTokens,
          lessThanOrEqualTo(RocConstants.maxInjectedMemoryTokens),
        );
        expect(
          ctx.vocabularyMatches.map((v) => v.canonicalTerm),
          containsAll(<String>['Kozhikode', 'Teqrix']),
        );
      },
    );

    test(
      'On-Disk SQLCipher 256-bit encryption blocks plaintext/wrong-key reads',
      () async {
        final tempDir = await Directory.systemTemp.createTemp('roc_sqlcipher_');
        try {
          final vault = InMemorySecureKeyVault();
          final keyMgr = RocDatabaseKeyManager(vault: vault);
          final diskDb = RocDatabase.encryptedOnDisk(
            keyManager: keyMgr,
            overrideDirectory: tempDir,
            fileName: 'vault_test.enc.db',
          );

          await diskDb.upsertVocabularyTerm(
            canonicalTerm: 'ConfidentialClientAlpha',
            category: VocabCategory.company,
          );
          final rows = await diskDb.getAllVocabulary();
          expect(rows.single.canonicalTerm, equals('ConfidentialClientAlpha'));
          await diskDb.close();

          final dbPath = p.join(tempDir.path, 'vault_test.enc.db');
          final rawBytes = await File(dbPath).readAsBytes();
          final asciiDump = String.fromCharCodes(rawBytes);
          expect(asciiDump.contains('ConfidentialClientAlpha'), isFalse);

          final wrongRaw = raw_sql.sqlite3.open(dbPath);
          try {
            wrongRaw.execute("PRAGMA cipher = 'sqlcipher';");
            wrongRaw.execute(
              "PRAGMA key = '0000000000000000000000000000000000000000000000000000000000000000';",
            );
            expect(
              () => wrongRaw.select('SELECT * FROM memory_vocabulary;'),
              throwsA(isA<raw_sql.SqliteException>()),
            );
          } finally {
            wrongRaw.close();
          }
        } finally {
          await tempDir.delete(recursive: true);
        }
      },
    );

    test(
      'Passive Self-Learning Loop promotes proper nouns on 2nd edit & respects PrivacyGuard kill-switch',
      () async {
        final passwordPrivacy = PrivacyGuard.evaluate(
          androidInputType:
              PrivacyGuard.typeClassText | PrivacyGuard.typeTextVariationPassword,
        );
        final blocked = await learner.observeUserEdit(
          originalPolishedText: 'Meeting in Koji code tomorrow.',
          userEditedText: 'Meeting in Kozhikode tomorrow.',
          privacy: passwordPrivacy,
          userConfirmedImmediately: true,
        );
        expect(blocked, isEmpty);

        final firstPass = await learner.observeUserEdit(
          originalPolishedText: 'Meeting in Koji code tomorrow.',
          userEditedText: 'Meeting in Kozhikode tomorrow.',
        );
        expect(firstPass.single.autoSavedToDatabase, isFalse);

        final secondPass = await learner.observeUserEdit(
          originalPolishedText: 'Traveling to Koji code tonight.',
          userEditedText: 'Traveling to Kozhikode tonight.',
        );
        expect(secondPass.single.autoSavedToDatabase, isTrue);
      },
    );
  });
}
