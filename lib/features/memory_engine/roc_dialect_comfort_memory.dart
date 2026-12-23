/// **RocType Dialect & Comfort-Zone Colloquial Speech Memory Engine**
///
/// Built from sociolinguistic & spontaneous ASR research (AI4Bharat *IndicVoices*
/// regional conversational corpora across Malabar, Central Kerala & Travancore;
/// Shriberg *Switchboard* disfluency studies; and NMT pragmatic equivalence):
///
/// 1. **Universal Stutter & Boundary-Overlap Compression (`compressSpeechStutters`):**
///    Collapses unintended duplicate words and multi-word stutters across spaces,
///    commas, semicolons, and micro-pause periods (`"it it"` -> `"it"`,
///    `"it, it"` -> `"it"`, `"It. It"` -> `"It"`, `"അത് അത്"` -> `"അത്"`)
///    while protecting deliberate grammatical reduplications (`"അത് ഇത്"`,
///    `"പതുക്കെ പതുക്കെ"`, `"धीरे धीरे"`, `"bye bye"`, and `"no no"` self-repair cues).
///
/// 2. **Native ASR Comfort-Zone Contextual Biasing (`contextualHintsForLanguage`):**
///    Supplies regional colloquial expressions & high-detail short words to native
///    streaming speech recognizers so everyday human tone is captured faithfully.
///
/// 3. **Colloquial Orthography & Dialect Stabilizer (`normalizeColloquialTranscript`):**
///    Fixes CTC phonetic splits on casual dialectal contractions (such as
///    Malabar/Central/Travancore Malayalam `"എന്താണ് പാട്"`, `"എന്താ പാട്"`,
///    `"സുഖമല്ലേ"`, `"അത് ഇത്"`, `"സീനില്ല"`, `"എന്തൊക്കെയുണ്ട് വിശേഷം"`,
///    colloquial Tamil, Hindi, Arabic, and casual global English) while keeping
///    the user's authentic spoken words intact.
///
/// 4. **Pragmatic Meaning Equivalence for Translation (`prepareColloquialForTranslation`):**
///    Prevents NMT from literally mistranslating regional idioms (`"എന്താണ് പാട്"`
///    must translate to *"How are things going?"*, NEVER *"What is the scar?"*).
abstract final class RocDialectComfortMemory {
  /// Deliberate semantic reduplications that carry real grammatical meaning in
  /// English, Malayalam, Hindi, Tamil, and global conversational speech and must
  /// NOT be collapsed as accidental stutters.
  static const Set<String> _intentionalReduplicatedWords = <String>{
    // English intentional reduplications, phone-check greetings & repair cue
    'no',
    'bye',
    'hello',
    'so',
    'fifty',
    'knock',
    'win',
    'step',
    'hear',
    'there',
    // Malayalam phone-check greetings & distributive / adverbial reduplications
    'ഹലോ',
    'ഹെല്ലോ',
    'പതുക്കെ',
    'ഓരോ',
    'ചെറിയ',
    'വലിയ',
    'വേഗം',
    'കൂടി',
    'വീണ്ടും',
    'നല്ല',
    'കുറച്ച്',
    'തന്നെ',
    // Hindi distributive / adverbial reduplications
    'धीरे',
    'बार',
    'छोटे',
    'बड़े',
    'अलग',
    'साथ',
    'कभी',
    'थोड़ा',
    'जल्दी',
    // Tamil distributive / adverbial reduplications
    'மெல்ல',
    'சின்ன',
    'பெரிய',
    'தனி',
    'மீண்டும்',
  };

