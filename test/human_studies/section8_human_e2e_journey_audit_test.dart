import 'dart:math';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/core/security/privacy_guard.dart';
import 'package:roc_type/core/theme/warm_editorial_theme.dart';
import 'package:roc_type/features/account/roc_account_service.dart';
import 'package:roc_type/features/assistant_bot/roc_assistant_bot.dart';
import 'package:roc_type/features/gec_rewriter/roc_deep_syntactic_rewriter.dart';
import 'package:roc_type/features/gec_rewriter/roc_polish_pipeline.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';
import 'package:roc_type/features/memory_engine/roc_dialect_comfort_memory.dart';
import 'package:roc_type/features/memory_engine/roc_memory_retriever.dart';
import 'package:roc_type/features/memory_engine/roc_memory_screen.dart';
import 'package:roc_type/features/onboarding/roc_setup_reminder_banner.dart';
import 'package:roc_type/features/paywall/editorial_paywall_screen.dart';
import 'package:roc_type/features/paywall/roc_entitlement_service.dart';
import 'package:roc_type/features/settings/keyboard_preferences.dart';
import 'package:roc_type/features/studio/live_dictation_screen.dart';
import 'package:roc_type/features/templates/ai_templates_screen.dart';
import 'package:roc_type/features/templates/roc_writing_analyzer.dart';
import 'package:roc_type/features/translation/roc_translation_service.dart';
import 'package:roc_type/main.dart';

