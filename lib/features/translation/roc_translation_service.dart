import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:http/http.dart' as http;
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/constants/roc_language_catalog.dart';
import 'package:roc_type/features/gec_rewriter/deterministic_sgec_engine.dart';
import 'package:roc_type/features/memory_engine/roc_dialect_comfort_memory.dart';

/// Quick output translation targets (in addition to ANY of the 200+ ISO codes!).
enum RocTranslateTarget {
  sameLanguage('same', 'Same Language', 'Same'),
  english('en', 'Translate → English', '→ EN'),
  malayalam('ml', 'Translate → മലയാളം', '→ മലയാളം'),
  hindi('hi', 'Translate → हिन्दी', '→ हिन्दी'),
  arabic('ar', 'Translate → العربية', '→ عربي');

  const RocTranslateTarget(this.isoCode, this.displayLabel, this.shortPillLabel);

  final String isoCode;
  final String displayLabel;
  final String shortPillLabel;

  bool get isTranslationActive => this != RocTranslateTarget.sameLanguage;
}

final class RocTranslationResult {
  const RocTranslationResult({
    required this.translatedText,
    required this.didTranslate,
    required this.targetIsoCode,
    required this.targetDisplayName,
    this.detectedSourceIso,
    this.usedOfflineFallback = false,
    this.errorMessage,
  });

  final String translatedText;
  final bool didTranslate;
  final String targetIsoCode;
  final String targetDisplayName;
  final String? detectedSourceIso;
  final bool usedOfflineFallback;
  final String? errorMessage;
}

/// Production **209+ Languages Context-Aware Translation Service** for **RocType**.
///
/// Built on empirical NMT + CHI bilingual writing findings:
/// 1. **Pre-Translation Self-Repair & Stutter Pre-Cleaning:** Prevents spoken repairs
///    (`"ER Business, no year ERA Business solution solutions"`) from translating literally.
/// 2. **Named-Entity & Brand Acronym Placeholder Masking:** Protects Personal Dictionary
///    terms, company names (`ERE Business Solutions`, `HDFC Bank`, `RocType`), and
///    acronyms across NMT so brand names are never dropped or mangled.
/// 3. **Temporal & Cultural Greeting Idiom Guard:** Corrects NMT mistranslations such as
///    English `"Good evening"` -> Malayalam `"ശുഭരാത്രി"` (*Good night*) into `"ശുഭസായാഹ്നം"`.
/// 4. **4-Tier 100% Free Cascade:** Google GTX -> Open-Source Lingva -> MyMemory -> Offline Phrasebook.
final class RocTranslationService {
  RocTranslationService({http.Client? httpClient})
      : _client = httpClient ?? http.Client();

  final http.Client _client;
  static const DeterministicSgecEngine _sgec = DeterministicSgecEngine();

  static const Set<String> _commonUppercaseNonEntities = <String>{
    'AM', 'PM', 'OK', 'HI', 'NO', 'IT', 'US', 'IN', 'ON', 'AT', 'TO', 'BY',
    'OR', 'IF', 'SO', 'DO', 'GO', 'MY', 'WE', 'HE', 'ME', 'BE', 'IS', 'AS',
    'UP', 'AN', 'OF', 'TV', 'ID',
  };