  /// Compresses immediate single-word and 2-to-3 word stutters across spaces
  /// AND pause punctuation (`"it it"`, `"it, it"`, `"It. It"`, `"it it it"`,
  /// `"I am, I am"`, `"അത്, അത്"`) across Latin and all Unicode scripts.
  static String compressSpeechStutters(
    String input, {
    String isoCode = 'en',
  }) {
    var s = input.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (s.isEmpty) return '';

    // 1. Compress Latin single-word stutters across spaces, commas, semicolons, or periods:
    //    e.g. "it it" -> "it", "it, it" -> "it", "It. It" -> "It", "it it it" -> "it"
    final latinSingleStutter = RegExp(
      r"\b([A-Za-z']+)(?:\s*[,;.]+\s*|\s+)\1\b",
      caseSensitive: false,
    );
    for (var pass = 0; pass < 3; pass++) {
      final next = s.replaceAllMapped(latinSingleStutter, (m) {
        final first = m.group(1)!;
        final lower = first.toLowerCase();
        if (_intentionalReduplicatedWords.contains(lower)) {
          // Preserve intentional greeting/repair doubles ("Hello, hello", "Bye, bye", "no, no")
          // even across comma pauses; preserve adverbial doubles when space-separated.
          final fullMatch = m.group(0)!;
          if (lower == 'no' || lower == 'hello' || lower == 'bye') {
            return fullMatch;
          }
          if (!fullMatch.contains(',') && !fullMatch.contains('.')) {
            return fullMatch;
          }
        }
        return first;
      });
      if (next == s) break;
      s = next;
    }

    // 2. Compress Latin 2-word and 3-word phrase stutters ("it is, it is" -> "it is",
    //    "I want to I want to" -> "I want to")
    final latinThreeWordStutter = RegExp(
      r"\b([A-Za-z']+\s+[A-Za-z']+\s+[A-Za-z']+)(?:\s*[,;.]+\s*|\s+)\1\b",
      caseSensitive: false,
    );
    s = s.replaceAllMapped(latinThreeWordStutter, (m) => m.group(1)!);

    final latinTwoWordStutter = RegExp(
      r"\b([A-Za-z']+\s+[A-Za-z']+)(?:\s*[,;.]+\s*|\s+)\1\b",
      caseSensitive: false,
    );
    s = s.replaceAllMapped(latinTwoWordStutter, (m) => m.group(1)!);

    // 3. Token-level Unicode-safe stutter compression for Malayalam, Hindi, Tamil,
    //    Arabic, and all 200+ non-Latin scripts (handles "അത് അത്" -> "അത്",
    //    "അത്, അത്" -> "അത്", "എന്താണ് പാട് എന്താണ് പാട്" -> "എന്താണ് പാട്",
    //    while keeping distinct pairs like "അത് ഇത്" and intentional reduplications intact!).
    s = _compressUnicodeTokenStutters(s);

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _compressUnicodeTokenStutters(String text) {
    final rawTokens = text.split(' ');
    if (rawTokens.length < 2) return text;

    String stripEdgePunct(String tok) {
      return tok
          .replaceAll(RegExp(r'^[,;.!?।؟،"]+|[,;.!?।؟،"]+$'), '')
          .trim()
          .toLowerCase();
    }

    String trailingPunct(String tok) {
      final m = RegExp(r'[,;.!?।؟،"]+$').firstMatch(tok);
      return m?.group(0) ?? '';
    }

    String leadingClean(String tok) {
      return tok.replaceAll(RegExp(r'[,;.!?।؟،"]+$'), '');
    }

    // First collapse 2-token non-Latin / mixed phrase stutters ("എന്താണ് പാട് എന്താണ് പാട്")
    final afterBigram = <String>[];
    var i = 0;
    while (i < rawTokens.length) {
      if (i + 3 < rawTokens.length) {
        final a1 = stripEdgePunct(rawTokens[i]);
        final a2 = stripEdgePunct(rawTokens[i + 1]);
        final b1 = stripEdgePunct(rawTokens[i + 2]);
        final b2 = stripEdgePunct(rawTokens[i + 3]);
        if (a1.isNotEmpty && a2.isNotEmpty && a1 == b1 && a2 == b2) {
          afterBigram
            ..add(leadingClean(rawTokens[i]))
            ..add('${leadingClean(rawTokens[i + 1])}${trailingPunct(rawTokens[i + 3])}');
          i += 4;
          continue;
        }
      }
      afterBigram.add(rawTokens[i]);
      i++;
    }

    // Next collapse adjacent single-token stutters across all scripts
    final out = <String>[];
    for (final tok in afterBigram) {
      if (out.isEmpty) {
        out.add(tok);
        continue;
      }
      final prevNorm = stripEdgePunct(out.last);
      final currNorm = stripEdgePunct(tok);
      if (prevNorm.isNotEmpty &&
          prevNorm == currNorm &&
          !RegExp(r'^\d+$').hasMatch(prevNorm) &&
          !_intentionalReduplicatedWords.contains(prevNorm)) {
        // Keep the capitalization of the first word + any final punctuation from the second
        final base = leadingClean(out.last);
        final endPunct = trailingPunct(tok);
        out[out.length - 1] = '$base$endPunct';
        continue;
      }
      out.add(tok);
    }

    return out.join(' ');
  }

  /// Regional & conversational comfort-zone vocabulary hints injected into native
  /// streaming speech recognizers (`SFSpeechRecognizer.contextualStrings`) to improve
  /// recognition of natural regional phrasing & subtle acoustic details.
  static List<String> contextualHintsForLanguage(String isoCode) {
    final base = isoCode.split('-').first.toLowerCase();
    switch (base) {
      case 'ml':
        return const <String>[
          'എന്താണ് പാട്',
          'എന്താ പാട്',
          'സുഖമല്ലേ',
          'സുഖമാണോ',
          'അത് ഇത്',
          'എന്തൊക്കെയുണ്ട് വിശേഷം',
          'സീനില്ല',
          'കുഴപ്പമില്ല',
          'അടിപൊളി',
          'പൊളിച്ചു',
          'കേൾക്കുന്നുണ്ടോ',
          'മനസ്സിലായോ',
          'ശരിയാക്കാം',
          'വരുന്നുണ്ടോ',
          'പോവാണോ',
        ];
      case 'hi':
        return const <String>[
          'क्या हाल है',
          'सब बढ़िया',
          'कोई बात नहीं',
          'ठीक है',
          'कहाँ हो',
          'आ रहा हूँ',
          'समझ गया',
          'बिल्कुल',
          'नमस्ते',
          'शुभ संध्या',
        ];
      case 'ta':
        return const <String>[
          'என்ன பாஸ்',
          'சௌக்கியமா',
          'நல்லா இருக்கீங்களா',
          'பிரச்சனை இல்லை',
          'சாப்பிட்டீங்களா',
          'சூப்பர்',
          'வணக்கம்',
        ];
      case 'ar':
        return const <String>[
          'شو الأخبار',
          'كيف الحال',
          'يعطيك العافية',
          'ما في مشكلة',
          'إن شاء الله',
          'مساء الخير',
          'صباح الخير',
        ];
      case 'en':
      default:
        return const <String>[
          "what's up",
          'doing well',
          'this and that',
          'no worries',
          'sounds good',
          'let me know',
          'right away',
          'schedule',
          'reschedule',
          'confirm',
          'attached',
          'update',
          'regards',
        ];
    }
  }

  /// Stabilizes post-ASR regional & colloquial contractions across Malabar,
  /// Central Kerala, Travancore Malayalam, Tamil, Hindi, Arabic, and casual English
  /// WITHOUT altering the speaker's natural comfort-zone register.
  static String normalizeColloquialTranscript(
    String raw, {
    required String isoCode,
  }) {
    var s = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
    if (s.isEmpty) return '';

    final base = isoCode.split('-').first.toLowerCase();

    if (base == 'ml') {
      s = _normalizeMalayalamComfortSpeech(s);
    } else if (base == 'ta') {
      s = _normalizeTamilComfortSpeech(s);
    } else if (base == 'hi') {
      s = _normalizeHindiComfortSpeech(s);
    }

    s = compressSpeechStutters(s, isoCode: base);
    return s;
  }

  static String _normalizeMalayalamComfortSpeech(String input) {
    var s = input;

    // 1. Malabar / Kozhikode / Thrissur / Kochi / Travancore comfort-zone CTC repairs:
    //    - "എന്താണ് പാട" / "എന്താണ് പാടു" / "എന്താ പാട" -> "എന്താണ് പാട്" / "എന്താ പാട്"
    s = s.replaceAllMapped(
      RegExp(r'(എന്താണ്|എന്താ|എന്താപ്പാ)\s+പാ(?:ട|ടു|ട്ട്)(?=\s|[?.!,]|$)'),
      (m) => '${m.group(1)} പാട്',
    );

    //    - "സുഖം അല്ലേ" / "സുഖം അല്ലെ" / "സുഖമല്ലെ" -> "സുഖമല്ലേ"
    s = s
        .replaceAll(RegExp(r'സുഖം\s+അല്ല[േെ]'), 'സുഖമല്ലേ')
        .replaceAll(RegExp(r'സുഖമല്ലെ(?=\s|[?.!,]|$)'), 'സുഖമല്ലേ')
        .replaceAll(RegExp(r'സുഖാണോ(?=\s|[?.!,]|$)'), 'സുഖമാണോ')
        .replaceAll(RegExp(r'സുഖല്ലേ(?=\s|[?.!,]|$)'), 'സുഖമല്ലേ');

    //    - "അത്ഇത്" / "അതു ഇതു" / "അതുഇതു" -> "അത് ഇത്"
    s = s
        .replaceAll('അത്ഇത്', 'അത് ഇത്')
        .replaceAll('അതുഇതു', 'അത് ഇത്')
        .replaceAll(RegExp(r'അതു\s+ഇതു(?=\s|[?.!,]|$)'), 'അത് ഇത്');

    //    - Everyday colloquial Malayalam contractions & samvruthokaram/chillu fixes
    const colloquialFixes = <String, String>{
      'എന്തൊക്കെയുണ്ട ': 'എന്തൊക്കെയുണ്ട് ',
      'എന്തൊക്കെ ഉണ്ട': 'എന്തൊക്കെയുണ്ട്',
      'കുഴപ്പം ഇല്ല': 'കുഴപ്പമില്ല',
      'സീൻ ഇല്ല': 'സീനില്ല',
      'സീനില്ലാ': 'സീനില്ല',
      'മനസിലായോ': 'മനസ്സിലായോ',
      'മനസിലായി': 'മനസ്സിലായി',
      'കേൾക്കുന്നുണ്ടൊ': 'കേൾക്കുന്നുണ്ടോ',
      'വരുന്നുണ്ടൊ': 'വരുന്നുണ്ടോ',
      'പോവാണൊ': 'പോവാണോ',
      'എവിടെയാ ': 'എവിടെയാ ',
      'അടി പൊളി': 'അടിപൊളി',
      'ശരി ആക്കാം': 'ശരിയാക്കാം',
    };
    colloquialFixes.forEach((wrong, right) {
      s = s.replaceAll(wrong, right);
    });

    if (s.endsWith('എന്തൊക്കെയുണ്ട')) {
      s = '${s.substring(0, s.length - 'എന്തൊക്കെയുണ്ട'.length)}എന്തൊക്കെയുണ്ട്';
    }

    // Separate comfort-zone greeting clauses naturally with '?' so reading & NMT are crisp:
    // e.g., "എന്താണ് പാട് സുഖമല്ലേ" -> "എന്താണ് പാട്? സുഖമല്ലേ?"
    s = s.replaceAllMapped(
      RegExp(r'((?:എന്താണ്|എന്താ|എന്താപ്പാ)\s+പാട്)\s+(?=\S)'),
      (m) => '${m.group(1)}? ',
    );
    if (RegExp(r'(?:എന്താണ്|എന്താ|എന്താപ്പാ)\s+പാട്$').hasMatch(s)) {
      s = '$s?';
    }

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _normalizeTamilComfortSpeech(String input) {
    return input
        .replaceAll('நல்லா இருக்கீங்கள', 'நல்லா இருக்கீங்களா')
        .replaceAll('சாப்டீங்களா', 'சாப்பிட்டீங்களா')
        .replaceAll('பிரச்சனை இல்ல', 'பிரச்சனை இல்லை');
  }

  static String _normalizeHindiComfortSpeech(String input) {
    return input
        .replaceAll('क्या हाल चाल है', 'क्या हाल-चाल है')
        .replaceAll('सब बढिया', 'सब बढ़िया');
  }

  /// Resolves regional idioms & comfort-zone slang into semantically unambiguous
  /// phrasing right BEFORE machine translation so colloquial Malayalam, Tamil,
  /// Hindi, and Arabic translate by **real human meaning** instead of literal words!
  ///
  /// Example:
  /// - `"എന്താണ് പാട്? സുഖമല്ലേ?"` -> English `"How are things going? Doing well, right?"`
  ///   (instead of literal NMT `"What is the scar? Isn't it comfortable?"`!)
  /// - `"അത് ഇത് ഒക്കെ സംസാരിച്ചു"` -> `"We talked about this and that"`
  static String prepareColloquialForTranslation(
    String sourceText, {
    required String sourceIso,
    required String targetIso,
  }) {
    var s = compressSpeechStutters(sourceText, isoCode: sourceIso);
    if (s.isEmpty) return '';

    final tgt = targetIso.split('-').first.toLowerCase();
    final hasMalayalam = RegExp(r'[\u0D00-\u0D7F]').hasMatch(s);
    final hasTamil = RegExp(r'[\u0B80-\u0BFF]').hasMatch(s);
    final hasHindi = RegExp(r'[\u0900-\u097F]').hasMatch(s);

    if (hasMalayalam && tgt != 'ml') {
      s = _normalizeMalayalamComfortSpeech(s);

      // Direct pragmatic Malayalam -> Standard Malayalam / English semantic bridges
      // so Google GTX / Lingva / Offline NMT translates the EXACT intended meaning
      // into ANY of the 209 target languages!
      if (tgt == 'en') {
        s = _rewriteMalayalamColloquialToEnglishCues(s);
      } else {
        s = _rewriteMalayalamSlangToClearStandardMalayalam(s);
      }
    } else if (hasTamil && tgt != 'ta') {
      s = _normalizeTamilComfortSpeech(s);
      s = s
          .replaceAll('என்ன பாஸ்', 'வணக்கம் நண்பரே, எப்படி இருக்கிறீர்கள்')
          .replaceAll('சௌக்கியமா', 'நீங்கள் நலமாக இருக்கிறீர்களா');
    } else if (hasHindi && tgt != 'hi') {
      s = _normalizeHindiComfortSpeech(s);
      s = s.replaceAll('कोई सीन नहीं', 'कोई समस्या नहीं है');
    }

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Maps non-compositional Malabar/Kochi/Travancore Malayalam slang into
  /// crystal-clear standard Malayalam equivalents when translating to Hindi,
  /// Arabic, Tamil, Spanish, French, etc., so pivot NMT preserves 100% accuracy!
  static String _rewriteMalayalamSlangToClearStandardMalayalam(String input) {
    var s = input;
    s = s.replaceAll(
      RegExp(r'(?:എന്താണ്|എന്താ|എന്താപ്പാ)\s+പാട്\??'),
      'എന്തൊക്കെയുണ്ട് വിശേഷം?',
    );
    s = s.replaceAll(
      RegExp(r'സുഖമല്ലേ\??'),
      'നിങ്ങൾക്ക് സുഖമാണല്ലോ അല്ലേ?',
    );
    s = s.replaceAll(
      RegExp(r'ഒരു\s+സീനുമില്ല|സീനില്ല'),
      'ഒരു പ്രശ്നവുമില്ല',
    );
    s = s.replaceAll(
      RegExp(r'(?<!\S)അത്\s+ഇത്(?!\S)'),
      'അതും ഇതും പല കാര്യങ്ങളും',
    );
    s = s.replaceAll(
      RegExp(r'(?<!\S)പൊളിച്ചു(?!\S)'),
      'വളരെ മികച്ചതായി',
    );
    s = s.replaceAll(
      RegExp(r'(?<!\S)അടിപൊളി(?!\S)'),
      'വളരെ മികച്ചത്',
    );
    s = s.replaceAll(
      RegExp(r'(?<!\S)ചുമ്മാ(?!\S)'),
      'വെറുതെ',
    );
    return s;
  }

  /// Maps Malabar/Central/Travancore comfort-zone Malayalam clauses cleanly
  /// for Malayalam -> English translation so mixed & pure colloquial sentences
  /// read like natural, native human English!
  static String _rewriteMalayalamColloquialToEnglishCues(String input) {
    var s = input;

    // Exact whole-utterance fast-paths for common everyday Malayalam greetings
    final normalizedKey = s
        .replaceAll(RegExp(r'[?.!,]+'), ' ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    const exactEnglishEquivalents = <String, String>{
      'എന്താണ് പാട്': 'How are things going?',
      'എന്താ പാട്': "What's up? How are things going?",
      'സുഖമല്ലേ': 'Doing well, right?',
      'എന്താണ് പാട് സുഖമല്ലേ': 'How are things going? Doing well, right?',
      'എന്താ പാട് സുഖമല്ലേ': "What's up? Doing well, right?",
      'എന്താണ് പാട് സുഖമാണോ': 'How are things going? Are you doing well?',
      'ഹലോ എന്താണ് പാട് സുഖമല്ലേ':
          'Hello! How are things going? Doing well, right?',
      'എന്തൊക്കെയുണ്ട് വിശേഷം': "How are things? What's new?",
      'എന്തൊക്കെയുണ്ട് വിശേഷം സുഖമല്ലേ':
          "What's new? Hope you're doing well, right?",
      'അത് ഇത്': 'This and that.',
      'സീനില്ല': 'No problem at all.',
      'കുഴപ്പമില്ല': 'No problem, all good.',
      'അടിപൊളി': 'Awesome!',
      'പൊളിച്ചു': 'That was awesome!',
      'എവിടാ': 'Where are you?',
      'എവിടെയാ': 'Where are you?',
      'പോവാണോ': 'Are you heading out?',
      'കഴിച്ചോ': 'Did you eat?',
    };

    final directHit = exactEnglishEquivalents[normalizedKey];
    if (directHit != null) {
      return directHit;
    }

    // Compositional phrase-level substitution inside longer Malayalam sentences
    // (Google GTX seamlessly handles mixed Malayalam + English clauses when translating -> 'en'!)
    s = s.replaceAll(
      RegExp(r'(?:എന്താണ്|എന്താ|എന്താപ്പാ)\s+പാട്\??'),
      'How are things going?',
    );
    s = s.replaceAll(
      RegExp(r'സുഖമല്ലേ\??'),
      'Doing well, right?',
    );
    s = s.replaceAll(
      RegExp(r'ഒരു\s+സീനുമില്ല|സീനില്ല'),
      'no problem at all',
    );
    s = s.replaceAll(
      RegExp(r'(?<!\S)അത്\s+ഇത്(?!\S)'),
      'this and that',
    );
    s = s.replaceAll(
      RegExp(r'(?<!\S)അടിപൊളി(?!\S)'),
      'awesome',
    );
    s = s.replaceAll(
      RegExp(r'(?<!\S)പൊളിച്ചു(?!\S)'),
      'awesome',
    );
    s = s.replaceAll(
      RegExp(r'(?<!\S)ചുമ്മാ(?!\S)'),
      'just casually',
    );
    return s;
  }
}
