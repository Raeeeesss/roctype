import 'dart:convert';
import 'dart:io';

import 'package:crypto/crypto.dart';
import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';
import 'package:path/path.dart' as p;
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/features/gec_rewriter/roc_polish_pipeline.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/memory_engine/memory_providers.dart';
import 'package:roc_type/features/memory_engine/roc_memory_retriever.dart';
import 'package:roc_type/features/paywall/roc_entitlement_service.dart';
import 'package:roc_type/features/settings/offline_model_manager.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Milestone 8: RevenueCat Quota, SHA-256 Resumable Models & Clipboard/WhatsApp', () {
    test('Resumable HTTP 206 Byte-Range download verifies SHA-256 & commits atomically', () async {
      final tempDir = await Directory.systemTemp.createTemp('roc_model_dl_');
      try {
        final fullBytes = utf8.encode('SILERO_VAD_ONNX_WEIGHTS_PAYLOAD_2026_VERIFIED');
        final expectedSha = sha256.convert(fullBytes).toString();

        // Pre-seed a partial 10-byte `.part` file to verify HTTP Range resume!
        final partPath = p.join(tempDir.path, 'test_vad.onnx.part');
        await File(partPath).writeAsBytes(fullBytes.sublist(0, 10));

        String? observedRangeHeader;
        final mockClient = MockClient.streaming((request, bodyStream) async {
          observedRangeHeader = request.headers['Range'];
          final remaining = fullBytes.sublist(10);
          return http.StreamedResponse(
            Stream<List<int>>.value(remaining),
            206,
            contentLength: remaining.length,
          );
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(offlineModelManagerProvider.notifier)
          ..debugOverrideHttpClient(mockClient);

        final spec = OfflineModelPackSpec(
          id: 'silero_vad_v5',
          title: 'Silero VAD Test',
          subtitle: 'Test pack',
          fileName: 'test_vad.onnx',
          sizeLabel: '1 KB',
          downloadUrl: 'https://models.roc.type/test_vad.onnx',
          expectedSha256Hex: expectedSha,
        );

        final ok = await notifier.downloadOrResumePack(
          spec,
          overrideDir: tempDir,
        );

        expect(ok, isTrue);
        expect(observedRangeHeader, equals('bytes=10-'));

        final finalFile = File(p.join(tempDir.path, 'test_vad.onnx'));
        expect(finalFile.existsSync(), isTrue);
        expect(await finalFile.readAsBytes(), equals(fullBytes));
        expect(File(partPath).existsSync(), isFalse);
      } finally {
        await tempDir.delete(recursive: true);
      }
    });

    test('Corrupted SHA-256 model download is rejected and .part file is purged', () async {
      final tempDir = await Directory.systemTemp.createTemp('roc_model_bad_');
      try {
        final mockClient = MockClient.streaming((request, bodyStream) async {
          final tampered = utf8.encode('TAMPERED_WEIGHTS');
          return http.StreamedResponse(
            Stream<List<int>>.value(tampered),
            200,
            contentLength: tampered.length,
          );
        });

        final container = ProviderContainer();
        addTearDown(container.dispose);

        final notifier = container.read(offlineModelManagerProvider.notifier)
          ..debugOverrideHttpClient(mockClient);

        const spec = OfflineModelPackSpec(
          id: 'silero_vad_v5',
          title: 'Silero VAD Tampered',
          subtitle: 'Tampered pack',
          fileName: 'bad_vad.onnx',
          sizeLabel: '1 KB',
          downloadUrl: 'https://models.roc.type/bad_vad.onnx',
          expectedSha256Hex:
              'aaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaaa',
        );

        final ok = await notifier.downloadOrResumePack(
          spec,
          overrideDir: tempDir,
        );

        expect(ok, isFalse);
        expect(File(p.join(tempDir.path, 'bad_vad.onnx')).existsSync(), isFalse);
        expect(
          File(p.join(tempDir.path, 'bad_vad.onnx.part')).existsSync(),
          isFalse,
        );
      } finally {
        await tempDir.delete(recursive: true);
      }
    });

    test('Zero-friction 15 free daily polishes enforce quota and Pro unlocks unlimited', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db = RocDatabase.inMemoryForTest();
      final container = ProviderContainer(
        overrides: [rocDatabaseProvider.overrideWithValue(db)],
      );
      addTearDown(() async {
        container.dispose();
        await db.close();
      });

      final notifier = container.read(rocEntitlementProvider.notifier);
      await notifier.initialize();
      expect(container.read(rocEntitlementProvider).remainingFreeToday, equals(15));
      expect(container.read(rocEntitlementProvider).canPolishNow, isTrue);

      for (var i = 0; i < 15; i++) {
        await db.recordDictation(
          rawSpokenText: 'uhh test $i',
          polishedText: 'Test $i.',
          toneUsed: RocTone.executive,
        );
      }
      await notifier.refreshDailyQuota();

      expect(container.read(rocEntitlementProvider).remainingFreeToday, equals(0));
      expect(container.read(rocEntitlementProvider).canPolishNow, isFalse);

      // Unlocking ROC Type Pro removes the daily cap immediately
      final offers = container.read(rocEntitlementProvider).offers;
      final unlocked = await notifier.purchaseOffer(offers.first);
      expect(unlocked, isTrue);
      expect(container.read(rocEntitlementProvider).isProActive, isTrue);
      expect(container.read(rocEntitlementProvider).canPolishNow, isTrue);
    });

    test('1-Tap Copy Polished Text writes exact string to system Clipboard', () async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      final db = RocDatabase.inMemoryForTest();
      addTearDown(db.close);

      String? copiedText;
      TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .setMockMethodCallHandler(SystemChannels.platform, (call) async {
        if (call.method == 'Clipboard.setData') {
          final map = call.arguments as Map<dynamic, dynamic>;
          copiedText = map['text'] as String?;
        }
        return null;
      });

      final voice = RocVoiceCaptureEngine();
      addTearDown(voice.dispose);
      final service = RocShareAndKeyboardService(
        RocPolishPipeline(
          database: db,
          memoryRetriever: RocMemoryRetriever(db),
        ),
        voice,
      );
      await service.copyPolishedText(
        'Good morning Sir, I will complete all pending work this afternoon.',
      );

      expect(
        copiedText,
        equals(
          'Good morning Sir, I will complete all pending work this afternoon.',
        ),
      );
    });
  });
}