  static const Map<String, Map<String, String>> _offlinePhrasebook =
      <String, Map<String, String>>{
    'hello good morning': <String, String>{
      'ml': 'ഹലോ, സുപ്രഭാതം! നിങ്ങൾക്ക് നല്ലൊരു ദിവസം ആശംസിക്കുന്നു.',
      'hi': 'नमस्ते, सुप्रभात! आपका दिन शुभ हो।',
      'ar': 'مرحباً، صباح الخير! أتمنى لك يوماً رائعاً.',
      'ta': 'வணக்கம், காலை வணக்கம்! உங்களுக்கு இனிய நாள் அமையட்டும்.',
      'es': '¡Hola, buenos días! Espero que tengas un día maravilloso.',
      'fr': 'Bonjour ! Je vous souhaite une merveilleuse journée.',
      'de': 'Hallo, guten Morgen! Ich wünsche Ihnen einen wunderbaren Tag.',
      'ja': 'おはようございます！素晴らしい一日になりますように。',
      'en': 'Hello, good morning! Hope you have a wonderful day ahead.',
    },
    'hello good evening': <String, String>{
      'ml': 'ഹലോ, ശുഭസായാഹ്നം!',
      'hi': 'नमस्ते, शुभ संध्या!',
      'ar': 'مرحباً، مساء الخير!',
      'ta': 'வணக்கம், மாலை வணக்கம்!',
      'te': 'నమస్కారం, శుభ సాయంత్రం!',
      'kn': 'ನಮಸ್ಕಾರ, ಶುಭ ಸಂಜೆ!',
      'en': 'Hello, good evening!',
    },
    'good evening': <String, String>{
      'ml': 'ശുഭസായാഹ്നം!',
      'hi': 'शुभ संध्या!',
      'ar': 'مساء الخير!',
      'ta': 'மாலை வணக்கம்!',
      'te': 'శుభ సాయంత్రం!',
      'kn': 'ಶುಭ ಸಂಜೆ!',
      'en': 'Good evening!',
    },
    'good morning': <String, String>{
      'ml': 'സുപ്രഭാതം! നിങ്ങൾക്ക് നല്ലൊരു ദിവസം ആശംസിക്കുന്നു.',
      'hi': 'सुप्रभात! आपका दिन मंगलमय हो।',
      'ar': 'صباح الخير! أتمنى لك يوماً سعيداً.',
      'es': '¡Buenos días! Espero que tengas un gran día.',
      'fr': 'Bonjour ! Passez une excellente journée.',
      'en': 'Good morning! Hope you have a wonderful day ahead.',
    },
    'how are you': <String, String>{
      'ml': 'സുഖമാണോ?',
      'hi': 'आप कैसे हैं?',
      'ar': 'كيف حالك؟',
      'ta': 'நீங்கள் எப்படி இருக்கிறீர்கள்?',
      'es': '¿Cómo estás?',
      'fr': 'Comment allez-vous ?',
      'en': 'How are you doing?',
    },
    'thank you': <String, String>{
      'ml': 'വളരെയധികം നന്ദി!',
      'hi': 'बहुत-बहुत धन्यवाद!',
      'ar': 'شكراً جزيلاً!',
      'ta': 'மிக்க நன்றி!',
      'es': '¡Muchas gracias!',
      'fr': 'Merci beaucoup !',
      'en': 'Thank you so much!',
    },
    "i'm not able to come today": <String, String>{
      'ml': 'എനിക്ക് ഇന്ന് വരാൻ കഴിയില്ല.',
      'hi': 'मैं आज नहीं आ पाऊँगा।',
      'ar': 'لن أتمكن من الحضور اليوم.',
      'ta': 'என்னால் இன்று வர முடியாது.',
      'es': 'No podré asistir hoy.',
      'fr': 'Je ne pourrai pas venir aujourd\'hui.',
      'en': "I'm not able to come today.",
    },
    'ഞാൻ ഇന്ന് വരാൻ കഴിയില്ല': <String, String>{
      'en': "I won't be able to come today.",
      'hi': 'मैं आज नहीं आ पाऊँगा।',
      'ar': 'لن أتمكن من الحضور اليوم.',
      'ta': 'என்னால் இன்று வர முடியாது.',
    },
    'എനിക്ക് ഇന്ന് വരാൻ കഴിയില്ല': <String, String>{
      'en': "I won't be able to come today.",
      'hi': 'मैं आज नहीं आ पाऊँगा।',
      'ar': 'لن أتمكن من الحضور اليوم.',
    },
    'സുഖമാണോ': <String, String>{
      'en': 'How are you?',
      'hi': 'आप कैसे हैं?',
      'ar': 'كيف حالك؟',
    },
    'സുഖമല്ലേ': <String, String>{
      'en': 'Doing well, right?',
      'hi': 'आप ठीक हैं न?',
      'ar': 'أنت بخير، أليس كذلك؟',
      'ta': 'நலமாக இருக்கிறீர்கள் அல்லவா?',
    },
    'എന്താണ് പാട്': <String, String>{
      'en': 'How are things going?',
      'hi': 'क्या हाल-चाल है?',
      'ar': 'كيف تسير الأمور؟',
      'ta': 'எப்படி போகிறது?',
    },
    'എന്തൊക്കെയുണ്ട് വിശേഷം': <String, String>{
      'en': "How are things? What's new?",
      'hi': 'क्या हाल-चाल है? क्या नया है?',
      'ar': 'كيف تسير الأمور؟ ما الجديد؟',
      'ta': 'எப்படி போகிறது? என்ன விசேஷം?',
    },
    'എന്താ പാട്': <String, String>{
      'en': "What's up? How are things going?",
      'hi': 'क्या हाल है?',
      'ar': 'شو الأخبار؟',
      'ta': 'என்ன விஷயம்? எப்படி போகிறது?',
    },
    'എന്താണ് പാട് സുഖമല്ലേ': <String, String>{
      'en': 'How are things going? Doing well, right?',
      'hi': 'क्या हाल-चाल है? आप ठीक हैं न?',
      'ar': 'كيف تسير الأمور؟ أنت بخير، أليس كذلك؟',
      'ta': 'எப்படி போகிறது? நலமாக இருக்கிறீர்கள் அல்லவா?',
    },
    'അത് ഇത്': <String, String>{
      'en': 'This and that.',
      'hi': 'यह और वह।',
      'ar': 'هذا وذاك.',
      'ta': 'அதுவும் இதுவும்.',
    },
    'സീനില്ല': <String, String>{
      'en': 'No problem at all.',
      'hi': 'कोई बात नहीं।',
      'ar': 'لا مشكلة على الإطلاق.',
      'ta': 'எந்த பிரச்சனையும் இல்லை.',
    },
    'നമസ്കാരം': <String, String>{
      'en': 'Hello! Hope you are doing well.',
      'hi': 'नमस्ते! आशा है आप ठीक होंगे।',
      'ar': 'مرحباً! أتمنى أن تكون بخير.',
    },
  };

