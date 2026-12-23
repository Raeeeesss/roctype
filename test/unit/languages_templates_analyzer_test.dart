import 'package:flutter_test/flutter_test.dart';
import 'package:roc_type/core/constants/roc_language_catalog.dart';
import 'package:roc_type/features/templates/roc_template_generator.dart';
import 'package:roc_type/features/templates/roc_writing_analyzer.dart';
import 'package:roc_type/features/translation/roc_translation_service.dart';

void main() {
  group('170+ Global Language Catalog Verification', () {
    test('Contains > 165 real languages with zero duplicate ISO codes', () {
      expect(RocLanguageCatalog.count, greaterThanOrEqualTo(165));

      final seenIso = <String>{};
      for (final entry in RocLanguageCatalog.all) {
        final key = entry.isoCode.toLowerCase();
        expect(seenIso.add(key), isTrue, reason: 'Duplicate ISO code: $key');
        expect(entry.englishName.trim(), isNotEmpty);
        expect(entry.nativeName.trim(), isNotEmpty);
        expect(entry.bcp47Tag.trim(), isNotEmpty);
      }
    });

    test('Search resolves Malayalam, Hindi, Arabic, Spanish, Japanese & Tamil', () {
      expect(RocLanguageCatalog.search('malayalam').first.isoCode, equals('ml'));
      expect(RocLanguageCatalog.search('മലയാളം').first.isoCode, equals('ml'));
      expect(RocLanguageCatalog.search('hindi').first.isoCode, equals('hi'));
      expect(RocLanguageCatalog.search('spanish').first.isoCode, equals('es'));
      expect(RocLanguageCatalog.search('japanese').first.isoCode, equals('ja'));
      expect(RocLanguageCatalog.search('tamil').first.isoCode, equals('ta'));
      expect(RocLanguageCatalog.byCode('ml').offlineBuiltIn, isTrue);
    });
  });

  group('AI Text Analyzer & Multi-Style Enhancer Verification', () {
    test('Detects native scripts & scores clarity accurately', () {
      final mlReport = RocWritingAnalyzer.analyze(
        displayText: 'നമസ്കാരം! നിങ്ങൾക്ക് നല്ലൊരു ദിവസം ആശംസിക്കുന്നു.',
      );
      expect(mlReport.detectedScriptLanguage, contains('Malayalam'));
      expect(mlReport.toneLabel, equals('Warm & Courteous'));
      expect(mlReport.clarityScore, greaterThanOrEqualTo(80));

      final enReport = RocWritingAnalyzer.analyze(
        displayText: 'Hello, good morning! Hope you have a wonderful day ahead.',
        rawOriginal: 'uh hello good morning',
      );
      expect(enReport.detectedScriptLanguage, contains('English'));
      expect(enReport.wordCount, equals(10));
      expect(
        enReport.improvementsApplied.any((s) => s.contains('filler')),
        isTrue,
      );
    });

    test('Professional & Expand styles elevate text without inventing fever/office', () {
      final pro = RocWritingAnalyzer.enhance(
        text: "I'm not able to come today",
        style: RocEnhanceStyle.professional,
      );
      expect(pro, contains('will not be able to attend today'));
      expect(pro.toLowerCase(), isNot(contains('fever')));
      expect(pro.toLowerCase(), isNot(contains('office')));

      final greeting = RocWritingAnalyzer.enhance(
        text: 'hello good morning',
        style: RocEnhanceStyle.smartAi,
      );
      expect(
        greeting,
        equals('Hello, good morning! Hope you have a wonderful day ahead.'),
      );

      final expanded = RocWritingAnalyzer.enhance(
        text: 'please review the proposal',
        style: RocEnhanceStyle.expand,
      );
      expect(expanded, contains('Hello,'));
      expect(expanded, contains('Best regards,'));
    });

    test('Fixes Indian-English v/w ASR confusion ("wise typing" -> "voice typing")', () {
      final fixed = RocWritingAnalyzer.enhance(
        text: 'please check my wise typing and send a wise note',
        style: RocEnhanceStyle.cleanOnly,
      );
      expect(fixed.toLowerCase(), contains('voice typing'));
      expect(fixed.toLowerCase(), contains('voice note'));
      expect(fixed.toLowerCase(), isNot(contains('wise')));
    });
  });

  group('12 AI Email & Message Templates Studio Verification', () {
    test('All 12 templates generate polished ready-to-send outputs', () {
      expect(RocTemplateLibrary.templates.length, equals(12));

      for (final tmpl in RocTemplateLibrary.templates) {
        final out = RocTemplateLibrary.generate(
          template: tmpl,
          rawBrief: tmpl.sampleBrief,
          recipientName: 'Sarah',
          senderName: 'Alex',
          style: RocEnhanceStyle.professional,
        );
        expect(out.body.trim(), isNotEmpty);
        expect(out.fullCopyText.trim(), isNotEmpty);
        if (tmpl.isEmail) {
          expect(out.subject, isNotNull);
          expect(out.fullCopyText, startsWith('Subject: '));
          expect(out.body, contains('Sarah'));
          expect(out.body, contains('Alex'));
        }
      }
    });

    test('RocTranslationService handles 176+ ISO same-language passthrough', () async {
      final svc = RocTranslationService();
      final res = await svc.translateToIsoCode(
        text: 'Hello, good morning!',
        targetIsoCode: 'same',
      );
      expect(res.didTranslate, isFalse);
      expect(res.translatedText, equals('Hello, good morning!'));
    });
  });
}