/// Computes character-level Levenshtein distance to evaluate real-world
/// Human-in-the-Loop **Net Keystroke Savings (NKS)**:
/// `NKS = 1 - (editDistance(systemOutput, humanTarget) / humanTarget.length)`
int _levenshteinChars(String a, String b) {
  if (a == b) return 0;
  if (a.isEmpty) return b.length;
  if (b.isEmpty) return a.length;

  var prev = List<int>.generate(b.length + 1, (i) => i);
  var curr = List<int>.filled(b.length + 1, 0);

  for (var i = 1; i <= a.length; i++) {
    curr[0] = i;
    final ca = a.codeUnitAt(i - 1);
    for (var j = 1; j <= b.length; j++) {
      final cost = ca == b.codeUnitAt(j - 1) ? 0 : 1;
      curr[j] = min(
        min(curr[j - 1] + 1, prev[j] + 1),
        prev[j - 1] + cost,
      );
    }
    final tmp = prev;
    prev = curr;
    curr = tmp;
  }
  return prev[b.length];
}

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Section 8: Human-in-the-Loop (HITL) End-to-End 7-Persona Full-App Evaluation', () {
    testWidgets(
      'Persona 1 (Cold-Boot New User): /splash -> 6-Step Onboarding -> Style & Language Choices Persist into Main Workspace',
      (tester) async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final db = RocDatabase.inMemoryForTest();
        addTearDown(db.close);

        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [rocDatabaseProvider.overrideWithValue(db)],
            child: const RocTypeApp(),
          ),
        );

        // 1. Trigger post-frame bootstrap and verify Splash screen holds before 1.65s
        await tester.pump();
        await tester.pump(const Duration(milliseconds: 500));
        expect(find.text('RocType'), findsOneWidget);
        expect(find.text('Speak naturally. Type everywhere.'), findsOneWidget);
        expect(find.text('Welcome to RocType'), findsNothing);

        // Advance past the 1,650ms splash display into Step 1 of Onboarding
        await tester.pump(const Duration(milliseconds: 1500));
        await tester.pumpAndSettle();

        expect(find.text('Welcome to RocType'), findsOneWidget);
        expect(find.text('Step 1 of 6'), findsOneWidget);

        // Answer Question 2: Select "Professional" as preferred default writing style
        await tester.tap(find.text('Professional'));
        await tester.pumpAndSettle();
        await tester.tap(find.text('Get Started'));
        await tester.pumpAndSettle();

        // Step 2: Select Malayalam (മലയാളം) as primary voice language
        expect(find.text('Step 2 of 6'), findsOneWidget);
        expect(find.text('Choose Your Voice Language'), findsOneWidget);
        await tester.tap(find.text('മലയാളം').first);
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue'));
        await tester.pumpAndSettle();

        // Step 3: Voice Permissions -> Step 4: Keyboard -> Step 5: Core Engines -> Step 6: Account
        expect(find.text('Step 3 of 6'), findsOneWidget);
        await tester.tap(find.byType(ElevatedButton).last);
        await tester.pumpAndSettle();

        expect(find.text('Step 4 of 6'), findsOneWidget);
        await tester.tap(find.byType(ElevatedButton).last);
        await tester.pumpAndSettle();

        expect(find.text('Step 5 of 6'), findsOneWidget);
        expect(find.text('Download & Activate RocType Engines'), findsOneWidget);
        await tester.tap(find.byType(ElevatedButton).last);
        await tester.pumpAndSettle();

        // Step 6: Enter Name & Email and finish onboarding
        expect(find.text('Step 6 of 6'), findsOneWidget);
        await tester.enterText(find.byType(TextField).first, 'Raees');
        await tester.enterText(find.byType(TextField).last, 'raees@roctype.app');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Sign In & Start Using RocType'));
        await tester.pumpAndSettle();

        // Landed on 5-tab RocMainShell — verify BOTH Malayalam & Professional choices were honored!
        expect(find.text('Voice'), findsOneWidget);
        expect(find.text('Templates'), findsOneWidget);
        expect(find.text('മലയാളം • Live AI Professional'), findsOneWidget);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets(
      'Persona 2 (Setup-Skipping User): Periodic Setup Reminder Notification Snoozes & Opens Interactive Checklist',
      (tester) async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final db = RocDatabase.inMemoryForTest();
        addTearDown(db.close);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [rocDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: WarmEditorialTheme.light(),
              home: const Scaffold(
                body: RocSetupReminderBanner(
                  debugSimulateIncompleteForTest: true,
                ),
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.text('Setup Needed: Voice Permission • RocType Keyboard • Core Engines'),
          findsOneWidget,
        );
        await tester.tap(find.text('Fix Now'));
        await tester.pumpAndSettle();
        expect(find.text('Complete RocType Setup'), findsOneWidget);
        expect(find.text('Microphone & Speech Access'), findsOneWidget);
        expect(find.text('RocType System Keyboard'), findsOneWidget);
        expect(find.text('Required RocType Core Engines'), findsOneWidget);

        await tester.tap(find.text('Close for Now'));
        await tester.pumpAndSettle();

        // Snooze banner with close button
        await tester.tap(find.byIcon(Icons.close_rounded));
        await tester.pumpAndSettle();
        expect(
          find.text('Setup Needed: Voice Permission • RocType Keyboard • Core Engines'),
          findsNothing,
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    test(
      'Persona 3 (Spontaneous Human Speech Chaos Corpus): Stutters, Self-Repairs, Regional Malayalam & 6 AI Styles Achieve NKS >= 0.88',
      () async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final db = RocDatabase.inMemoryForTest();
        addTearDown(db.close);

        // User saves company brand in Personal Dictionary
        await db.upsertVocabularyTerm(
          canonicalTerm: 'ERE Business Solutions',
          category: VocabCategory.custom,
          phoneticCues: const <String>[
            'er business solutions',
            'era business solutions',
            'era business solution',
          ],
          isPinned: true,
        );
        final retriever = RocMemoryRetriever(db);
        await retriever.refreshIndex();

        final pipeline = RocPolishPipeline(
          database: db,
          memoryRetriever: retriever,
        );

        // Real human spontaneous speech -> expected gold outputs across styles
        final humanCorpus = <(String, RocEnhanceStyle, String)>[
          (
            "uh I'm not able to come today",
            RocEnhanceStyle.cleanOnly,
            "I'm not able to come today.",
          ),
          (
            "I'm not able to come today",
            RocEnhanceStyle.professional,
            'I wanted to let you know that I will not be able to attend today.',
          ),
          (
            'bro tell him i will check the report and send evening',
            RocEnhanceStyle.professional,
            'Please let him know that I will review the report and share it this evening.',
          ),
          (
            'why this is not working',
            RocEnhanceStyle.professional,
            'Could you please clarify why this is currently not functioning as expected?',
          ),
          (
            'send me the updated document today',
            RocEnhanceStyle.friendly,
            'Could you send me the updated document today when you get a moment?',
          ),
          (
            'I think it, it is working really well',
            RocEnhanceStyle.cleanOnly,
            'I think it is working really well.',
          ),
          (
            "Hey hello, good evening. I'm calling from ER business solutions, no year ERA business solution solutions.",
            RocEnhanceStyle.cleanOnly,
            "Hello, good evening! I'm calling from ERE Business Solutions.",
          ),
          (
            'ഹലോ സുപ്രഭാതം',
            RocEnhanceStyle.smartAi,
            'ഹലോ, സുപ്രഭാതം! നിങ്ങൾക്ക് നല്ലൊരു ദിവസം ആശംസിക്കുന്നു.',
          ),
          (
            'നന്ദി',
            RocEnhanceStyle.smartAi,
            'വളരെയധികം നന്ദി! നിങ്ങളുടെ സഹായത്തിന് പ്രത്യേകം കടപ്പാടുണ്ട്.',
          ),
          (
            'അവനോട് പറയൂ ഞാൻ ഫയൽ നോക്കിയിട്ട് അയക്കാം',
            RocEnhanceStyle.professional,
            'ദയവായി അദ്ദേഹത്തെ അറിയിക്കുക, ഞാൻ ഫയൽ പരിശോധിച്ച ശേഷം അയച്ചുതരുന്നതാണ്.',
          ),
          (
            'അതായത് എനിക്ക് ഇന്ന് വരാൻ കഴിയില്ല',
            RocEnhanceStyle.concise,
            'എനിക്ക് ഇന്ന് വരാൻ കഴിയില്ല.',
          ),
        ];

        var totalEditChars = 0;
        var totalReferenceChars = 0;

        for (final (spoken, style, expectedGold) in humanCorpus) {
          final res = await pipeline.polishWithEnhanceStyle(
            rawSpokenText: spoken,
            style: style,
            privacy: PrivacyDecision.standardAllowed,
            allowSlm: false, // Deterministic baseline guarantee
          );

          expect(res.polishedText, isNotEmpty, reason: 'Failed on: $spoken');
          // Zero hallucination & zero generic boilerplate invariants
          final lower = res.polishedText.toLowerCase();
          expect(lower, isNot(contains('fever')));
          expect(lower, isNot(contains('hospital')));
          expect(lower, isNot(contains('please let me know if you need anything further')));
          expect(lower, isNot(contains("hope you're doing great")));

          final dist = _levenshteinChars(res.polishedText, expectedGold);
          totalEditChars += dist;
          totalReferenceChars += expectedGold.length;
        }

        final netKeystrokeSavings = 1.0 - (totalEditChars / totalReferenceChars);
        expect(
          netKeystrokeSavings,
          greaterThanOrEqualTo(0.92),
          reason: 'Expected HITL Net Keystroke Savings >= 92%, got $netKeystrokeSavings',
        );

        // Also verify Malayalam Expand produces complete structured Malayalam note
        final mlExpanded = RocDeepSyntacticRewriter.rewrite(
          rawText: 'ഇന്ന് വരാൻ പറ്റില്ല',
          style: RocEnhanceStyle.expand,
        );
        expect(mlExpanded, contains('നമസ്കാരം,'));
        expect(mlExpanded, contains('സ്നേഹപൂർവ്വം,'));

        // Verify Hello, hello intentional mic check is preserved
        expect(
          RocDialectComfortMemory.compressSpeechStutters('Hello, hello'),
          equals('Hello, hello'),
        );
        expect(
          RocDialectComfortMemory.compressSpeechStutters('ഹലോ ഹലോ', isoCode: 'ml'),
          equals('ഹലോ ഹലോ'),
        );
      },
    );

    testWidgets(
      'Persona 4 (HITL Tactile Edit + Passive 4-Layer Memory Learning + Voice Shortcut Expansion)',
      (tester) async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final db = RocDatabase.inMemoryForTest();
        addTearDown(db.close);

        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        // 1. User starts with an ASR mishearing ("Kozikode" instead of "Kozhikode")
        await tester.pumpWidget(
          ProviderScope(
            overrides: [rocDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: WarmEditorialTheme.light(),
              home: const LiveDictationScreen(
                initialSeedBrokenSpeech: 'I am travelling to Kozikode tomorrow',
              ),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.text('I am travelling to Kozikode tomorrow.'), findsOneWidget);

        // 2. Human taps "Edit", fixes ONLY "Kozikode" -> "Kozhikode", and taps "Save Edit"
        await tester.tap(find.text('Edit'));
        await tester.pumpAndSettle();
        expect(find.text('Save Edit'), findsOneWidget);
        expect(find.text('Apply AI Polish'), findsOneWidget);

        await tester.enterText(
          find.byType(TextField),
          'I am travelling to Kozhikode tomorrow.',
        );
        await tester.pump(const Duration(milliseconds: 50));
        await tester.tap(find.text('Save Edit'));
        await tester.pumpAndSettle();

        // Exact manual edit preserved (zero Double-Correction overwrite!)
        expect(find.text('I am travelling to Kozhikode tomorrow.'), findsOneWidget);

        // Passive 4-Layer Memory Learner immediately prompts 1-tap Dictionary save!
        expect(
          find.text('Save "Kozhikode" to Personal Dictionary?'),
          findsOneWidget,
        );
        await tester.tap(find.text('Save'));
        await tester.pumpAndSettle();
        expect(
          find.text('Save "Kozhikode" to Personal Dictionary?'),
          findsNothing,
        );

        // Verify next spoken sentence with "Kozikode" now auto-corrects to "Kozhikode"!
        final retriever = RocMemoryRetriever(db);
        await retriever.refreshIndex();
        final pipeline = RocPolishPipeline(
          database: db,
          memoryRetriever: retriever,
        );
        final nextDictation = await pipeline.polishWithEnhanceStyle(
          rawSpokenText: 'Meeting in Kozikode next Monday',
          style: RocEnhanceStyle.cleanOnly,
          privacy: PrivacyDecision.standardAllowed,
          allowSlm: false,
        );
        expect(nextDictation.polishedText, contains('Kozhikode'));

        // 3. Also test saving a Voice Shortcut in Personal Dictionary & speaking it!
        await tester.pumpWidget(
          ProviderScope(
            overrides: [rocDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: WarmEditorialTheme.light(),
              home: const RocMemoryScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        final textFields = find.byType(TextField);
        await tester.enterText(textFields.at(2), 'my company tagline');
        await tester.enterText(
          textFields.at(3),
          'ERE Business Solutions — Kozhikode',
        );
        await tester.ensureVisible(find.text('Save Shortcut'));
        await tester.tap(find.text('Save Shortcut'));
        await tester.pumpAndSettle();

        await retriever.refreshIndex();
        final shortcutResult = await pipeline.polishWithEnhanceStyle(
          rawSpokenText: 'Please include my company tagline',
          style: RocEnhanceStyle.cleanOnly,
          privacy: PrivacyDecision.standardAllowed,
          allowSlm: false,
        );
        expect(
          shortcutResult.polishedText,
          contains('ERE Business Solutions — Kozhikode'),
        );
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    test(
      'Persona 5 (Multilingual Cross-Language Human Translation): Colloquial Malayalam, Temporal Greetings & Brand Protection',
      () async {
        final offlineClient = MockClient((_) async => http.Response('offline', 503));
        final translator = RocTranslationService(httpClient: offlineClient);

        // Colloquial Malabar Malayalam -> natural English (never literal "scar")
        final mlToEn = await translator.translateToIsoCode(
          text: 'എന്താണ് പാട് സുഖമല്ലേ',
          targetIsoCode: 'en',
          sourceIsoCode: 'ml',
        );
        expect(mlToEn.didTranslate, isTrue);
        expect(mlToEn.translatedText.toLowerCase(), contains('how are things going'));
        expect(mlToEn.translatedText.toLowerCase(), isNot(contains('scar')));

        // Temporal greeting guard: "Good evening" -> Malayalam "ശുഭസായാഹ്നം!" (never "ശുഭരാത്രി")
        final enToMl = await translator.translateToIsoCode(
          text: 'Hello, good evening',
          targetIsoCode: 'ml',
          sourceIsoCode: 'en',
        );
        expect(enToMl.didTranslate, isTrue);
        expect(enToMl.translatedText, contains('ശുഭസായാഹ്നം'));
        expect(enToMl.translatedText, isNot(contains('ശുഭരാത്രി')));
      },
    );

    testWidgets(
      'Persona 6 (AI Email Templates Studio & RFC-6068 %20 Mailto Verification)',
      (tester) async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final db = RocDatabase.inMemoryForTest();
        addTearDown(db.close);

        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [rocDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: WarmEditorialTheme.light(),
              home: const AiTemplatesScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // Enter rough 1-line brief & recipient name like a real user
        final fields = find.byType(TextField);
        await tester.enterText(fields.first, 'tomorrow leave personal work');
        await tester.enterText(fields.at(1), 'Rahul');
        await tester.pump(const Duration(milliseconds: 200));
        await tester.pumpAndSettle();

        expect(find.textContaining('Dear Rahul,'), findsWidgets);
        expect(find.textContaining('personal work'), findsWidgets);
        expect(find.textContaining('fever'), findsNothing);

        // Verify RFC-6068 mailto URI never encodes spaces as "+"
        final mailUri = AiTemplatesScreen.buildRfc6068MailtoUri(
          subject: 'Leave Request',
          body: 'Dear Rahul,\n\nI will be on leave tomorrow for personal work.',
        );
        final rawUriStr = mailUri.toString();
        expect(rawUriStr, startsWith('mailto:?subject=Leave%20Request&body='));
        expect(rawUriStr.contains('+'), isFalse);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );

    testWidgets(
      'Persona 7 (Bilingual Support Bot + Account Sign-In + Paywall Pro Unlock & Active State)',
      (tester) async {
        driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
        final db = RocDatabase.inMemoryForTest();
        addTearDown(db.close);

        tester.view.physicalSize = const Size(393, 852);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(tester.view.reset);

        // 1. Test Bilingual Bot Engine in Malayalam & Manglish
        const snap = RocLiveDiagnosticSnapshot(
          micGranted: true,
          speechGranted: true,
          keyboardEnabled: true,
          coreEnginesReady: true,
        );
        final mlReply = RocAssistantEngine.answerQuery(
          'മലയാളം വോയിസ് ഡീറ്റെയിലിംഗ് എങ്ങനെ കൂട്ടാം?',
          snapshot: snap,
        );
        expect(mlReply.text, isNotEmpty);

        // 2. Open Paywall as Guest -> Tap "Sign In & Unlock RocType Pro" -> Sign In -> Verify Active Subscriber Pill
        await tester.pumpWidget(
          ProviderScope(
            overrides: [rocDatabaseProvider.overrideWithValue(db)],
            child: MaterialApp(
              theme: WarmEditorialTheme.light(),
              home: const EditorialPaywallScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.textContaining('209+ languages'), findsOneWidget);
        expect(find.text('Sign In & Unlock RocType Pro'), findsOneWidget);

        await tester.ensureVisible(find.text('Sign In & Unlock RocType Pro'));
        await tester.tap(find.text('Sign In & Unlock RocType Pro'));
        await tester.pumpAndSettle();

        // RocSignInSheet modal appears -> enter name & email and tap Continue with Email
        expect(find.text('Sign in to RocType'), findsOneWidget);
        final sheetFields = find.byType(TextField);
        await tester.enterText(sheetFields.first, 'Raees');
        await tester.enterText(sheetFields.last, 'raees@roctype.app');
        await tester.pumpAndSettle();
        await tester.tap(find.text('Continue with Email'));
        await tester.pumpAndSettle();

        expect(find.text('RocType Pro Active ✓'), findsOneWidget);
        expect(find.text('Sign In & Unlock RocType Pro'), findsNothing);
        expect(tester.takeException(), isNull);

        await tester.pumpWidget(const SizedBox.shrink());
        await tester.pump(Duration.zero);
      },
    );
  });
}
