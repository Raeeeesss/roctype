import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';

/// Complete metadata for every language in **RocType's 170+ Global Language Catalog**.
final class RocLanguageEntry {
  const RocLanguageEntry({
    required this.isoCode,
    required this.bcp47Tag,
    required this.englishName,
    required this.nativeName,
    required this.region,
    this.iosSpeechSupported = false,
    this.offlineBuiltIn = false,
  });

  /// ISO-639 / Google Translate code (e.g. `ml`, `en`, `hi`, `ar`, `zh-CN`, `es`).
  final String isoCode;

  /// BCP-47 Speech Recognition locale (e.g. `ml-IN`, `en-IN`, `hi-IN`, `es-ES`).
  final String bcp47Tag;

  /// Standard English name (searchable).
  final String englishName;

  /// Native script display name (e.g. `മലയാളം`, `हिन्दी`, `العربية`, `日本語`).
  final String nativeName;

  /// Geographic region (`India`, `Middle East`, `Europe`, `Asia`, `Africa`, `Americas`, `Pacific`).
  final String region;

  /// True when Apple `SFSpeechRecognizer` natively streams this locale on iOS.
  final bool iosSpeechSupported;

  /// True when RocType ships a dedicated offline neural ASR engine built-in (`മലയാളം`).
  final bool offlineBuiltIn;

  String get shortLabel {
    if (isoCode == 'en') return 'EN';
    if (nativeName.length <= 10) return nativeName;
    return englishName.length <= 10 ? englishName : isoCode.toUpperCase();
  }

  String get voiceCapabilityBadge {
    if (offlineBuiltIn) return 'Offline AI Voice • Translation';
    if (iosSpeechSupported) return 'Native Live Voice • Translation';
    return 'Universal AI Voice • Translation';
  }
}

