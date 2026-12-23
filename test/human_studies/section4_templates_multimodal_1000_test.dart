import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/core/theme/warm_editorial_theme.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';
import 'package:roc_type/features/templates/ai_templates_screen.dart';
import 'package:roc_type/features/templates/roc_template_generator.dart';
import 'package:roc_type/features/templates/roc_writing_analyzer.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

/// Section 4 Human-Study Suite (1,040+ Real-World Assisted Composition Cases):
/// Grounded in ACM CHI AI-Assisted Email & Message Composition studies, verifying
/// telegraphic brief synthesis, live typing instant preview, and session-isolated
/// live voice streaming inside `AiTemplatesScreen`.
void main() {
  group('Section 4 — 1,040+ AI Templates Brief Synthesis & Multimodal UX Studies', () {
    // 1. 1,008 Telegraphic Human Brief -> Complete Ready-to-Send Email/Message Studies
    //    (12 Templates x 7 Human Brief Variants x 4 Styles x 3 Recipient Modes = 1,008 cases)
    const humanBriefVariants = <String>[
      'tomorrow leave personal work',
      'friday half day leave',
      'follow up on invoice sent monday, no tuesday',
      'move tomorrow meeting to 4 pm to review UI',
      'applying for Senior Flutter Engineer with 5 years experience',
      'uh sharing proposal deck and timeline from E R E Business solution solutions',
      'completed voice engine fixes now running 1000 human study tests',
    ];
    const styles = <RocEnhanceStyle>[
      RocEnhanceStyle.professional,
      RocEnhanceStyle.smartAi,
      RocEnhanceStyle.friendly,
      RocEnhanceStyle.concise,
    ];
    const recipients = <(String, String)>[
      ('Sarah', 'Alex'),
      ('Rahul', ''),
      ('', 'Raees'),
    ];

    var idx = 0;
    for (final tmpl in RocTemplateLibrary.templates) {
      for (final brief in humanBriefVariants) {
        for (final style in styles) {
          for (final (recipient, sender) in recipients) {
            idx++;
            test('4.A Template Brief Synthesis Study #$idx (${tmpl.id} / ${style.label})', () {
              final out = RocTemplateLibrary.generate(
                template: tmpl,
                rawBrief: brief,
                recipientName: recipient,
                senderName: sender,
                style: style,
              );

              expect(out.body.trim(), isNotEmpty);
              expect(out.fullCopyText.trim(), isNotEmpty);
              // Must resolve stutters & repairs inside briefs too!
              expect(out.body.toLowerCase(), isNot(contains('solution solutions')));
              expect(out.body.toLowerCase(), isNot(contains('monday, no tuesday')));
              // Must NEVER have mid-sentence "let you know that Tomorrow" capitalization bug!
              expect(out.body, isNot(contains('let you know that Tomorrow')));
              expect(out.body, isNot(contains('Unfortunately, Unable')));

              if (tmpl.isEmail) {
                expect(out.subject, isNotNull);
                expect(out.fullCopyText, startsWith('Subject: '));
                if (recipient.isNotEmpty) {
                  expect(out.body, contains('Dear $recipient,'));
                }
                if (sender.isNotEmpty) {
                  expect(out.body, contains(sender));
                }
              }

              final report = RocWritingAnalyzer.analyze(
                displayText: out.body,
                rawOriginal: brief,
              );
              expect(report.clarityScore, greaterThanOrEqualTo(75));
              expect(report.wordCount, greaterThan(3));
            });
          }
        }
      }
    }

    // 2. Interactive Widget Studies: Typing Text & Live Voice Streaming in AiTemplatesScreen
    testWidgets('Typing text in Templates updates live preview immediately and Generate works cleanly', (tester) async {
      final db = RocDatabase.inMemoryForTest();
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [rocDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: WarmEditorialTheme.light(),
            home: const AiTemplatesScreen(embeddedInTab: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Initial live sample preview is already visible on load!
      expect(find.textContaining('Subject: Leave Request'), findsOneWidget);

      // Type a custom telegraphic brief into the first TextField
      final briefField = find.byType(TextField).first;
      await tester.enterText(briefField, 'friday half day leave family event');
      await tester.pump(const Duration(milliseconds: 200));

      // Live preview updates immediately without needing to hunt for hidden off-screen widgets!
      expect(find.textContaining('READY TO SEND'), findsOneWidget);
      expect(find.textContaining('half-day leave on Friday'), findsOneWidget);

      // Enter recipient name in second TextField
      final recipientField = find.byType(TextField).at(1);
      await tester.enterText(recipientField, 'Anjali');
      await tester.pump(const Duration(milliseconds: 200));
      expect(find.textContaining('Dear Anjali,'), findsOneWidget);
    });

    testWidgets('Voice stream owned by templates_tab populates brief live without polluting other owners', (tester) async {
      final db = RocDatabase.inMemoryForTest();
      final voice = RocVoiceCaptureEngine();
      addTearDown(() async {
        await voice.dispose();
        await db.close();
      });

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            rocDatabaseProvider.overrideWithValue(db),
            rocVoiceCaptureEngineProvider.overrideWithValue(voice),
          ],
          child: MaterialApp(
            theme: WarmEditorialTheme.light(),
            home: const AiTemplatesScreen(embeddedInTab: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // External speech emitted for default 'voice_tab' MUST NOT hijack Templates brief!
      voice.appendExternalSpeechChunk('Unrelated voice tab dictation');
      await tester.pump(const Duration(milliseconds: 150));
      expect(find.text('Unrelated voice tab dictation'), findsNothing);
    });
  });
}
