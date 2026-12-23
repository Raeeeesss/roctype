import 'dart:math';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/constants/roc_language_catalog.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/core/theme/warm_editorial_theme.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';
import 'package:roc_type/features/studio/live_dictation_screen.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

void main() {
  group('Studio Speech Prep & Anti-Hallucination Gate', () {
    test('Rejects pure silence, quiet room hum, and flat fan noise', () {
      final pureZero = Float32List(48000);
      expect(RocVoiceCaptureEngine.prepareSpeechForAsr(pureZero), isEmpty);

      final rng = Random(7);
      final quietRoom = Float32List.fromList(
        List<double>.generate(48000, (_) => (rng.nextDouble() * 2 - 1) * 0.004),
      );
      expect(RocVoiceCaptureEngine.prepareSpeechForAsr(quietRoom), isEmpty);

      final flatFan = Float32List.fromList(
        List<double>.generate(48000, (_) => (rng.nextDouble() * 2 - 1) * 0.012),
      );
      expect(RocVoiceCaptureEngine.prepareSpeechForAsr(flatFan), isEmpty);
    });

    test('Trims excess silence while preserving opening & trailing speech with micro-dither', () {
      // 1.5s quiet lead + 1.0s clear speech (sine wave @ 440Hz, amp 0.20) + 1.5s quiet trail
      final total = 16000 * 4;
      final audio = Float32List(total);
      final rng = Random(42);
      for (var i = 0; i < total; i++) {
        final noise = (rng.nextDouble() * 2 - 1) * 0.002;
        final speech = (i >= 24000 && i < 40000)
            ? sin(2 * pi * 440 * i / 16000) * 0.20
            : 0.0;
        audio[i] = speech + noise;
      }

      final prepped = RocVoiceCaptureEngine.prepareSpeechForAsr(audio);
      // Should be trimmed shorter than 4.0s (64000) yet > 1.5s (24000) with margins + dither
      expect(prepped.length, greaterThan(24000));
      expect(prepped.length, lessThan(48000));

      // Verify peak is normalized cleanly near 0.72 and never clips
      var peak = 0.0;
      for (final s in prepped) {
        if (s.abs() > peak) peak = s.abs();
      }
      expect(peak, greaterThan(0.55));
      expect(peak, lessThanOrEqualTo(0.95));
    });
  });

  group('Malayalam & Universal 200+ Language Transcript Normalization', () {
    test('Cleans Malayalam CTC quirks and separates chained questions faithfully', () {
      expect(
        RocVoiceCaptureEngine.cleanMalayalamTranscript('സുഖമാണോ കേള്ക്കുന്നുണ്ടോ'),
        equals('സുഖമാണോ? കേൾക്കുന്നുണ്ടോ?'),
      );
      expect(
        RocVoiceCaptureEngine.cleanMalayalamTranscript('സുഖംാണോ'),
        equals('സുഖമാണോ?'),
      );
      expect(
        RocVoiceCaptureEngine.cleanMalayalamTranscript('ോ സുഖമാണോ'),
        equals('സുഖമാണോ?'),
      );
      expect(
        RocVoiceCaptureEngine.cleanMalayalamTranscript('ഹലോ ഹലോ'),
        equals('ഹലോ ഹലോ'),
      );
      expect(
        RocVoiceCaptureEngine.cleanMalayalamTranscript('ഞാന് ഇപ്പോൾ ഓഫീസൽ എത്തും'),
        equals('ഞാൻ ഇപ്പോൾ ഓഫീസിൽ എത്തും'),
      );
    });

    test('Repairs cross-Indic script drift in Universal Omnilingual output', () {
      // Telugu phonetic script emitted for Malayalam -> cleanly mapped to Malayalam script
      final mlFixed = RocVoiceCaptureEngine.normalizeOmnilingualTranscript(
        'సుక మానో కేల్కునుండో',
        'ml',
      );
      expect(RegExp(r'[\u0C00-\u0C7F]').hasMatch(mlFixed), isFalse);
      expect(RegExp(r'[\u0D00-\u0D7F]').hasMatch(mlFixed), isTrue);

      // Pure Tamil passes through cleanly in Tamil script
      final taFixed = RocVoiceCaptureEngine.normalizeOmnilingualTranscript(
        'வணக்கம் எப்படி இருக்கிறீர்கள்',
        'ta',
      );
      expect(taFixed, equals('வணக்கம் எப்படி இருக்கிறீர்கள்'));
    });

    test('Non-Apple catalog languages advertise Universal AI Voice support', () {
      final ta = RocLanguageCatalog.byCode('ta');
      final te = RocLanguageCatalog.byCode('te');
      expect(ta.voiceCapabilityBadge, contains('Universal AI Voice'));
      expect(te.voiceCapabilityBadge, contains('Universal AI Voice'));
    });
  });

  group('Voice Screen UI Cleanliness & Faithful Default Verification', () {
    testWidgets('Voice header has ZERO stray 209+ badge and defaults to Natural mode', (tester) async {
      final db = RocDatabase.inMemoryForTest();
      addTearDown(db.close);

      await tester.pumpWidget(
        ProviderScope(
          overrides: [rocDatabaseProvider.overrideWithValue(db)],
          child: MaterialApp(
            theme: WarmEditorialTheme.light(),
            home: const LiveDictationScreen(embeddedInTab: true),
          ),
        ),
      );
      await tester.pumpAndSettle();

      // Header shows RocType cleanly with NO random "209+" number badge!
      expect(find.text('RocType'), findsOneWidget);
      expect(find.text('${RocLanguageCatalog.count}+'), findsNothing);
      expect(find.text('209+'), findsNothing);

      // Default style chip is Natural (frosted glass chip with custom vector icon)
      expect(find.text('Natural'), findsOneWidget);
      final naturalChip = tester.widget<RocStyleGlassChip>(
        find.ancestor(
          of: find.text('Natural'),
          matching: find.byType(RocStyleGlassChip),
        ),
      );
      expect(naturalChip.selected, isTrue);
      expect(naturalChip.iconKind, equals(RocVectorIconKind.naturalWave));
    });
  });
}
