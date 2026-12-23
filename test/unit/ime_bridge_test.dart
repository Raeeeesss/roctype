import 'package:drift/drift.dart' show driftRuntimeOptions;
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/database/roc_database.dart';
import 'package:roc_type/core/security/privacy_guard.dart';
import 'package:roc_type/features/gec_rewriter/roc_polish_pipeline.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/memory_engine/roc_memory_retriever.dart';
import 'package:roc_type/features/translation/roc_translation_service.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

void main() {
  TestWidgetsFlutterBinding.ensureInitialized();

  group('Android & iOS Native Keyboard IPC Bridge Verification', () {
    late RocDatabase db;
    late RocMemoryRetriever retriever;
    late RocPolishPipeline pipeline;
    late RocVoiceCaptureEngine voiceEngine;

    setUp(() async {
      driftRuntimeOptions.dontWarnAboutMultipleDatabases = true;
      db = RocDatabase.inMemoryForTest();
      retriever = RocMemoryRetriever(db);
      await db.upsertVocabularyTerm(
        canonicalTerm: 'Teqrix',
        category: VocabCategory.company,
        phoneticCues: const <String>['tech rix'],
      );
      await retriever.refreshIndex();
      pipeline = RocPolishPipeline(database: db, memoryRetriever: retriever);
      voiceEngine = RocVoiceCaptureEngine();
      RocShareAndKeyboardService(pipeline, voiceEngine);
    });

    tearDown(() async {
      await voiceEngine.dispose();
      await db.close();
    });

    test('polishFromIme rewrites broken IME speech & applies host-app memory', () async {
      const codec = StandardMethodCodec();
      final encodedCall = codec.encodeMethodCall(
        const MethodCall(
          'polishFromIme',
          <String, dynamic>{
            'rawText': 'please revert back to tech rix today morning',
            'tone': 'EXECUTIVE',
            'hostPackage': 'com.google.android.gm',
            'androidInputType': PrivacyGuard.typeClassText,
            'androidImeOptions': 0,
          },
        ),
      );

      ByteData? responseBytes;
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        RocConstants.methodChannelIme,
        encodedCall,
        (data) => responseBytes = data,
      );

      final decoded =
          codec.decodeEnvelope(responseBytes!) as Map<Object?, Object?>;
      expect(decoded['blockedByPrivacyGuard'], isFalse);
      final polished = decoded['polishedText'] as String;
      expect(polished, contains('Teqrix'));
      expect(polished, contains('this morning'));
      expect(polished.toLowerCase(), isNot(contains('revert back')));
    });

    test('polishFromIme hard-blocks Android password InputType bitmask', () async {
      const codec = StandardMethodCodec();
      final encodedCall = codec.encodeMethodCall(
        const MethodCall(
          'polishFromIme',
          <String, dynamic>{
            'rawText': 'SecretPass123',
            'tone': 'EXECUTIVE',
            'hostPackage': 'com.bank.app',
            'androidInputType': PrivacyGuard.typeClassText |
                PrivacyGuard.typeTextVariationPassword,
            'androidImeOptions': 0,
          },
        ),
      );

      ByteData? responseBytes;
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        RocConstants.methodChannelIme,
        encodedCall,
        (data) => responseBytes = data,
      );

      final decoded =
          codec.decodeEnvelope(responseBytes!) as Map<Object?, Object?>;
      expect(decoded['blockedByPrivacyGuard'], isTrue);
      expect(decoded['polishedText'], isEmpty);
    });

    test('Minimal-edit regression: "I\'m not able to come today" NEVER adds fever or office', () async {
      const codec = StandardMethodCodec();
      final encodedCall = codec.encodeMethodCall(
        const MethodCall(
          'polishFromIme',
          <String, dynamic>{
            'rawText': "I'm not able to come today",
            'tone': 'EXECUTIVE',
            'hostPackage': 'com.apple.MobileSMS',
            'androidInputType': PrivacyGuard.typeClassText,
            'androidImeOptions': 0,
          },
        ),
      );

      ByteData? responseBytes;
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        RocConstants.methodChannelIme,
        encodedCall,
        (data) => responseBytes = data,
      );

      final decoded =
          codec.decodeEnvelope(responseBytes!) as Map<Object?, Object?>;
      final polished = decoded['polishedText'] as String;
      expect(polished, equals("I'm not able to come today."));
      expect(polished.toLowerCase(), isNot(contains('fever')));
      expect(polished.toLowerCase(), isNot(contains('office')));
    });

    test('Multilingual native-script invariant: Malayalam & Hindi stay in spoken language', () async {
      const codec = StandardMethodCodec();
      for (final nativeUtterance in const <String>[
        'ഞാൻ ഇന്ന് വരാൻ കഴിയില്ല',
        'मैं आज नहीं आ पाऊंगा',
        'நான் இன்று வர முடியாது',
      ]) {
        final encodedCall = codec.encodeMethodCall(
          MethodCall(
            'polishFromIme',
            <String, dynamic>{
              'rawText': nativeUtterance,
              'tone': 'EXECUTIVE',
              'androidInputType': PrivacyGuard.typeClassText,
            },
          ),
        );

        ByteData? responseBytes;
        await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
            .handlePlatformMessage(
          RocConstants.methodChannelIme,
          encodedCall,
          (data) => responseBytes = data,
        );

        final decoded =
            codec.decodeEnvelope(responseBytes!) as Map<Object?, Object?>;
        final polished = decoded['polishedText'] as String;
        expect(polished, equals(nativeUtterance));
      }
    });

    test('Conversational English polish: "hello good morning how\'s the day" -> faithful natural English', () async {
      const codec = StandardMethodCodec();
      final encodedCall = codec.encodeMethodCall(
        const MethodCall(
          'polishFromIme',
          <String, dynamic>{
            'rawText': "hello good morning how's the day",
            'tone': 'EXECUTIVE',
            'androidInputType': PrivacyGuard.typeClassText,
          },
        ),
      );

      ByteData? responseBytes;
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        RocConstants.methodChannelIme,
        encodedCall,
        (data) => responseBytes = data,
      );

      final decoded =
          codec.decodeEnvelope(responseBytes!) as Map<Object?, Object?>;
      final polished = decoded['polishedText'] as String;
      expect(polished, equals("Hello, good morning! How's your day going?"));
    });

    test('Malayalam stutter cleanup keeps pure Malayalam script untouched', () async {
      const codec = StandardMethodCodec();
      final encodedCall = codec.encodeMethodCall(
        const MethodCall(
          'polishFromIme',
          <String, dynamic>{
            'rawText': 'ഞാൻ ഞാൻ ഇന്ന് വരാൻ കഴിയില്ല',
            'tone': 'EXECUTIVE',
            'androidInputType': PrivacyGuard.typeClassText,
          },
        ),
      );

      ByteData? responseBytes;
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        RocConstants.methodChannelIme,
        encodedCall,
        (data) => responseBytes = data,
      );

      final decoded =
          codec.decodeEnvelope(responseBytes!) as Map<Object?, Object?>;
      final polished = decoded['polishedText'] as String;
      expect(polished, equals('ഞാൻ ഇന്ന് വരാൻ കഴിയില്ല'));
    });

    test('Smart AI greeting elevation: "hello good morning" adds warm greeting without fake excuses', () async {
      const codec = StandardMethodCodec();
      final encodedCall = codec.encodeMethodCall(
        const MethodCall(
          'polishFromIme',
          <String, dynamic>{
            'rawText': 'hello good morning',
            'tone': 'EXECUTIVE',
            'androidInputType': PrivacyGuard.typeClassText,
          },
        ),
      );

      ByteData? responseBytes;
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        RocConstants.methodChannelIme,
        encodedCall,
        (data) => responseBytes = data,
      );

      final decoded =
          codec.decodeEnvelope(responseBytes!) as Map<Object?, Object?>;
      final polished = decoded['polishedText'] as String;
      expect(
        polished,
        equals('Hello, good morning! Hope you have a wonderful day ahead.'),
      );
    });

    test('Smart AI Malayalam greeting elevation stays pure Malayalam', () async {
      const codec = StandardMethodCodec();
      final encodedCall = codec.encodeMethodCall(
        const MethodCall(
          'polishFromIme',
          <String, dynamic>{
            'rawText': 'നമസ്കാരം',
            'tone': 'EXECUTIVE',
            'androidInputType': PrivacyGuard.typeClassText,
          },
        ),
      );

      ByteData? responseBytes;
      await TestDefaultBinaryMessengerBinding.instance.defaultBinaryMessenger
          .handlePlatformMessage(
        RocConstants.methodChannelIme,
        encodedCall,
        (data) => responseBytes = data,
      );

      final decoded =
          codec.decodeEnvelope(responseBytes!) as Map<Object?, Object?>;
      final polished = decoded['polishedText'] as String;
      expect(
        polished,
        equals('നമസ്കാരം! സുഖമാണെന്ന് കരുതുന്നു, നല്ലൊരു ദിവസം ആശംസിക്കുന്നു.'),
      );
    });

    test('RocTranslationService same-language passthrough returns exact text', () async {
      final service = RocTranslationService();
      final res = await service.translate(
        text: 'എനിക്ക് ഇന്ന് വരാൻ കഴിയില്ല',
        target: RocTranslateTarget.sameLanguage,
      );
      expect(res.didTranslate, isFalse);
      expect(res.translatedText, equals('എനിക്ക് ഇന്ന് വരാൻ കഴിയില്ല'));
    });
  });
}