  /// Convenience wrapper accepting `RocTranslateTarget`.
  Future<RocTranslationResult> translate({
    required String text,
    required RocTranslateTarget target,
    RocVoiceLanguage? sourceLanguage,
    List<String> protectedEntities = const <String>[],
  }) {
    return translateToIsoCode(
      text: text,
      targetIsoCode: target.isoCode,
      sourceIsoCode: sourceLanguage != null &&
              sourceLanguage != RocVoiceLanguage.auto
          ? sourceLanguage.whisperCode
          : 'auto',
      protectedEntities: protectedEntities,
    );
  }

  /// Translates `text` into ANY of the 209+ languages in `RocLanguageCatalog`.
  /// Pass `targetIsoCode = 'same'` for zero-latency passthrough.
  Future<RocTranslationResult> translateToIsoCode({
    required String text,
    required String targetIsoCode,
    String sourceIsoCode = 'auto',
    List<String> protectedEntities = const <String>[],
  }) async {
    final trimmed = text.trim();
    final cleanTarget = targetIsoCode.trim();
    if (trimmed.isEmpty ||
        cleanTarget.isEmpty ||
        cleanTarget.toLowerCase() == 'same') {
      return RocTranslationResult(
        translatedText: trimmed,
        didTranslate: false,
        targetIsoCode: 'same',
        targetDisplayName: 'Same Language',
      );
    }

    final targetEntry = RocLanguageCatalog.byCode(cleanTarget);
    final sl = sourceIsoCode.trim().isEmpty ? 'auto' : sourceIsoCode.trim();

    // Step 1: Pre-clean single-line spoken English stutters & self-repairs BEFORE NMT
    // (preserves multi-line structured emails untouched!) AND resolve regional dialectal
    // comfort-zone idioms ("എന്താണ് പാട്, സുഖമല്ലേ, അത് ഇത്") by real human meaning!
    final preCleaned = _preCleanSourceBeforeTranslation(trimmed);
    final preparedSource =
        RocDialectComfortMemory.prepareColloquialForTranslation(
      preCleaned,
      sourceIso: sl,
      targetIso: targetEntry.isoCode,
    );

    // Fast-path: if a regional comfort-zone Indic idiom ("എന്താണ് പാട്? സുഖമല്ലേ?")
    // was 100% resolved into natural English by RocDialectComfortMemory when
    // translating to English, return immediately with zero literal NMT distortion!
    if (targetEntry.isoCode.toLowerCase() == 'en' &&
        RegExp(r'[\u0900-\u0D7F]').hasMatch(trimmed) &&
        !DeterministicSgecEngine.containsNativeNonLatinScript(preparedSource)) {
      return RocTranslationResult(
        translatedText: preparedSource,
        didTranslate: true,
        targetIsoCode: targetEntry.isoCode,
        targetDisplayName: targetEntry.nativeName,
        detectedSourceIso: sl == 'auto' ? 'ml' : sl,
      );
    }

    // Step 2: Protect Named Entities, Personal Dictionary brands & Company Acronyms
    final entityVault = <String, String>{};
    final maskedQuery = _maskEntitiesForTranslation(
      preparedSource,
      targetIso: targetEntry.isoCode,
      explicitEntities: protectedEntities,
      vault: entityVault,
    );

    // Tier 1: Google Translate GTX Endpoint (209+ languages, preserves newlines)
    try {
      final uri = Uri.https(
        'translate.googleapis.com',
        '/translate_a/single',
        <String, String>{
          'client': 'gtx',
          'sl': sl,
          'tl': targetEntry.isoCode,
          'dt': 't',
          'q': maskedQuery,
        },
      );
      final resp = await _client.get(uri).timeout(const Duration(seconds: 6));
      if (resp.statusCode == 200) {
        final decoded = jsonDecode(utf8.decode(resp.bodyBytes, allowMalformed: true));
        if (decoded is List && decoded.isNotEmpty && decoded.first is List) {
          final buf = StringBuffer();
          for (final seg in decoded.first as List<dynamic>) {
            if (seg is List && seg.isNotEmpty && seg.first is String) {
              buf.write(seg.first as String);
            }
          }
          final detectedSrc = (decoded.length > 2 && decoded[2] is String)
              ? decoded[2] as String
              : null;
          final rawResult = buf.toString().trim();
          if (rawResult.isNotEmpty) {
            final finalized = finalizeTranslatedText(
              rawTranslated: rawResult,
              sourceText: preparedSource,
              targetIso: targetEntry.isoCode,
              entityVault: entityVault,
            );
            return RocTranslationResult(
              translatedText: finalized,
              didTranslate: true,
              targetIsoCode: targetEntry.isoCode,
              targetDisplayName: targetEntry.nativeName,
              detectedSourceIso: detectedSrc,
            );
          }
        }
      }
    } catch (_) {
      // Fall through cleanly to Tier 2 open-source NMT mirror
    }

    // Tier 2: Open-Source Lingva NMT REST Fallback (100% free & keyless)
    try {
      final lingvaSrc = sl == 'auto' ? 'auto' : sl;
      final lingvaTarget = targetEntry.isoCode;
      final uri = Uri.https(
        'lingva.ml',
        '/api/v1/$lingvaSrc/$lingvaTarget/${Uri.encodeComponent(maskedQuery)}',
      );
      final resp = await _client.get(uri).timeout(const Duration(seconds: 5));
      if (resp.statusCode == 200) {
        final map = jsonDecode(utf8.decode(resp.bodyBytes, allowMalformed: true));
        if (map is Map<String, dynamic>) {
          final tr = (map['translation'] as String?)?.trim();
          if (tr != null && tr.isNotEmpty) {
            final finalized = finalizeTranslatedText(
              rawTranslated: tr,
              sourceText: preparedSource,
              targetIso: targetEntry.isoCode,
              entityVault: entityVault,
            );
            return RocTranslationResult(
              translatedText: finalized,
              didTranslate: true,
              targetIsoCode: targetEntry.isoCode,
              targetDisplayName: targetEntry.nativeName,
            );
          }
        }
      }
    } catch (_) {}

    // Tier 3: MyMemory REST API Fallback
    try {
      final src = sl == 'auto' ? 'en' : sl;
      if (src.toLowerCase() != targetEntry.isoCode.toLowerCase()) {
        final uri = Uri.https(
          'api.mymemory.translated.net',
          '/get',
          <String, String>{
            'q': maskedQuery,
            'langpair': '$src|${targetEntry.isoCode}',
          },
        );
        final resp = await _client.get(uri).timeout(const Duration(seconds: 5));
        if (resp.statusCode == 200) {
          final map = jsonDecode(
            utf8.decode(resp.bodyBytes, allowMalformed: true),
          ) as Map<String, dynamic>;
          final data = map['responseData'] as Map<String, dynamic>?;
          final translated = (data?['translatedText'] as String?)?.trim();
          if (translated != null && translated.isNotEmpty) {
            final finalized = finalizeTranslatedText(
              rawTranslated: translated,
              sourceText: preparedSource,
              targetIso: targetEntry.isoCode,
              entityVault: entityVault,
            );
            return RocTranslationResult(
              translatedText: finalized,
              didTranslate: true,
              targetIsoCode: targetEntry.isoCode,
              targetDisplayName: targetEntry.nativeName,
            );
          }
        }
      }
    } catch (_) {}

    // Tier 4: Offline Multilingual Phrasebook Fallback (checks both normalized & raw colloquial keys!)
    final key = preparedSource
        .toLowerCase()
        .replaceAll(RegExp(r'[.,!?]+'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final rawKey = trimmed
        .toLowerCase()
        .replaceAll(RegExp(r'[.,!?]+'), '')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();
    final offlineHit = _offlinePhrasebook[rawKey]?[targetEntry.isoCode] ??
        _offlinePhrasebook[key]?[targetEntry.isoCode];
    if (offlineHit != null) {
      return RocTranslationResult(
        translatedText: offlineHit,
        didTranslate: true,
        targetIsoCode: targetEntry.isoCode,
        targetDisplayName: targetEntry.nativeName,
        usedOfflineFallback: true,
      );
    }

    return RocTranslationResult(
      translatedText: preparedSource,
      didTranslate: false,
      targetIsoCode: targetEntry.isoCode,
      targetDisplayName: targetEntry.nativeName,
      errorMessage:
          'Connect to the internet to translate into ${targetEntry.englishName}.',
    );
  }

  /// Cleans single-utterance spoken repairs & stutters before translation while
  /// keeping multi-line formatted templates/emails intact.
  static String _preCleanSourceBeforeTranslation(String text) {
    if (text.contains('\n') ||
        DeterministicSgecEngine.containsNativeNonLatinScript(text)) {
      return text;
    }
    return _sgec.rewrite(rawSpoken: text, tone: RocTone.warm);
  }

  /// Masks Personal Dictionary terms, brand names (`ERE Business Solutions`,
  /// `HDFC Bank`, `RocType`), and acronyms with invariant tokens so NMT never
  /// drops or mistranslates company names.
  static String _maskEntitiesForTranslation(
    String source, {
    required String targetIso,
    required List<String> explicitEntities,
    required Map<String, String> vault,
  }) {
    // Only mask Latin brand entities when translating INTO non-English languages
    if (targetIso.toLowerCase() == 'en') return source;

    var out = source;
    var counter = 901;

    // 1. Mask explicit Personal Dictionary terms (longest first)
    final sortedExplicit = List<String>.of(explicitEntities)
      ..removeWhere((e) => e.trim().length < 2)
      ..sort((a, b) => b.length.compareTo(a.length));
    for (final term in sortedExplicit) {
      final rx = RegExp('\\b${RegExp.escape(term.trim())}\\b', caseSensitive: false);
      if (rx.hasMatch(out)) {
        final token = 'ZXR${counter++}';
        vault[token] = term.trim();
        out = out.replaceAll(rx, token);
      }
    }

    // 2. Mask Acronym + Organization Names (e.g. "ERE Business Solutions", "ERA Business Solutions", "HDFC Bank")
    final orgPattern = RegExp(
      r'\b[A-Z]{2,6}(?:\s+(?:Business|Solutions?|Technologies|Technology|Systems?|Services?|Enterprises?|Consulting|Group|Labs?|Bank|Global|Media|Motors?|Corp|Corporation|Limited|Ltd|Pvt|Private|Ventures?|Associates?|Software|Digital|Industries)){1,4}\b',
    );
    out = out.replaceAllMapped(orgPattern, (m) {
      final entity = m.group(0)!;
      final token = 'ZXR${counter++}';
      vault[token] = entity;
      return token;
    });

    // 3. Mask CamelCase / PascalCase product brands ("RocType", "WhatsApp", "LinkedIn", "iPhone")
    final camelBrandPattern = RegExp(r'\b[A-Za-z]*[a-z][A-Z][A-Za-z0-9]+\b');
    out = out.replaceAllMapped(camelBrandPattern, (m) {
      final entity = m.group(0)!;
      final token = 'ZXR${counter++}';
      vault[token] = entity;
      return token;
    });

    // 4. Mask standalone 2..6-char uppercase acronyms ("ERE", "GST", "UPI", "OTP")
    final acronymPattern = RegExp(r'\b[A-Z]{2,6}\b');
    out = out.replaceAllMapped(acronymPattern, (m) {
      final acr = m.group(0)!;
      if ( acr.startsWith('ZXR') || _commonUppercaseNonEntities.contains(acr)) {
        return acr;
      }
      final token = 'ZXR${counter++}';
      vault[token] = acr;
      return token;
    });

    return out;
  }

  /// Restores masked brand entities and fixes known NMT temporal/greeting idiom bugs
  /// (such as English `"Good evening"` -> Malayalam `"ശുഭരാത്രി"` instead of `"ശുഭസായാഹ്നം"`).
  static String finalizeTranslatedText({
    required String rawTranslated,
    required String sourceText,
    required String targetIso,
    Map<String, String> entityVault = const <String, String>{},
  }) {
    var out = rawTranslated;
    final iso = targetIso.toLowerCase();
    final lowerSrc = sourceText.toLowerCase();

    // 1. Restore protected entities (case-insensitive token match in case NMT lowercased ZXR901)
    entityVault.forEach((token, entity) {
      if (iso == 'ml') {
        // Fix NMT Malayalam awkward phrasing "ZXR901 എന്നാണ് വിളിക്കുന്നത്" -> "Entity-ൽ നിന്നാണ് വിളിക്കുന്നത്"
        out = out.replaceAll(
          RegExp('$token\\s*എന്നാണ്\\s*വിളിക്കുന്നത്', caseSensitive: false),
          '$entity-ൽ നിന്നാണ് വിളിക്കുന്നത്',
        );
        out = out.replaceAll(
          RegExp('$token\\s*ൽ\\s*നിന്നാണ്', caseSensitive: false),
          '$entity-ൽ നിന്നാണ്',
        );
        out = out.replaceAll(
          RegExp('$token\\s*നിന്നാണ്', caseSensitive: false),
          '$entity-ൽ നിന്നാണ്',
        );
      }
      out = out.replaceAll(RegExp(token, caseSensitive: false), entity);
    });

    // 2. Fix Temporal Greeting Idioms (NMT often maps "Good evening" -> "Good night" in Indic languages!)
    final hasGoodEvening =
        lowerSrc.contains('good evening') && !lowerSrc.contains('good night');
    final hasGoodAfternoon =
        lowerSrc.contains('good afternoon') && !lowerSrc.contains('good night');

    if (hasGoodEvening) {
      switch (iso) {
        case 'ml':
          out = out
              .replaceAll('ശുഭരാത്രി', 'ശുഭസായാഹ്നം')
              .replaceAll('ശുഭ രാത്രി', 'ശുഭസായാഹ്നം')
              .replaceAll('ഗുഡ് നൈറ്റ്', 'ശുഭസായാഹ്നം');
        case 'hi':
          out = out
              .replaceAll('शुभ रात्रि', 'शुभ संध्या')
              .replaceAll('शुभरात्रि', 'शुभ संध्या');
        case 'ta':
          out = out.replaceAll('இரவு வணக்கம்', 'மாலை வணக்கம்');
        case 'te':
          out = out
              .replaceAll('శుభరాత్రి', 'శుభ సాయంత్రం')
              .replaceAll('శుభ రాత్రి', 'శుభ సాయంత్రం');
        case 'kn':
          out = out
              .replaceAll('ಶುಭ ರಾತ್ರಿ', 'ಶುಭ ಸಂಜೆ')
              .replaceAll('ಶುಭರಾತ್ರಿ', 'ಶುಭ ಸಂಜೆ');
        case 'ar':
          out = out.replaceAll('تصبح على خير', 'مساء الخير');
      }
    } else if (hasGoodAfternoon && iso == 'ml') {
      out = out
          .replaceAll('ശുഭരാത്രി', 'ശുഭമദ്ധ്യാഹ്നം')
          .replaceAll('ശുഭ രാത്രി', 'ശുഭമദ്ധ്യാഹ്നം');
    }

    // 3. Polish English target capitalization & glued questions
    return _polishTranslatedOutput(
      out,
      sourceText: sourceText,
      targetIso: targetIso,
    );
  }

  static String _polishTranslatedOutput(
    String translated, {
    required String sourceText,
    required String targetIso,
  }) {
    var out = translated.replaceAll(RegExp(r'[ \t]+'), ' ').trim();
    if (out.isEmpty) return out;

    if (targetIso.toLowerCase() == 'en') {
      out = out.replaceAllMapped(
        RegExp(
          r'\b(how are you(?: doing)?)\s+(are you|can you|do you|did you|will you)\b',
          caseSensitive: false,
        ),
        (m) => '${m.group(1)}? ${_capitalizeFirst(m.group(2)!)}',
      );

      out = _capitalizeFirst(out);
      out = out.replaceAllMapped(
        RegExp(r'([.!?]\s+)([a-z])'),
        (m) => '${m.group(1)}${m.group(2)!.toUpperCase()}',
      );

      final sourceIsQuestion = sourceText.trim().endsWith('?') ||
          sourceText.trim().endsWith('؟');
      final enStartsQuestion = RegExp(
        r'^(?:how|what|when|where|who|why|are|can|could|do|does|did|is|will|would)\b',
        caseSensitive: false,
      ).hasMatch(out);
      if ((sourceIsQuestion || enStartsQuestion) &&
          !RegExp(r'[.!?]$').hasMatch(out)) {
        out = '$out?';
      }
    }

    return out;
  }

  static String _capitalizeFirst(String s) {
    if (s.isEmpty) return s;
    return s[0].toUpperCase() + s.substring(1);
  }
}

final rocTranslationServiceProvider = Provider<RocTranslationService>((ref) {
  return RocTranslationService();
});
