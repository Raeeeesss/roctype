import 'dart:convert';
import 'dart:io';

import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/audio/roc_sound_effects.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/core/theme/warm_editorial_theme.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/assistant_bot/roc_assistant_bot.dart';
import 'package:roc_type/features/gec_rewriter/deterministic_sgec_engine.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';
import 'package:roc_type/features/memory_engine/roc_dialect_comfort_memory.dart';
import 'package:roc_type/features/onboarding/onboarding_wizard_screen.dart';
import 'package:roc_type/features/onboarding/roc_engine_setup_gate_screen.dart';
import 'package:roc_type/features/onboarding/roc_setup_reminder_banner.dart';
import 'package:roc_type/features/settings/offline_model_manager.dart';
import 'package:roc_type/features/shell/roc_main_shell.dart';
import 'package:roc_type/features/templates/roc_writing_analyzer.dart';
import 'package:roc_type/features/translation/roc_translation_service.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Section 7A: Stutter & Boundary Duplicate Compression ("it it" -> "it")', () {
    const sgec = DeterministicSgecEngine();

    test('Compresses space, comma, period, and triple "it it" stutters cleanly', () {
      expect(
        RocDialectComfortMemory.compressSpeechStutters('it it'),
        equals('it'),
      );
      expect(
        RocDialectComfortMemory.compressSpeechStutters('it, it'),
        equals('it'),
      );
      expect(
        RocDialectComfortMemory.compressSpeechStutters('It. It works'),
        equals('It works'),
      );
      expect(
        RocDialectComfortMemory.compressSpeechStutters('it it it is ready'),
        equals('it is ready'),
      );
      expect(
        sgec.rewrite(
          rawSpoken: 'I think it, it is working really well',
          tone: RocTone.warm,
        ),
        equals('I think it is working really well.'),
      );
    });

    test('Compresses non-Latin stutters while preserving deliberate reduplications ("അത് ഇത്")', () {
      expect(
        RocDialectComfortMemory.compressSpeechStutters('അത് അത് ശരിയാണ്', isoCode: 'ml'),
        equals('അത് ശരിയാണ്'),
      );
      expect(
        RocDialectComfortMemory.compressSpeechStutters('അത്, അത് വേണം', isoCode: 'ml'),
        equals('അത് വേണം'),
      );
      // "അത് ഇത്" (this and that) and "പതുക്കെ പതുക്കെ" (slowly) are meaningful and preserved!
      expect(
        RocDialectComfortMemory.compressSpeechStutters('അത് ഇത് ഒക്കെ സംസാരിച്ചു', isoCode: 'ml'),
        equals('അത് ഇത് ഒക്കെ സംസാരിച്ചു'),
      );
      expect(
        RocDialectComfortMemory.compressSpeechStutters('പതുക്കെ പതുക്കെ മതി', isoCode: 'ml'),
        equals('പതുക്കെ പതുക്കെ മതി'),
      );
      expect(
        RocDialectComfortMemory.compressSpeechStutters('धीरे धीरे चलो', isoCode: 'hi'),
        equals('धीरे धीरे चलो'),
      );
    });
  });

  group('Section 7B: Malabar/Central/Travancore Dialect Comfort Memory & Translation', () {
    test('Stabilizes colloquial Malayalam CTC outputs ("എന്താണ് പാട്? സുഖമല്ലേ? അത് ഇത്")', () {
      final cleaned = RocVoiceCaptureEngine.cleanMalayalamTranscript(
        'എന്താണ് പാട സുഖം അല്ലേ അതുഇതു',
      );
      expect(cleaned, contains('എന്താണ് പാട്?'));
      expect(cleaned, contains('സുഖമല്ലേ?'));
      expect(cleaned, contains('അത് ഇത്'));
    });

    test('Translates Malabar/colloquial Malayalam by real human meaning (never literal "scar")', () async {
      final offlineClient = MockClient((_) async => http.Response('offline', 503));
      final translator = RocTranslationService(httpClient: offlineClient);

      final resEn = await translator.translateToIsoCode(
        text: 'എന്താണ് പാട് സുഖമല്ലേ',
        targetIsoCode: 'en',
        sourceIsoCode: 'ml',
      );
      expect(resEn.didTranslate, isTrue);
      expect(resEn.translatedText.toLowerCase(), contains('how are things going'));
      expect(resEn.translatedText.toLowerCase(), contains('doing well'));
      expect(resEn.translatedText.toLowerCase(), isNot(contains('scar')));

      final resHi = await translator.translateToIsoCode(
        text: 'എന്താണ് പാട്',
        targetIsoCode: 'hi',
        sourceIsoCode: 'ml',
      );
      expect(resHi.didTranslate, isTrue);
      expect(resHi.translatedText, contains('हाल'));
    });
  });

  group('Section 7C: RocType-Branded Engine Catalog & Mandatory First-Open Provisioning', () {
    test('All user-facing engines carry official RocType branding with zero raw vendor titles', () {
      for (final spec in OfflineModelManagerNotifier.catalog) {
        expect(spec.title, startsWith('RocType '));
        expect(spec.title, isNot(contains('Silero')));
        expect(spec.title, isNot(contains('SmolLM')));
        expect(spec.title, isNot(contains('Qwen')));
        expect(spec.title, isNot(contains('AI4Bharat')));
      }
    });

    test('Mandatory Core Engine Suite provisions and verifies cleanly on startup', () async {
      final tempDir = await Directory.systemTemp.createTemp('roctype_core_suite_');
      try {
        final mockClient = MockClient.streaming((req, _) async {
          final payload = utf8.encode('ROCTYPE_CORE_MODEL_BYTES');
          return http.StreamedResponse(
            Stream<List<int>>.value(payload),
            200,
            contentLength: payload.length,
          );
        });
        final container = ProviderContainer();
        addTearDown(container.dispose);

        final manager = container.read(offlineModelManagerProvider.notifier)
          ..debugOverrideHttpClient(mockClient);

        expect(await manager.isMandatorySuiteReady(overrideDir: tempDir), isFalse);

        final steps = <String>[];
        final ok = await manager.provisionMandatoryCoreSuite(
          overrideDir: tempDir,
          onProgress: (_, label) => steps.add(label),
        );
        expect(ok, isTrue);
        expect(steps, isNotEmpty);
        expect(await manager.isMandatorySuiteReady(overrideDir: tempDir), isTrue);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });
  });

  group('Section 7D: Synthesized Warm Harmonic Splash Chime WAV & Animated Mark', () {
    test('Synthesizes valid 44.1kHz 16-bit mono RIFF WAVE earcons in memory', () {
      final splashWav = RocSoundEffects.synthesizeWarmSplashChimeWav();
      expect(splashWav.length, greaterThan(20000));
      expect(ascii.decode(splashWav.sublist(0, 4)), equals('RIFF'));
      expect(ascii.decode(splashWav.sublist(8, 12)), equals('WAVE'));
      expect(ascii.decode(splashWav.sublist(12, 16)), equals('fmt '));
      expect(ascii.decode(splashWav.sublist(36, 40)), equals('data'));

      final doneWav = RocSoundEffects.synthesizeSoftCompleteEarconWav();
      expect(doneWav.length, greaterThan(8000));
      expect(ascii.decode(doneWav.sublist(0, 4)), equals('RIFF'));
    });

    testWidgets('Line-by-line RocAnimatedSplashMark & all 24 Custom Vector Icons render cleanly', (tester) async {
      for (final p in const <double>[0.0, 0.25, 0.55, 0.85, 1.0]) {
        await tester.pumpWidget(
          MaterialApp(
            theme: WarmEditorialTheme.light(),
            home: Scaffold(
              body: Center(
                child: RocAnimatedSplashMark(progress: p, size: 88),
              ),
            ),
          ),
        );
        expect(tester.takeException(), isNull);
      }

      await tester.pumpWidget(
        MaterialApp(
          theme: WarmEditorialTheme.light(),
          home: Scaffold(
            body: RocAmbientCloudBackdrop(
              child: Wrap(
                children: <Widget>[
                  for (final kind in RocVectorIconKind.values)
                    RocVectorIconBadge(kind: kind, size: 34, active: true),
                ],
              ),
            ),
          ),
        ),
      );
      await tester.pumpAndSettle();
      expect(find.byType(RocVectorIconBadge), findsNWidgets(RocVectorIconKind.values.length));
      expect(tester.takeException(), isNull);
    });
  });

  group('Section 7E: Original RocType AI Assistant Bot (English + മലയാളം + Manglish)', () {
    test('Answers A-to-Z queries in English, Malayalam, and Manglish with live diagnostics', () {
      const snap = RocLiveDiagnosticSnapshot(
        micGranted: true,
        speechGranted: true,
        keyboardEnabled: false,
        coreEnginesReady: true,
      );

      final mlKb = RocAssistantEngine.answerQuery(
        'Keyboard എങ്ങനെ ഓൺ ആക്കാം?',
        snapshot: snap,
      );
      expect(mlKb.text, contains('Allow Full Access'));
      expect(mlKb.quickAction, equals(RocBotQuickAction.openKeyboardSettings));

      final manglish = RocAssistantEngine.answerQuery(
        'engine download enthanu cheyyendath?',
        snapshot: snap,
      );
      expect(manglish.text, contains('RocType Malayalam Core Engine'));

      final diag = RocAssistantEngine.answerQuery(
        'Check App Health',
        snapshot: snap,
      );
      expect(diag.text, contains('RocType Keyboard: Not enabled yet'));
      expect(diag.quickAction, equals(RocBotQuickAction.openKeyboardSettings));
    });

    testWidgets('Floating RocOriginalBotOrb opens RocAssistantChatSheet and replies zero-overflow', (tester) async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db = RocDatabase.inMemoryForTest();
      addTearDown(db.close);

      tester.view.physicalSize = const Size(390, 844);
      tester.view.devicePixelRatio = 1.0;
      addTearDown(tester.view.reset);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [rocDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: WarmEditorialTheme.light(),
            home: const RocMainShell(initialTabIndex: 1),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byType(RocOriginalBotOrb), findsOneWidget);
      await tester.tap(find.byType(RocOriginalBotOrb));
      await tester.pumpAndSettle();

      expect(find.text('RocType AI Assistant'), findsOneWidget);
      await tester.enterText(
        find.byType(TextField).last,
        'Keyboard എങ്ങനെ ഓൺ ആക്കാം?',
      );
      await tester.testTextInput.receiveAction(TextInputAction.send);
      await tester.pumpAndSettle();

      expect(find.textContaining('Allow Full Access'), findsWidgets);
      expect(tester.takeException(), isNull);

      // Dismiss bottom sheet cleanly before replacing test widget tree
      Navigator.of(tester.element(find.text('RocType AI Assistant'))).pop();
      await tester.pumpAndSettle();

      // Also verify Mandatory Engine Setup Gate renders zero-overflow at 2.0x text scale!
      await tester.pumpWidget(
        ProviderScope(
          overrides: [rocDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: WarmEditorialTheme.light(),
            builder: (ctx, nav) => MediaQuery(
              data: MediaQuery.of(ctx).copyWith(
                textScaler: const TextScaler.linear(2.0),
              ),
              child: nav!,
            ),
            home: const RocEngineSetupGateScreen(),
          ),
        ),
      );
      await tester.pump(const Duration(milliseconds: 100));
      expect(find.text('Setting Up RocType Engines'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(const Duration(milliseconds: 500));
    });
  });

  group('Section 7F: Real Sentence-Level AI Analysis & Professional Restructuring (Zero Canned Boilerplate)', () {
    test('Restructures casual commands, delegations, and questions directly without pasting canned filler', () {
      final proDelegation = RocWritingAnalyzer.enhance(
        text: 'bro tell him i will check the report and send evening',
        style: RocEnhanceStyle.professional,
      );
      expect(
        proDelegation,
        equals(
          'Please let him know that I will review the report and share it this evening.',
        ),
      );
      expect(
        proDelegation.toLowerCase(),
        isNot(contains('please let me know if you need anything further')),
      );

      final proImperative = RocWritingAnalyzer.enhance(
        text: 'check this thing fast we need to show client',
        style: RocEnhanceStyle.professional,
      );
      expect(
        proImperative,
        equals(
          'Could you please review this item promptly, as we need to present it to the client?',
        ),
      );

      final proQuestion = RocWritingAnalyzer.enhance(
        text: 'why this is not working',
        style: RocEnhanceStyle.professional,
      );
      expect(
        proQuestion,
        equals(
          'Could you please clarify why this is currently not functioning as expected?',
        ),
      );

      final friendlyNoBoilerplate = RocWritingAnalyzer.enhance(
        text: 'send me the updated document today',
        style: RocEnhanceStyle.friendly,
      );
      expect(
        friendlyNoBoilerplate,
        equals('Could you send me the updated document today when you get a moment?'),
      );
      expect(
        friendlyNoBoilerplate.toLowerCase(),
        isNot(contains("hope you're doing great")),
      );

      final mlPro = RocWritingAnalyzer.enhance(
        text: 'അവനോട് പറയൂ ഞാൻ ഫയൽ നോക്കിയിട്ട് അയക്കാം',
        style: RocEnhanceStyle.professional,
      );
      expect(mlPro, contains('ദയവായി അദ്ദേഹത്തെ അറിയിക്കുക'));
      expect(mlPro, contains('പരിശോധിച്ച ശേഷം അയച്ചുതരുന്നതാണ്'));
    });
  });

  group('Section 7G: Apple-HIG Custom Tab Icons, 6-Step Onboarding Questions & Periodic Setup Reminder', () {
    testWidgets('RocMainShell uses 5 custom Apple-HIG vector tab icons with zero stock auto_awesome icons', (tester) async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db = RocDatabase.inMemoryForTest();
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [rocDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: WarmEditorialTheme.light(),
            home: const RocMainShell(initialTabIndex: 0),
          ),
        ),
      );
      await tester.pumpAndSettle();

      expect(find.byIcon(Icons.auto_awesome_outlined), findsNothing);
      expect(find.byIcon(Icons.auto_awesome_rounded), findsNothing);
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is RocCustomVectorIcon &&
              w.kind == RocVectorIconKind.tabTemplatesCompose,
        ),
        findsWidgets,
      );
      expect(
        find.byWidgetPredicate(
          (w) =>
              w is RocCustomVectorIcon &&
              w.kind == RocVectorIconKind.tabVoiceMic,
        ),
        findsWidgets,
      );
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets('6-Step User-Paced Onboarding presents questions, permissions, keyboard, and engine downloads without auto-skipping', (tester) async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db = RocDatabase.inMemoryForTest();
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [rocDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: WarmEditorialTheme.light(),
            home: const RocOnboardingWizardScreen(),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Step 1: Questions
      expect(find.text('Step 1 of 6'), findsOneWidget);
      expect(find.text('1. Where will you use RocType most?'), findsOneWidget);
      expect(find.text('2. Preferred default writing style?'), findsOneWidget);
      await tester.tap(find.text('Get Started'));
      await tester.pumpAndSettle();

      // Step 2: Language
      expect(find.text('Step 2 of 6'), findsOneWidget);
      expect(find.text('Choose Your Voice Language'), findsOneWidget);
      await tester.tap(find.text('Continue'));
      await tester.pumpAndSettle();

      // Step 3: Permissions
      expect(find.text('Step 3 of 6'), findsOneWidget);
      expect(find.text('Allow Voice Access'), findsOneWidget);
      await tester.tap(find.byType(ElevatedButton).last);
      await tester.pumpAndSettle();

      // Step 4: Keyboard
      expect(find.text('Step 4 of 6'), findsOneWidget);
      await tester.tap(find.byType(ElevatedButton).last);
      await tester.pumpAndSettle();

      // Step 5: Required RocType Engine Downloads
      expect(find.text('Step 5 of 6'), findsOneWidget);
      expect(find.text('Download & Activate RocType Engines'), findsOneWidget);
      await tester.tap(find.byType(ElevatedButton).last);
      await tester.pumpAndSettle();

      // Step 6: Account
      expect(find.text('Step 6 of 6'), findsOneWidget);
      expect(find.text('Create Your Account'), findsOneWidget);
      expect(tester.takeException(), isNull);
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });

    testWidgets('RocSetupReminderBanner displays missing permissions/downloads notification and opens interactive checklist', (tester) async {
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
      expect(find.text('Fix Now'), findsOneWidget);

      await tester.tap(find.text('Fix Now'));
      await tester.pumpAndSettle();

      expect(find.text('Complete RocType Setup'), findsOneWidget);
      expect(tester.takeException(), isNull);
      Navigator.of(tester.element(find.text('Complete RocType Setup'))).pop();
      await tester.pumpAndSettle();
      await tester.pumpWidget(const SizedBox.shrink());
      await tester.pump(Duration.zero);
    });
  });
}