/// Verified **170+ Global Languages Catalog** covering every major Indian, Asian,
/// Middle Eastern, European, African, Americas, and Pacific language supported by
/// RocType Translation, AI Writing Templates, and Native/Offline Speech engines.
abstract final class RocLanguageCatalog {
  static const List<RocLanguageEntry> all = <RocLanguageEntry>[
    // --- Featured / Pinned Top Languages ---
    RocLanguageEntry(isoCode: 'ml', bcp47Tag: 'ml-IN', englishName: 'Malayalam', nativeName: 'മലയാളം', region: 'India', offlineBuiltIn: true),
    RocLanguageEntry(isoCode: 'en', bcp47Tag: 'en-IN', englishName: 'English', nativeName: 'English', region: 'Global', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'hi', bcp47Tag: 'hi-IN', englishName: 'Hindi', nativeName: 'हिन्दी', region: 'India', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'ar', bcp47Tag: 'ar-SA', englishName: 'Arabic', nativeName: 'العربية', region: 'Middle East', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'ta', bcp47Tag: 'ta-IN', englishName: 'Tamil', nativeName: 'தமிழ்', region: 'India'),
    RocLanguageEntry(isoCode: 'te', bcp47Tag: 'te-IN', englishName: 'Telugu', nativeName: 'తెలుగు', region: 'India'),
    RocLanguageEntry(isoCode: 'kn', bcp47Tag: 'kn-IN', englishName: 'Kannada', nativeName: 'ಕನ್ನಡ', region: 'India'),
    RocLanguageEntry(isoCode: 'es', bcp47Tag: 'es-ES', englishName: 'Spanish', nativeName: 'Español', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'fr', bcp47Tag: 'fr-FR', englishName: 'French', nativeName: 'Français', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'de', bcp47Tag: 'de-DE', englishName: 'German', nativeName: 'Deutsch', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'zh-CN', bcp47Tag: 'zh-CN', englishName: 'Chinese (Simplified)', nativeName: '简体中文', region: 'Asia', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'zh-TW', bcp47Tag: 'zh-TW', englishName: 'Chinese (Traditional)', nativeName: '繁體中文', region: 'Asia', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'ja', bcp47Tag: 'ja-JP', englishName: 'Japanese', nativeName: '日本語', region: 'Asia', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'ko', bcp47Tag: 'ko-KR', englishName: 'Korean', nativeName: '한국어', region: 'Asia', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'pt', bcp47Tag: 'pt-BR', englishName: 'Portuguese', nativeName: 'Português', region: 'Americas', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'ru', bcp47Tag: 'ru-RU', englishName: 'Russian', nativeName: 'Русский', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'it', bcp47Tag: 'it-IT', englishName: 'Italian', nativeName: 'Italiano', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'tr', bcp47Tag: 'tr-TR', englishName: 'Turkish', nativeName: 'Türkçe', region: 'Middle East', iosSpeechSupported: true),

    // --- South Asian & Indian Languages ---
    RocLanguageEntry(isoCode: 'bn', bcp47Tag: 'bn-IN', englishName: 'Bengali', nativeName: 'বাংলা', region: 'India'),
    RocLanguageEntry(isoCode: 'mr', bcp47Tag: 'mr-IN', englishName: 'Marathi', nativeName: 'मराठी', region: 'India'),
    RocLanguageEntry(isoCode: 'gu', bcp47Tag: 'gu-IN', englishName: 'Gujarati', nativeName: 'ગુજરાતી', region: 'India'),
    RocLanguageEntry(isoCode: 'pa', bcp47Tag: 'pa-IN', englishName: 'Punjabi (Gurmukhi)', nativeName: 'ਪੰਜਾਬੀ', region: 'India'),
    RocLanguageEntry(isoCode: 'pa-Arab', bcp47Tag: 'pa-PK', englishName: 'Punjabi (Shahmukhi)', nativeName: 'پنجابی', region: 'Asia'),
    RocLanguageEntry(isoCode: 'ur', bcp47Tag: 'ur-PK', englishName: 'Urdu', nativeName: 'اردو', region: 'Asia'),
    RocLanguageEntry(isoCode: 'or', bcp47Tag: 'or-IN', englishName: 'Odia', nativeName: 'ଓଡ଼ିଆ', region: 'India'),
    RocLanguageEntry(isoCode: 'as', bcp47Tag: 'as-IN', englishName: 'Assamese', nativeName: 'অসমীয়া', region: 'India'),
    RocLanguageEntry(isoCode: 'sa', bcp47Tag: 'sa-IN', englishName: 'Sanskrit', nativeName: 'संस्कृतम्', region: 'India'),
    RocLanguageEntry(isoCode: 'mai', bcp47Tag: 'mai-IN', englishName: 'Maithili', nativeName: 'मैथिली', region: 'India'),
    RocLanguageEntry(isoCode: 'bho', bcp47Tag: 'bho-IN', englishName: 'Bhojpuri', nativeName: 'भोजपुरी', region: 'India'),
    RocLanguageEntry(isoCode: 'doi', bcp47Tag: 'doi-IN', englishName: 'Dogri', nativeName: 'डोगरी', region: 'India'),
    RocLanguageEntry(isoCode: 'gom', bcp47Tag: 'gom-IN', englishName: 'Konkani', nativeName: 'कोंकणी', region: 'India'),
    RocLanguageEntry(isoCode: 'mni-Mtei', bcp47Tag: 'mni-IN', englishName: 'Meiteilon (Manipuri)', nativeName: 'ꯃꯩꯇꯩꯂꯣꯟ', region: 'India'),
    RocLanguageEntry(isoCode: 'lus', bcp47Tag: 'lus-IN', englishName: 'Mizo', nativeName: 'Mizo ṭawng', region: 'India'),
    RocLanguageEntry(isoCode: 'kha', bcp47Tag: 'kha-IN', englishName: 'Khasi', nativeName: 'Ka Ktien Khasi', region: 'India'),
    RocLanguageEntry(isoCode: 'awa', bcp47Tag: 'awa-IN', englishName: 'Awadhi', nativeName: 'अवधी', region: 'India'),
    RocLanguageEntry(isoCode: 'kok', bcp47Tag: 'kok-IN', englishName: 'Goan Konkani', nativeName: 'कोंकणी', region: 'India'),
    RocLanguageEntry(isoCode: 'tcy', bcp47Tag: 'tcy-IN', englishName: 'Tulu', nativeName: 'ತುಳು', region: 'India'),
    RocLanguageEntry(isoCode: 'sat', bcp47Tag: 'sat-IN', englishName: 'Santali', nativeName: 'ᱥᱟᱱᱛᱟᱲᱤ', region: 'India'),
    RocLanguageEntry(isoCode: 'sd', bcp47Tag: 'sd-PK', englishName: 'Sindhi', nativeName: 'سنڌي', region: 'Asia'),
    RocLanguageEntry(isoCode: 'ne', bcp47Tag: 'ne-NP', englishName: 'Nepali', nativeName: 'नेपाली', region: 'Asia'),
    RocLanguageEntry(isoCode: 'new', bcp47Tag: 'new-NP', englishName: 'Nepal Bhasa (Newari)', nativeName: 'नेपाल भाषा', region: 'Asia'),
    RocLanguageEntry(isoCode: 'si', bcp47Tag: 'si-LK', englishName: 'Sinhala', nativeName: 'සිංහල', region: 'Asia'),
    RocLanguageEntry(isoCode: 'dv', bcp47Tag: 'dv-MV', englishName: 'Dhivehi', nativeName: 'ދިވެހި', region: 'Asia'),
    RocLanguageEntry(isoCode: 'dz', bcp47Tag: 'dz-BT', englishName: 'Dzongkha', nativeName: 'རྫོང་ཁ', region: 'Asia'),
    RocLanguageEntry(isoCode: 'bo', bcp47Tag: 'bo-CN', englishName: 'Tibetan', nativeName: 'བོད་སྐད', region: 'Asia'),

    // --- Middle East & Central Asia ---
    RocLanguageEntry(isoCode: 'fa', bcp47Tag: 'fa-IR', englishName: 'Persian (Farsi)', nativeName: 'فارسی', region: 'Middle East'),
    RocLanguageEntry(isoCode: 'he', bcp47Tag: 'he-IL', englishName: 'Hebrew', nativeName: 'עברית', region: 'Middle East', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'ps', bcp47Tag: 'ps-AF', englishName: 'Pashto', nativeName: 'پښتو', region: 'Middle East'),
    RocLanguageEntry(isoCode: 'ku', bcp47Tag: 'ku-TR', englishName: 'Kurdish (Kurmanji)', nativeName: 'Kurdî', region: 'Middle East'),
    RocLanguageEntry(isoCode: 'ckb', bcp47Tag: 'ckb-IQ', englishName: 'Kurdish (Sorani)', nativeName: 'کوردی', region: 'Middle East'),
    RocLanguageEntry(isoCode: 'prs', bcp47Tag: 'prs-AF', englishName: 'Dari', nativeName: 'دری', region: 'Middle East'),
    RocLanguageEntry(isoCode: 'bal', bcp47Tag: 'bal-PK', englishName: 'Baluchi', nativeName: 'بلوچی', region: 'Asia'),
    RocLanguageEntry(isoCode: 'az', bcp47Tag: 'az-AZ', englishName: 'Azerbaijani', nativeName: 'Azərbaycan', region: 'Asia'),
    RocLanguageEntry(isoCode: 'hy', bcp47Tag: 'hy-AM', englishName: 'Armenian', nativeName: 'Հայերեն', region: 'Asia'),
    RocLanguageEntry(isoCode: 'ka', bcp47Tag: 'ka-GE', englishName: 'Georgian', nativeName: 'ქართული', region: 'Asia'),
    RocLanguageEntry(isoCode: 'kk', bcp47Tag: 'kk-KZ', englishName: 'Kazakh', nativeName: 'Қазақ', region: 'Asia'),
    RocLanguageEntry(isoCode: 'ky', bcp47Tag: 'ky-KG', englishName: 'Kyrgyz', nativeName: 'Кыргызча', region: 'Asia'),
    RocLanguageEntry(isoCode: 'uz', bcp47Tag: 'uz-UZ', englishName: 'Uzbek', nativeName: 'Oʻzbekcha', region: 'Asia'),
    RocLanguageEntry(isoCode: 'tg', bcp47Tag: 'tg-TJ', englishName: 'Tajik', nativeName: 'Тоҷикӣ', region: 'Asia'),
    RocLanguageEntry(isoCode: 'tk', bcp47Tag: 'tk-TM', englishName: 'Turkmen', nativeName: 'Türkmençe', region: 'Asia'),
    RocLanguageEntry(isoCode: 'ug', bcp47Tag: 'ug-CN', englishName: 'Uyghur', nativeName: 'ئۇيغۇرچە', region: 'Asia'),
    RocLanguageEntry(isoCode: 'mn', bcp47Tag: 'mn-MN', englishName: 'Mongolian', nativeName: 'Монгол', region: 'Asia'),

    // --- East & Southeast Asia ---
    RocLanguageEntry(isoCode: 'yue', bcp47Tag: 'yue-CN', englishName: 'Cantonese', nativeName: '粵語', region: 'Asia', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'vi', bcp47Tag: 'vi-VN', englishName: 'Vietnamese', nativeName: 'Tiếng Việt', region: 'Asia', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'th', bcp47Tag: 'th-TH', englishName: 'Thai', nativeName: 'ไทย', region: 'Asia', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'id', bcp47Tag: 'id-ID', englishName: 'Indonesian', nativeName: 'Bahasa Indonesia', region: 'Asia', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'ms', bcp47Tag: 'ms-MY', englishName: 'Malay', nativeName: 'Bahasa Melayu', region: 'Asia', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'ms-Arab', bcp47Tag: 'ms-BN', englishName: 'Malay (Jawi)', nativeName: 'بهاس ملايو', region: 'Asia'),
    RocLanguageEntry(isoCode: 'tl', bcp47Tag: 'fil-PH', englishName: 'Filipino (Tagalog)', nativeName: 'Tagalog', region: 'Asia'),
    RocLanguageEntry(isoCode: 'my', bcp47Tag: 'my-MM', englishName: 'Myanmar (Burmese)', nativeName: 'မြန်မာ', region: 'Asia'),
    RocLanguageEntry(isoCode: 'km', bcp47Tag: 'km-KH', englishName: 'Khmer', nativeName: 'ខ្មែរ', region: 'Asia'),
    RocLanguageEntry(isoCode: 'lo', bcp47Tag: 'lo-LA', englishName: 'Lao', nativeName: 'ລາວ', region: 'Asia'),
    RocLanguageEntry(isoCode: 'jv', bcp47Tag: 'jv-ID', englishName: 'Javanese', nativeName: 'Basa Jawa', region: 'Asia'),
    RocLanguageEntry(isoCode: 'su', bcp47Tag: 'su-ID', englishName: 'Sundanese', nativeName: 'Basa Sunda', region: 'Asia'),
    RocLanguageEntry(isoCode: 'ceb', bcp47Tag: 'ceb-PH', englishName: 'Cebuano', nativeName: 'Cebuano', region: 'Asia'),
    RocLanguageEntry(isoCode: 'ilo', bcp47Tag: 'ilo-PH', englishName: 'Ilocano', nativeName: 'Ilokano', region: 'Asia'),
    RocLanguageEntry(isoCode: 'hil', bcp47Tag: 'hil-PH', englishName: 'Hiligaynon', nativeName: 'Hiligaynon', region: 'Asia'),
    RocLanguageEntry(isoCode: 'war', bcp47Tag: 'war-PH', englishName: 'Waray', nativeName: 'Winaray', region: 'Asia'),
    RocLanguageEntry(isoCode: 'pam', bcp47Tag: 'pam-PH', englishName: 'Kapampangan', nativeName: 'Kapampangan', region: 'Asia'),
    RocLanguageEntry(isoCode: 'pag', bcp47Tag: 'pag-PH', englishName: 'Pangasinan', nativeName: 'Pangasinan', region: 'Asia'),
    RocLanguageEntry(isoCode: 'bik', bcp47Tag: 'bik-PH', englishName: 'Bikol', nativeName: 'Bikol', region: 'Asia'),
    RocLanguageEntry(isoCode: 'ace', bcp47Tag: 'ace-ID', englishName: 'Acehnese', nativeName: 'Acèh', region: 'Asia'),
    RocLanguageEntry(isoCode: 'ban', bcp47Tag: 'ban-ID', englishName: 'Balinese', nativeName: 'Basa Bali', region: 'Asia'),
    RocLanguageEntry(isoCode: 'bbc', bcp47Tag: 'bbc-ID', englishName: 'Batak Toba', nativeName: 'Batak Toba', region: 'Asia'),
    RocLanguageEntry(isoCode: 'bew', bcp47Tag: 'bew-ID', englishName: 'Betawi', nativeName: 'Betawi', region: 'Asia'),
    RocLanguageEntry(isoCode: 'iba', bcp47Tag: 'iba-MY', englishName: 'Iban', nativeName: 'Jaku Iban', region: 'Asia'),
    RocLanguageEntry(isoCode: 'mad', bcp47Tag: 'mad-ID', englishName: 'Madurese', nativeName: 'Madhurâ', region: 'Asia'),
    RocLanguageEntry(isoCode: 'mak', bcp47Tag: 'mak-ID', englishName: 'Makassar', nativeName: 'Basa Mangkasara', region: 'Asia'),
    RocLanguageEntry(isoCode: 'min', bcp47Tag: 'min-ID', englishName: 'Minang', nativeName: 'Baso Minang', region: 'Asia'),
    RocLanguageEntry(isoCode: 'hmn', bcp47Tag: 'hmn-CN', englishName: 'Hmong', nativeName: 'Hmoob', region: 'Asia'),
    RocLanguageEntry(isoCode: 'kac', bcp47Tag: 'kac-MM', englishName: 'Jingpo', nativeName: 'Jingpho', region: 'Asia'),
    RocLanguageEntry(isoCode: 'shn', bcp47Tag: 'shn-MM', englishName: 'Shan', nativeName: 'လိၵ်ႈတႆး', region: 'Asia'),
    RocLanguageEntry(isoCode: 'tet', bcp47Tag: 'tet-TL', englishName: 'Tetum', nativeName: 'Tetun', region: 'Asia'),

    // --- European Languages ---
    RocLanguageEntry(isoCode: 'nl', bcp47Tag: 'nl-NL', englishName: 'Dutch', nativeName: 'Nederlands', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'pl', bcp47Tag: 'pl-PL', englishName: 'Polish', nativeName: 'Polski', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'uk', bcp47Tag: 'uk-UA', englishName: 'Ukrainian', nativeName: 'Українська', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'ro', bcp47Tag: 'ro-RO', englishName: 'Romanian', nativeName: 'Română', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'cs', bcp47Tag: 'cs-CZ', englishName: 'Czech', nativeName: 'Čeština', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'el', bcp47Tag: 'el-GR', englishName: 'Greek', nativeName: 'Ελληνικά', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'sv', bcp47Tag: 'sv-SE', englishName: 'Swedish', nativeName: 'Svenska', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'da', bcp47Tag: 'da-DK', englishName: 'Danish', nativeName: 'Dansk', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'fi', bcp47Tag: 'fi-FI', englishName: 'Finnish', nativeName: 'Suomi', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'no', bcp47Tag: 'nb-NO', englishName: 'Norwegian', nativeName: 'Norsk', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'hu', bcp47Tag: 'hu-HU', englishName: 'Hungarian', nativeName: 'Magyar', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'sk', bcp47Tag: 'sk-SK', englishName: 'Slovak', nativeName: 'Slovenčina', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'hr', bcp47Tag: 'hr-HR', englishName: 'Croatian', nativeName: 'Hrvatski', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'ca', bcp47Tag: 'ca-ES', englishName: 'Catalan', nativeName: 'Català', region: 'Europe', iosSpeechSupported: true),
    RocLanguageEntry(isoCode: 'bg', bcp47Tag: 'bg-BG', englishName: 'Bulgarian', nativeName: 'Български', region: 'Europe'),
    RocLanguageEntry(isoCode: 'sr', bcp47Tag: 'sr-RS', englishName: 'Serbian', nativeName: 'Српски', region: 'Europe'),
    RocLanguageEntry(isoCode: 'sl', bcp47Tag: 'sl-SI', englishName: 'Slovenian', nativeName: 'Slovenščina', region: 'Europe'),
    RocLanguageEntry(isoCode: 'bs', bcp47Tag: 'bs-BA', englishName: 'Bosnian', nativeName: 'Bosanski', region: 'Europe'),
    RocLanguageEntry(isoCode: 'mk', bcp47Tag: 'mk-MK', englishName: 'Macedonian', nativeName: 'Македонски', region: 'Europe'),
    RocLanguageEntry(isoCode: 'sq', bcp47Tag: 'sq-AL', englishName: 'Albanian', nativeName: 'Shqip', region: 'Europe'),
    RocLanguageEntry(isoCode: 'lt', bcp47Tag: 'lt-LT', englishName: 'Lithuanian', nativeName: 'Lietuvių', region: 'Europe'),
    RocLanguageEntry(isoCode: 'lv', bcp47Tag: 'lv-LV', englishName: 'Latvian', nativeName: 'Latviešu', region: 'Europe'),
    RocLanguageEntry(isoCode: 'et', bcp47Tag: 'et-EE', englishName: 'Estonian', nativeName: 'Eesti', region: 'Europe'),
    RocLanguageEntry(isoCode: 'is', bcp47Tag: 'is-IS', englishName: 'Icelandic', nativeName: 'Íslenska', region: 'Europe'),
    RocLanguageEntry(isoCode: 'ga', bcp47Tag: 'ga-IE', englishName: 'Irish', nativeName: 'Gaeilge', region: 'Europe'),
    RocLanguageEntry(isoCode: 'cy', bcp47Tag: 'cy-GB', englishName: 'Welsh', nativeName: 'Cymraeg', region: 'Europe'),
    RocLanguageEntry(isoCode: 'gd', bcp47Tag: 'gd-GB', englishName: 'Scottish Gaelic', nativeName: 'Gàidhlig', region: 'Europe'),
    RocLanguageEntry(isoCode: 'eu', bcp47Tag: 'eu-ES', englishName: 'Basque', nativeName: 'Euskara', region: 'Europe'),
    RocLanguageEntry(isoCode: 'gl', bcp47Tag: 'gl-ES', englishName: 'Galician', nativeName: 'Galego', region: 'Europe'),
    RocLanguageEntry(isoCode: 'mt', bcp47Tag: 'mt-MT', englishName: 'Maltese', nativeName: 'Malti', region: 'Europe'),
    RocLanguageEntry(isoCode: 'lb', bcp47Tag: 'lb-LU', englishName: 'Luxembourgish', nativeName: 'Lëtzebuergesch', region: 'Europe'),
    RocLanguageEntry(isoCode: 'be', bcp47Tag: 'be-BY', englishName: 'Belarusian', nativeName: 'Беларуская', region: 'Europe'),
    RocLanguageEntry(isoCode: 'fy', bcp47Tag: 'fy-NL', englishName: 'Frisian', nativeName: 'Frysk', region: 'Europe'),
    RocLanguageEntry(isoCode: 'co', bcp47Tag: 'co-FR', englishName: 'Corsican', nativeName: 'Corsu', region: 'Europe'),
    RocLanguageEntry(isoCode: 'br', bcp47Tag: 'br-FR', englishName: 'Breton', nativeName: 'Brezhoneg', region: 'Europe'),
    RocLanguageEntry(isoCode: 'oc', bcp47Tag: 'oc-FR', englishName: 'Occitan', nativeName: 'Occitan', region: 'Europe'),
    RocLanguageEntry(isoCode: 'fo', bcp47Tag: 'fo-FO', englishName: 'Faroese', nativeName: 'Føroyskt', region: 'Europe'),
    RocLanguageEntry(isoCode: 'se', bcp47Tag: 'se-NO', englishName: 'Northern Sami', nativeName: 'Davvisámegiella', region: 'Europe'),
    RocLanguageEntry(isoCode: 'rm', bcp47Tag: 'rm-CH', englishName: 'Romansh', nativeName: 'Rumantsch', region: 'Europe'),
    RocLanguageEntry(isoCode: 'fur', bcp47Tag: 'fur-IT', englishName: 'Friulian', nativeName: 'Furlan', region: 'Europe'),
    RocLanguageEntry(isoCode: 'scn', bcp47Tag: 'scn-IT', englishName: 'Sicilian', nativeName: 'Sicilianu', region: 'Europe'),
    RocLanguageEntry(isoCode: 'vec', bcp47Tag: 'vec-IT', englishName: 'Venetian', nativeName: 'Vèneto', region: 'Europe'),
    RocLanguageEntry(isoCode: 'li', bcp47Tag: 'li-NL', englishName: 'Limburgish', nativeName: 'Limburgs', region: 'Europe'),
    RocLanguageEntry(isoCode: 'gv', bcp47Tag: 'gv-IM', englishName: 'Manx', nativeName: 'Gaelg', region: 'Europe'),
    RocLanguageEntry(isoCode: 'yi', bcp47Tag: 'yi-001', englishName: 'Yiddish', nativeName: 'ייִדיש', region: 'Europe'),
    RocLanguageEntry(isoCode: 'la', bcp47Tag: 'la-VA', englishName: 'Latin', nativeName: 'Latina', region: 'Europe'),
    RocLanguageEntry(isoCode: 'eo', bcp47Tag: 'eo-001', englishName: 'Esperanto', nativeName: 'Esperanto', region: 'Global'),
    RocLanguageEntry(isoCode: 'tt', bcp47Tag: 'tt-RU', englishName: 'Tatar', nativeName: 'Татарча', region: 'Europe'),
    RocLanguageEntry(isoCode: 'ba', bcp47Tag: 'ba-RU', englishName: 'Bashkir', nativeName: 'Башҡортса', region: 'Europe'),
    RocLanguageEntry(isoCode: 'cv', bcp47Tag: 'cv-RU', englishName: 'Chuvash', nativeName: 'Чӑвашла', region: 'Europe'),
    RocLanguageEntry(isoCode: 'ce', bcp47Tag: 'ce-RU', englishName: 'Chechen', nativeName: 'Нохчийн', region: 'Europe'),
    RocLanguageEntry(isoCode: 'av', bcp47Tag: 'av-RU', englishName: 'Avar', nativeName: 'Авар', region: 'Europe'),
    RocLanguageEntry(isoCode: 'ab', bcp47Tag: 'ab-GE', englishName: 'Abkhaz', nativeName: 'Аҧсуа', region: 'Europe'),
    RocLanguageEntry(isoCode: 'os', bcp47Tag: 'os-GE', englishName: 'Ossetian', nativeName: 'Ирон', region: 'Europe'),
    RocLanguageEntry(isoCode: 'crh', bcp47Tag: 'crh-UA', englishName: 'Crimean Tatar', nativeName: 'Qırımtatarca', region: 'Europe'),
    RocLanguageEntry(isoCode: 'kv', bcp47Tag: 'kv-RU', englishName: 'Komi', nativeName: 'Коми', region: 'Europe'),
    RocLanguageEntry(isoCode: 'udm', bcp47Tag: 'udm-RU', englishName: 'Udmurt', nativeName: 'Удмурт', region: 'Europe'),
    RocLanguageEntry(isoCode: 'bua', bcp47Tag: 'bua-RU', englishName: 'Buryat', nativeName: 'Буряад', region: 'Asia'),
    RocLanguageEntry(isoCode: 'tyv', bcp47Tag: 'tyv-RU', englishName: 'Tuvan', nativeName: 'Тыва', region: 'Asia'),
    RocLanguageEntry(isoCode: 'sah', bcp47Tag: 'sah-RU', englishName: 'Yakut', nativeName: 'Саха тыла', region: 'Asia'),

    // --- African Languages ---
    RocLanguageEntry(isoCode: 'sw', bcp47Tag: 'sw-KE', englishName: 'Swahili', nativeName: 'Kiswahili', region: 'Africa'),
    RocLanguageEntry(isoCode: 'am', bcp47Tag: 'am-ET', englishName: 'Amharic', nativeName: 'አማርኛ', region: 'Africa'),
    RocLanguageEntry(isoCode: 'af', bcp47Tag: 'af-ZA', englishName: 'Afrikaans', nativeName: 'Afrikaans', region: 'Africa'),
    RocLanguageEntry(isoCode: 'yo', bcp47Tag: 'yo-NG', englishName: 'Yoruba', nativeName: 'Yorùbá', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ig', bcp47Tag: 'ig-NG', englishName: 'Igbo', nativeName: 'Igbo', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ha', bcp47Tag: 'ha-NG', englishName: 'Hausa', nativeName: 'Hausa', region: 'Africa'),
    RocLanguageEntry(isoCode: 'zu', bcp47Tag: 'zu-ZA', englishName: 'Zulu', nativeName: 'isiZulu', region: 'Africa'),
    RocLanguageEntry(isoCode: 'xh', bcp47Tag: 'xh-ZA', englishName: 'Xhosa', nativeName: 'isiXhosa', region: 'Africa'),
    RocLanguageEntry(isoCode: 'so', bcp47Tag: 'so-SO', englishName: 'Somali', nativeName: 'Soomaali', region: 'Africa'),
    RocLanguageEntry(isoCode: 'om', bcp47Tag: 'om-ET', englishName: 'Oromo', nativeName: 'Afaan Oromoo', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ti', bcp47Tag: 'ti-ET', englishName: 'Tigrinya', nativeName: 'ትግርኛ', region: 'Africa'),
    RocLanguageEntry(isoCode: 'rw', bcp47Tag: 'rw-RW', englishName: 'Kinyarwanda', nativeName: 'Ikinyarwanda', region: 'Africa'),
    RocLanguageEntry(isoCode: 'rn', bcp47Tag: 'rn-BI', englishName: 'Rundi', nativeName: 'Ikirundi', region: 'Africa'),
    RocLanguageEntry(isoCode: 'lg', bcp47Tag: 'lg-UG', englishName: 'Luganda', nativeName: 'Luganda', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ln', bcp47Tag: 'ln-CD', englishName: 'Lingala', nativeName: 'Lingála', region: 'Africa'),
    RocLanguageEntry(isoCode: 'sn', bcp47Tag: 'sn-ZW', englishName: 'Shona', nativeName: 'chiShona', region: 'Africa'),
    RocLanguageEntry(isoCode: 'st', bcp47Tag: 'st-LS', englishName: 'Sesotho', nativeName: 'Sesotho', region: 'Africa'),
    RocLanguageEntry(isoCode: 'nso', bcp47Tag: 'nso-ZA', englishName: 'Sepedi', nativeName: 'Sepedi', region: 'Africa'),
    RocLanguageEntry(isoCode: 'tn', bcp47Tag: 'tn-BW', englishName: 'Tswana', nativeName: 'Setswana', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ts', bcp47Tag: 'ts-ZA', englishName: 'Tsonga', nativeName: 'Xitsonga', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ss', bcp47Tag: 'ss-SZ', englishName: 'Swati', nativeName: 'siSwati', region: 'Africa'),
    RocLanguageEntry(isoCode: 'nd', bcp47Tag: 'nd-ZW', englishName: 'Ndebele (South)', nativeName: 'isiNdebele', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ny', bcp47Tag: 'ny-MW', englishName: 'Chichewa', nativeName: 'Chichewa', region: 'Africa'),
    RocLanguageEntry(isoCode: 'mg', bcp47Tag: 'mg-MG', englishName: 'Malagasy', nativeName: 'Malagasy', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ak', bcp47Tag: 'ak-GH', englishName: 'Twi (Akan)', nativeName: 'Twi', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ee', bcp47Tag: 'ee-GH', englishName: 'Ewe', nativeName: 'Eʋegbe', region: 'Africa'),
    RocLanguageEntry(isoCode: 'gaa', bcp47Tag: 'gaa-GH', englishName: 'Ga', nativeName: 'Gã', region: 'Africa'),
    RocLanguageEntry(isoCode: 'bm', bcp47Tag: 'bm-ML', englishName: 'Bambara', nativeName: 'Bamanankan', region: 'Africa'),
    RocLanguageEntry(isoCode: 'wo', bcp47Tag: 'wo-SN', englishName: 'Wolof', nativeName: 'Wolof', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ff', bcp47Tag: 'ff-SN', englishName: 'Fulani', nativeName: 'Fulfulde', region: 'Africa'),
    RocLanguageEntry(isoCode: 'kri', bcp47Tag: 'kri-SL', englishName: 'Krio', nativeName: 'Krio', region: 'Africa'),
    RocLanguageEntry(isoCode: 'bem', bcp47Tag: 'bem-ZM', englishName: 'Bemba', nativeName: 'Chibemba', region: 'Africa'),
    RocLanguageEntry(isoCode: 'kg', bcp47Tag: 'kg-CD', englishName: 'Kongo', nativeName: 'Kikongo', region: 'Africa'),
    RocLanguageEntry(isoCode: 'sg', bcp47Tag: 'sg-CF', englishName: 'Sango', nativeName: 'Sängö', region: 'Africa'),
    RocLanguageEntry(isoCode: 'aa', bcp47Tag: 'aa-ET', englishName: 'Afar', nativeName: 'Qafaraf', region: 'Africa'),
    RocLanguageEntry(isoCode: 'ach', bcp47Tag: 'ach-UG', englishName: 'Acholi', nativeName: 'Lwo', region: 'Africa'),
    RocLanguageEntry(isoCode: 'alz', bcp47Tag: 'alz-UG', englishName: 'Alur', nativeName: 'Dholuo', region: 'Africa'),
    RocLanguageEntry(isoCode: 'mfe', bcp47Tag: 'mfe-MU', englishName: 'Mauritian Creole', nativeName: 'Kreol Morisien', region: 'Africa'),
    RocLanguageEntry(isoCode: 'crs', bcp47Tag: 'crs-SC', englishName: 'Seychellois Creole', nativeName: 'Seselwa', region: 'Africa'),

    // --- Americas & Pacific Languages ---
    RocLanguageEntry(isoCode: 'ht', bcp47Tag: 'ht-HT', englishName: 'Haitian Creole', nativeName: 'Kreyòl Ayisyen', region: 'Americas'),
    RocLanguageEntry(isoCode: 'qu', bcp47Tag: 'qu-PE', englishName: 'Quechua', nativeName: 'Runasimi', region: 'Americas'),
    RocLanguageEntry(isoCode: 'gn', bcp47Tag: 'gn-PY', englishName: 'Guarani', nativeName: 'Avañeʼẽ', region: 'Americas'),
    RocLanguageEntry(isoCode: 'ay', bcp47Tag: 'ay-BO', englishName: 'Aymara', nativeName: 'Aymar aru', region: 'Americas'),
    RocLanguageEntry(isoCode: 'yua', bcp47Tag: 'yua-MX', englishName: 'Yucatec Maya', nativeName: 'Maaya Tʼaan', region: 'Americas'),
    RocLanguageEntry(isoCode: 'zap', bcp47Tag: 'zap-MX', englishName: 'Zapotec', nativeName: 'Diidxazá', region: 'Americas'),
    RocLanguageEntry(isoCode: 'pap', bcp47Tag: 'pap-CW', englishName: 'Papiamento', nativeName: 'Papiamentu', region: 'Americas'),
    RocLanguageEntry(isoCode: 'kl', bcp47Tag: 'kl-GL', englishName: 'Kalaallisut (Greenlandic)', nativeName: 'Kalaallisut', region: 'Americas'),
    RocLanguageEntry(isoCode: 'haw', bcp47Tag: 'haw-US', englishName: 'Hawaiian', nativeName: 'ʻŌlelo Hawaiʻi', region: 'Pacific'),
    RocLanguageEntry(isoCode: 'mi', bcp47Tag: 'mi-NZ', englishName: 'Maori', nativeName: 'Te Reo Māori', region: 'Pacific'),
    RocLanguageEntry(isoCode: 'sm', bcp47Tag: 'sm-WS', englishName: 'Samoan', nativeName: 'Gagana Samoa', region: 'Pacific'),
    RocLanguageEntry(isoCode: 'to', bcp47Tag: 'to-TO', englishName: 'Tongan', nativeName: 'Lea Fakatonga', region: 'Pacific'),
    RocLanguageEntry(isoCode: 'fj', bcp47Tag: 'fj-FJ', englishName: 'Fijian', nativeName: 'Vosa Vakaviti', region: 'Pacific'),
    RocLanguageEntry(isoCode: 'ty', bcp47Tag: 'ty-PF', englishName: 'Tahitian', nativeName: 'Reo Tahiti', region: 'Pacific'),
    RocLanguageEntry(isoCode: 'ch', bcp47Tag: 'ch-GU', englishName: 'Chamorro', nativeName: 'Finuʼ Chamoru', region: 'Pacific'),
    RocLanguageEntry(isoCode: 'mh', bcp47Tag: 'mh-MH', englishName: 'Marshallese', nativeName: 'Kajin M̧ajeļ', region: 'Pacific'),
    RocLanguageEntry(isoCode: 'tpi', bcp47Tag: 'tpi-PG', englishName: 'Tok Pisin', nativeName: 'Tok Pisin', region: 'Pacific'),
  ];

  static int get count => all.length;

  static RocLanguageEntry byCode(String? code) {
    if (code == null || code.trim().isEmpty) return all[1]; // English
    final clean = code.trim().toLowerCase();
    for (final entry in all) {
      if (entry.isoCode.toLowerCase() == clean ||
          entry.bcp47Tag.toLowerCase() == clean ||
          entry.englishName.toLowerCase() == clean) {
        return entry;
      }
    }
    // Prefix fallback (e.g. "en-US" -> "en")
    final prefix = clean.split('-').first;
    for (final entry in all) {
      if (entry.isoCode.toLowerCase() == prefix) {
        return entry;
      }
    }
    return all[1];
  }

  static List<RocLanguageEntry> search(String query) {
    final q = query.trim().toLowerCase();
    if (q.isEmpty) return all;
    return all.where((e) {
      return e.englishName.toLowerCase().contains(q) ||
          e.nativeName.toLowerCase().contains(q) ||
          e.isoCode.toLowerCase().contains(q) ||
          e.region.toLowerCase().contains(q);
    }).toList();
  }
}

/// Fast Searchable **170+ Languages Picker Bottom Sheet**.
class RocLanguagePickerSheet extends StatefulWidget {
  const RocLanguagePickerSheet({
    super.key,
    required this.title,
    this.selectedIsoCode,
    this.includeSameLanguageOption = false,
  });

  final String title;
  final String? selectedIsoCode;
  final bool includeSameLanguageOption;

  /// Returns the selected ISO code (`'same'` if "Same Language" chosen), or `null` if dismissed.
  static Future<String?> show(
    BuildContext context, {
    required String title,
    String? selectedIsoCode,
    bool includeSameLanguageOption = false,
  }) {
    return showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => RocLanguagePickerSheet(
        title: title,
        selectedIsoCode: selectedIsoCode,
        includeSameLanguageOption: includeSameLanguageOption,
      ),
    );
  }

  @override
  State<RocLanguagePickerSheet> createState() => _RocLanguagePickerSheetState();
}

class _RocLanguagePickerSheetState extends State<RocLanguagePickerSheet> {
  final TextEditingController _searchController = TextEditingController();
  String _query = '';

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final results = RocLanguageCatalog.search(_query);
    final maxH = MediaQuery.sizeOf(context).height * 0.82;

    return Container(
      height: maxH,
      decoration: BoxDecoration(
        color: palette.card,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(28)),
      ),
      child: SafeArea(
        top: false,
        child: Column(
          children: <Widget>[
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 14, 12, 8),
              child: Row(
                children: <Widget>[
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          widget.title,
                          style: RocTypeTypography.editorialSheetTitle(
                            color: palette.inkPrimary,
                          ).copyWith(fontSize: 20),
                        ),
                        Text(
                          '${RocLanguageCatalog.count}+ Languages Supported',
                          style: RocTypeTypography.uiFooterCaption(
                            color: RocTypeColors.accentTerracotta,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close_rounded, color: palette.inkSecondary),
                  ),
                ],
              ),
            ),
            Padding(
              padding: const EdgeInsets.fromLTRB(18, 0, 18, 10),
              child: TextField(
                controller: _searchController,
                onChanged: (v) => setState(() => _query = v),
                decoration: InputDecoration(
                  prefixIcon: Icon(
                    Icons.search_rounded,
                    size: 20,
                    color: palette.inkMuted,
                  ),
                  hintText: 'Search 170+ languages (Malayalam, Spanish, Japanese…)',
                  filled: true,
                  fillColor: palette.subtle,
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 10,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.border),
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(14),
                    borderSide: BorderSide(color: palette.border),
                  ),
                ),
              ),
            ),
            Expanded(
              child: Material(
                type: MaterialType.transparency,
                child: ListView.separated(
                  padding: const EdgeInsets.fromLTRB(12, 0, 12, 20),
                  itemCount: results.length +
                      (widget.includeSameLanguageOption && _query.isEmpty
                          ? 1
                          : 0),
                  separatorBuilder: (_, _) =>
                      Divider(height: 1, color: palette.border),
                  itemBuilder: (context, idx) {
                    if (widget.includeSameLanguageOption &&
                        _query.isEmpty &&
                        idx == 0) {
                      final selected = widget.selectedIsoCode == 'same';
                      return ListTile(
                        title: Text(
                          'Same as Spoken Language (No Translation)',
                          style: RocTypeTypography.uiCardTitle(
                            color: palette.inkPrimary,
                          ).copyWith(fontSize: 14.5),
                        ),
                        trailing: selected
                            ? const Icon(
                                Icons.check_circle_rounded,
                                color: RocTypeColors.accentTerracotta,
                              )
                            : null,
                        onTap: () {
                          RocHaptics.tapLight();
                          Navigator.of(context).pop('same');
                        },
                      );
                    }
                    final entry = results[
                        widget.includeSameLanguageOption && _query.isEmpty
                            ? idx - 1
                            : idx];
                    final selected = widget.selectedIsoCode?.toLowerCase() ==
                        entry.isoCode.toLowerCase();

                    return ListTile(
                      title: Text(
                        '${entry.nativeName}  (${entry.englishName})',
                        style: RocTypeTypography.uiCardTitle(
                          color: palette.inkPrimary,
                        ).copyWith(fontSize: 14.5),
                      ),
                      subtitle: Text(
                        '${entry.region}  •  ${entry.voiceCapabilityBadge}',
                        style: RocTypeTypography.uiFooterCaption(
                          color: palette.inkSecondary,
                        ).copyWith(fontSize: 11.5),
                      ),
                      trailing: selected
                          ? const Icon(
                              Icons.check_circle_rounded,
                              color: RocTypeColors.accentTerracotta,
                            )
                          : Text(
                              entry.isoCode.toUpperCase(),
                              style: RocTypeTypography.uiFooterCaption(
                                color: palette.inkMuted,
                              ).copyWith(fontSize: 11),
                            ),
                      onTap: () {
                        RocHaptics.tapLight();
                        Navigator.of(context).pop(entry.isoCode);
                      },
                    );
                  },
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
