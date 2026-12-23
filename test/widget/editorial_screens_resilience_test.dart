import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/core/theme/warm_editorial_theme.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';
import 'package:roc_type/features/memory_engine/roc_memory_screen.dart';
import 'package:roc_type/features/onboarding/onboarding_wizard_screen.dart';
import 'package:roc_type/features/paywall/editorial_paywall_screen.dart';
import 'package:roc_type/features/settings/settings_screen.dart';
import 'package:roc_type/features/shell/roc_main_shell.dart';
import 'package:roc_type/features/studio/live_dictation_screen.dart';
import 'package:roc_type/features/studio/widgets/roc_editorial_widgets.dart';
import 'package:roc_type/features/templates/ai_templates_screen.dart';

Widget _buildScaledTestHarness({
  required RocDatabase db,
  required Widget child,
  required double textScale,
  bool darkPaper = false,
}) {
  return ProviderScope(
    overrides: [
      rocDatabaseProvider.overrideWithValue(db),
    ],
    child: MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: darkPaper
          ? WarmEditorialTheme.darkPaper()
          : WarmEditorialTheme.light(),
      builder: (context, navigator) {
        return MediaQuery(
          data: MediaQuery.of(context).copyWith(
            textScaler: TextScaler.linear(textScale),
          ),
          child: navigator!,
        );
      },
      home: child,
    ),
  );
}

void main() {
  const viewports = <(String, Size)>[
    ('Compact 360x780', Size(360, 780)),
    ('ProMax 430x932', Size(430, 932)),
  ];
  const scales = <double>[1.0, 2.0];

  group('RocType Onboarding, 4-Tab Shell & 2.0x Font-Scale Zero-Overflow Matrix', () {
    late RocDatabase db;

    setUp(() {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = RocDatabase.inMemoryForTest();
    });

    tearDown(() async {
      await db.close();
    });

    for (final (vpName, vpSize) in viewports) {
      for (final scale in scales) {
        testWidgets(
          '5-Step Onboarding Wizard renders cleanly zero-overflow ($vpName @ ${scale}x)',
          (tester) async {
            tester.view.physicalSize = vpSize;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              _buildScaledTestHarness(
                db: db,
                textScale: scale,
                child: const RocOnboardingWizardScreen(),
              ),
            );
            await tester.pumpAndSettle();

            expect(find.text('Welcome to RocType'), findsOneWidget);
            expect(find.byType(RocTypeMark), findsOneWidget);
            expect(find.text('Get Started'), findsOneWidget);
            expect(tester.takeException(), isNull);

            // Advance to Step 2: Language selection
            await tester.tap(find.text('Get Started'));
            await tester.pumpAndSettle();
            expect(find.text('Choose Your Voice Language'), findsOneWidget);
            expect(find.textContaining('മലയാളം'), findsWidgets);
            expect(tester.takeException(), isNull);

            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(Duration.zero);
          },
        );

        testWidgets(
          'Live Multilingual Voice Studio preserves minimal-edit speech zero-overflow ($vpName @ ${scale}x)',
          (tester) async {
            tester.view.physicalSize = vpSize;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              _buildScaledTestHarness(
                db: db,
                textScale: scale,
                child: const LiveDictationScreen(
                  initialTone: RocTone.executive,
                  initialSeedBrokenSpeech: "I'm not able to come today",
                ),
              ),
            );
            await tester.pumpAndSettle();

            expect(find.byType(TerracottaBreathingAura), findsOneWidget);
            expect(find.byType(SymmetricWaveformBarStrip), findsOneWidget);
            expect(find.text("I'm not able to come today."), findsOneWidget);
            expect(find.textContaining('fever'), findsNothing);
            expect(find.textContaining('office'), findsNothing);
            expect(find.text('Copy'), findsOneWidget);
            expect(find.text('Share'), findsOneWidget);
            expect(find.text('Send to WhatsApp'), findsNothing);
            expect(tester.takeException(), isNull);

            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(Duration.zero);
          },
        );

        testWidgets(
          '5-Tab Main Shell, Templates & Keyboard Tab render cleanly zero-overflow ($vpName @ ${scale}x)',
          (tester) async {
            tester.view.physicalSize = vpSize;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              _buildScaledTestHarness(
                db: db,
                textScale: scale,
                child: const RocMainShell(initialTabIndex: 2),
              ),
            );
            await tester.pumpAndSettle();

            expect(find.text('Voice'), findsOneWidget);
            expect(find.text('Templates'), findsOneWidget);
            expect(find.text('Keyboard'), findsOneWidget);
            expect(find.text('Dictionary'), findsOneWidget);
            expect(find.text('Account'), findsOneWidget);
            expect(find.text('RocType Keyboard'), findsWidgets);
            expect(find.text('ROC Type'), findsNothing);
            expect(find.text('Recent Polished Notes'), findsNothing);
            expect(find.byType(RocTypeMark), findsWidgets);
            expect(tester.takeException(), isNull);

            // Also verify AI Templates Studio tab renders zero-overflow
            await tester.pumpWidget(
              _buildScaledTestHarness(
                db: db,
                textScale: scale,
                child: const AiTemplatesScreen(embeddedInTab: true),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('AI Templates'), findsOneWidget);
            expect(find.text('Leave / Day-Off Email'), findsWidgets);
            expect(tester.takeException(), isNull);

            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(Duration.zero);
          },
        );

        testWidgets(
          'Personal Dictionary encrypted manager renders zero-overflow ($vpName @ ${scale}x)',
          (tester) async {
            tester.view.physicalSize = vpSize;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              _buildScaledTestHarness(
                db: db,
                textScale: scale,
                child: const RocMemoryScreen(),
              ),
            );
            await tester.pumpAndSettle();

            expect(find.text('Personal Dictionary'), findsOneWidget);
            expect(find.text('Custom Names & Words'), findsOneWidget);
            expect(tester.takeException(), isNull);

            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(Duration.zero);
          },
        );

        testWidgets(
          'RocType Paywall & Account Settings render zero-overflow ($vpName @ ${scale}x)',
          (tester) async {
            tester.view.physicalSize = vpSize;
            tester.view.devicePixelRatio = 1.0;
            addTearDown(tester.view.reset);

            await tester.pumpWidget(
              _buildScaledTestHarness(
                db: db,
                textScale: scale,
                child: const EditorialPaywallScreen(),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('RocType Pro'), findsOneWidget);
            expect(find.byType(RocTypeMark), findsOneWidget);
            expect(find.text('Restore Purchases'), findsOneWidget);
            expect(tester.takeException(), isNull);

            await tester.pumpWidget(
              _buildScaledTestHarness(
                db: db,
                textScale: scale,
                darkPaper: true,
                child: const SettingsAndModelsScreen(),
              ),
            );
            await tester.pumpAndSettle();
            expect(find.text('Account & Settings'), findsOneWidget);
            expect(find.text('Speech & AI Engines'), findsOneWidget);
            expect(tester.takeException(), isNull);

            await tester.pumpWidget(const SizedBox.shrink());
            await tester.pump(Duration.zero);
          },
        );
      }
    }
  });
}
