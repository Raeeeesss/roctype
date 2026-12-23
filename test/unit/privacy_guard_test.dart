import 'package:flutter_test/flutter_test.dart';
import 'package:roc_type/core/security/privacy_guard.dart';

void main() {
  group('PrivacyGuard Android InputType & Sensitive Field Shield', () {
    test('Blocks voice, memory, and history on TYPE_TEXT_VARIATION_PASSWORD', () {
      final decision = PrivacyGuard.evaluate(
        androidInputType:
            PrivacyGuard.typeClassText | PrivacyGuard.typeTextVariationPassword,
      );
      expect(decision.isSensitiveField, isTrue);
      expect(decision.allowVoiceCapture, isFalse);
      expect(decision.allowMemoryLearning, isFalse);
      expect(decision.allowHistoryPersistence, isFalse);
    });

    test('Blocks voice, memory, and history on TYPE_TEXT_VARIATION_VISIBLE_PASSWORD', () {
      final decision = PrivacyGuard.evaluate(
        androidInputType: PrivacyGuard.typeClassText |
            PrivacyGuard.typeTextVariationVisiblePassword,
      );
      expect(decision.isSensitiveField, isTrue);
      expect(decision.allowVoiceCapture, isFalse);
      expect(decision.allowMemoryLearning, isFalse);
      expect(decision.allowHistoryPersistence, isFalse);
    });

    test('Blocks voice, memory, and history on TYPE_TEXT_VARIATION_WEB_PASSWORD', () {
      final decision = PrivacyGuard.evaluate(
        androidInputType: PrivacyGuard.typeClassText |
            PrivacyGuard.typeTextVariationWebPassword,
      );
      expect(decision.isSensitiveField, isTrue);
      expect(decision.allowVoiceCapture, isFalse);
      expect(decision.allowMemoryLearning, isFalse);
      expect(decision.allowHistoryPersistence, isFalse);
    });

    test('Blocks voice, memory, and history on TYPE_NUMBER_VARIATION_PASSWORD (PIN)', () {
      final decision = PrivacyGuard.evaluate(
        androidInputType: PrivacyGuard.typeClassNumber |
            PrivacyGuard.typeNumberVariationPassword,
      );
      expect(decision.isSensitiveField, isTrue);
      expect(decision.allowVoiceCapture, isFalse);
      expect(decision.allowMemoryLearning, isFalse);
      expect(decision.allowHistoryPersistence, isFalse);
    });

    test('Blocks personalized learning on IME_FLAG_NO_PERSONALIZED_LEARNING', () {
      final decision = PrivacyGuard.evaluate(
        androidInputType: PrivacyGuard.typeClassText,
        androidImeOptions: PrivacyGuard.imeFlagNoPersonalizedLearning,
      );
      expect(decision.allowVoiceCapture, isTrue);
      expect(decision.allowMemoryLearning, isFalse);
      expect(decision.allowHistoryPersistence, isFalse);
    });

    test('Blocks memory and history on OTP or 16-digit card numbers in speech', () {
      final otpDecision = PrivacyGuard.evaluate(
        candidateTranscript: 'my otp is 482910 do not share',
      );
      expect(otpDecision.isSensitiveField, isTrue);
      expect(otpDecision.allowMemoryLearning, isFalse);
      expect(otpDecision.allowHistoryPersistence, isFalse);

      final cardDecision = PrivacyGuard.evaluate(
        candidateTranscript: 'card number 4532 8910 2234 9901',
      );
      expect(cardDecision.isSensitiveField, isTrue);
      expect(cardDecision.allowMemoryLearning, isFalse);
      expect(cardDecision.allowHistoryPersistence, isFalse);
    });

    test('Allows normal text variations (email body, multiline chat, short message)', () {
      // TYPE_CLASS_TEXT | TYPE_TEXT_VARIATION_SHORT_MESSAGE (0x40)
      final chatDecision = PrivacyGuard.evaluate(
        androidInputType: PrivacyGuard.typeClassText | 0x00000040,
      );
      expect(chatDecision.isSensitiveField, isFalse);
      expect(chatDecision.allowVoiceCapture, isTrue);
      expect(chatDecision.allowMemoryLearning, isTrue);
      expect(chatDecision.allowHistoryPersistence, isTrue);
    });
  });
}
