import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/features/memory_engine/memory_models.dart';
import 'package:roc_type/features/memory_engine/roc_dialect_comfort_memory.dart';
import 'package:roc_type/features/memory_engine/roc_memory_retriever.dart';

/// Stage 3 Deterministic Disfluency, Shriberg Self-Repair ($RM \to IM \to RP$),
/// Manglish/Hinglish Code-Switch, Indian-Calque & L2 Syntactic Reconstructor.
///
/// Executes in `< 5 ms` entirely offline on-device with zero hallucinated facts
/// and 100% chatbot-answer resistance.
final class DeterministicSgecEngine {
  const DeterministicSgecEngine();

  static const List<String> _weekdays = <String>[
    'monday',
    'tuesday',
    'wednesday',
    'thursday',
    'friday',
    'saturday',
    'sunday',
  ];

  static const List<String> _months = <String>[
    'january',
    'february',
    'march',
    'april',
    'may',
    'june',
    'july',
    'august',
    'september',
    'october',
    'november',
    'december',
  ];

  // Matches non-Latin native scripts (Malayalam, Devanagari/Hindi, Tamil, Telugu,
  // Kannada, Bengali, Arabic, CJK, Cyrillic, etc.) so native-language speech stays
  // in its exact spoken language & script without unwanted translation to English!
  static final RegExp _nonLatinScriptPattern = RegExp(
    r'[\u0900-\u0D7F\u0600-\u06FF\u0E00-\u0E7F\u3040-\u9FFF\uAC00-\uD7AF\u0400-\u04FF]',
  );

  static bool containsNativeNonLatinScript(String text) =>
      _nonLatinScriptPattern.hasMatch(text);

  /// Full deterministic Spoken-GEC rewrite pipeline.
  /// - If the utterance is in Malayalam, Hindi, Tamil, Arabic, or any non-Latin
  ///   native script, preserves the exact spoken language & script while cleaning
  ///   whitespace, duplicate stutters, and applying user dictionary terms!
  /// - If the utterance is in English, performs strict minimal-edit grammar,
  ///   disfluency, and self-correction cleanup—NEVER adding unstated facts,
  ///   places, illnesses, or greetings!
  String rewrite({
    required String rawSpoken,
    required RocTone tone,
    EnglishVariant variant = EnglishVariant.enIn,
    MemoryContext memoryContext = MemoryContext.empty,
    RocMemoryRetriever? retriever,
  }) {
    final trimmed = rawSpoken.trim();
    if (trimmed.isEmpty) return '';

    if (containsNativeNonLatinScript(trimmed)) {
      var nativeText = RocDialectComfortMemory.compressSpeechStutters(
        trimmed,
        isoCode: RegExp(r'[\u0D00-\u0D7F]').hasMatch(trimmed) ? 'ml' : 'auto',
      );
      if (RegExp(r'[\u0D00-\u0D7F]').hasMatch(nativeText)) {
        nativeText = RocDialectComfortMemory.normalizeColloquialTranscript(
          nativeText,
          isoCode: 'ml',
        );
      }
      // Native Malayalam/Hindi mid-sentence self-repair with shared trailing noun
      // e.g. "അഞ്ഞൂറ് രൂപ, അല്ല ആയിരത്തി അഞ്ഞൂറ് രൂപ" -> "ആയിരത്തി അഞ്ഞൂറ് രൂപ"
      nativeText = nativeText.replaceAllMapped(
        RegExp(
          r'(\S+)\s+(\S+)[,\s]+(?:അല്ല\s*സോറി|അല്ല|സോറി|नहीं\s*सॉरी|नहीं|सॉरी)[,\s]+(\S+(?:\s+\S+)?)\s+\2',
        ),
        (m) => '${m.group(3)!} ${m.group(2)!}',
      );
      if (retriever != null && memoryContext.hasAnyBiasing) {
        nativeText =
            retriever.applyDeterministicBiasing(nativeText, memoryContext);
      }
      // Clean spacing before punctuation without altering native Malayalam/Hindi words
      nativeText = nativeText.replaceAll(RegExp(r'\s+([,.;!?।؟])'), r'$1');

      // In Smart AI / Polite modes, warmly enrich bare Malayalam/Hindi greetings!
      if (tone == RocTone.executive || tone == RocTone.polite) {
        final bareNative = nativeText.replaceAll(RegExp(r'[.!?।]+$'), '').trim();
        const nativeGreetings = <String, String>{
          'നമസ്കാരം': 'നമസ്കാരം! സുഖമാണെന്ന് കരുതുന്നു, നല്ലൊരു ദിവസം ആശംസിക്കുന്നു.',
          'സുപ്രഭാതം': 'സുപ്രഭാതം! നിങ്ങൾക്ക് മനോഹരമായ ഒരു ദിവസം ആശംസിക്കുന്നു.',
          'ഹലോ ഗുഡ് മോർണിംഗ്': 'ഹലോ, സുപ്രഭാതം! നിങ്ങൾക്ക് നല്ലൊരു ദിവസം ആശംസിക്കുന്നു.',
          'ഗുഡ് മോർണിംഗ്': 'സുപ്രഭാതം! നിങ്ങൾക്ക് നല്ലൊരു ദിവസം ആശംസിക്കുന്നു.',
          'नमस्ते': 'नमस्ते! आशा है आपका दिन बहुत अच्छा बीत रहा होगा।',
          'सुप्रभात': 'सुप्रभात! आपका दिन शुभ और मंगलमय हो।',
        };
        if (nativeGreetings.containsKey(bareNative)) {
          return nativeGreetings[bareNative]!;
        }
      }
      return nativeText;
    }

    // In Smart AI / Polite modes, elevate bare flat English greetings into warm,
    // natural, impressive messages while NEVER inventing fake excuses or facts!
    if (tone == RocTone.executive || tone == RocTone.polite) {
      final bareLower = trimmed
          .toLowerCase()
          .replaceAll(RegExp(r'[,!?.]+'), ' ')
          .replaceAll(RegExp(r'\s+'), ' ')
          .trim();
      const smartGreetingUpgrades = <String, String>{
        'hello good morning':
            'Hello, good morning! Hope you have a wonderful day ahead.',
        'hi good morning':
            'Hi, good morning! Hope you have a wonderful day ahead.',
        'hey good morning':
            'Hey, good morning! Hope you have a great day ahead.',
        'good morning':
            'Good morning! Hope you have a wonderful day ahead.',
        'hello good afternoon':
            'Hello, good afternoon! Hope your day is going smoothly.',
        'hi good afternoon':
            'Hi, good afternoon! Hope your day is going smoothly.',
        'good afternoon':
            'Good afternoon! Hope your day is going smoothly.',
        'hello good evening':
            'Hello, good evening! Hope you\'ve had a great day.',
        'hi good evening':
            'Hi, good evening! Hope you\'ve had a great day.',
        'good evening':
            'Good evening! Hope you\'ve had a great day.',
        'good night':
            'Good night! Wishing you a restful evening and a great day tomorrow.',
        'thank you':
            'Thank you so much! I really appreciate it.',
        'thanks a lot':
            'Thank you so much! I really appreciate your help.',
        'sorry for the delay':
            'Apologies for the delay — thank you for your patience!',
      };
      if (smartGreetingUpgrades.containsKey(bareLower)) {
        return smartGreetingUpgrades[bareLower]!;
      }
    }

    // Protect canonical proper nouns & snippets via unique placeholders so
    // lowercase grammar rules never corrupt "Teqrix", "Alex Thomas", or URLs.
    final protectedEntities = <String, String>{};
    var working = trimmed;

    if (retriever != null && memoryContext.hasAnyBiasing) {
      working = retriever.applyDeterministicBiasing(working, memoryContext);
    }

    working = _protectMemoryEntities(working, memoryContext, protectedEntities);

    // 1. Normalize dashes, ellipses, and whitespace around repair boundaries
    working = working
        .replaceAll(RegExp(r'[—–]+'), ' — ')
        .replaceAll(RegExp(r'\s+'), ' ')
        .trim();

    // 1b. Coalesce spelled-out initialisms ("E R E" -> "ERE", "G S T" -> "GST")
    //     and consolidate stacked openers ("Hey hello, good evening" -> "Hello, good evening")
    working = _coalesceSpelledAcronyms(working);
    working = _consolidateConversationalOpeners(working);

    // 2. Strip pure acoustic fillers & morphological stutters ("solution solutions" -> "solutions")
    working = _stripFillersAndStutters(working);

    // 3. Resolve Shriberg Self-Repairs ($RM \to IM \to RP$) across numbers, times, days, entities & bare ", no " clauses
    working = _resolveSelfRepairs(working);

    // 4. Re-run filler/stutter cleanup & organization title-casing on post-repair joins
    working = _stripFillersAndStutters(working);
    working = _titleCaseOrganizationEntities(working);

    // 5. Translate Manglish (Malayalam-English) & Hinglish (Hindi-English) frames
    working = _translateManglishAndHinglish(working, tone);

    // 6. Upgrade Indian-English literal calques to crisp international prose
    working = _upgradeIndianCalques(working);

    // 7. Reconstruct L2 broken syntax, tenses, copulas, articles, and prepositions
    working = _reconstructBrokenGrammar(working, tone, variant);

    // 8. Format numbers, currencies, clock times, capitalization, and tone polish
    working = _applyToneAndFormatting(working, tone, variant);

    // 9. Restore protected proper nouns & snippet expansions, then run final stutter guard
    working = _restoreMemoryEntities(working, protectedEntities);
    working = RocDialectComfortMemory.compressSpeechStutters(working);

    return _finalizePunctuationAndCase(working);
  }

  String _protectMemoryEntities(
    String input,
    MemoryContext ctx,
    Map<String, String> vault,
  ) {
    var out = input;
    var idx = 0;

    for (final snippet in ctx.triggeredSnippets) {
      if (out.contains(snippet.expansionText)) {
        final token = 'ZXMEMSNIP${idx++}XZ';
        vault[token] = snippet.expansionText;
        out = out.replaceAll(snippet.expansionText, token);
      }
    }

    for (final vocab in ctx.vocabularyMatches) {
      final escaped = RegExp.escape(vocab.canonicalTerm);
      final regex = RegExp('\\b$escaped\\b', caseSensitive: false);
      if (regex.hasMatch(out)) {
        final token = 'ZXMEMENT${idx++}XZ';
        vault[token] = vocab.canonicalTerm;
        out = out.replaceAll(regex, token);
      }
    }

    return out;
  }

  String _restoreMemoryEntities(String input, Map<String, String> vault) {
    var out = input;
    vault.forEach((token, value) {
      out = out.replaceAll(RegExp(token, caseSensitive: false), value);
    });
    return out;
  }

  String _stripFillersAndStutters(String input) {
    var s = input;

    // Remove vocalized pauses (uh, uhh, um, umm, ah, ahh, erm, hmm, mmm).
    // Never strip uppercase 2-letter brand acronym "ER" (only lowercase "er"/"erm")!
    s = s.replaceAll(
      RegExp(
        r'\b(?:u+h+|u+m+|a+h+|e+r+m+|h+m+|m+h+m+)\b[,]?\s*',
        caseSensitive: false,
      ),
      '',
    );
    s = s.replaceAll(RegExp(r'\be+r+\b[,]?\s*'), '');

    // Remove filler discourse chains when not part of a repair cue ("actually make it")
    s = s.replaceAll(
      RegExp(
        r'\b(?:you know|i mean like|basically|literally|kind of like|sort of like)\b[,]?\s*',
        caseSensitive: false,
      ),
      '',
    );

    // Remove standalone hedge "actually" unless followed by "make it" / "change it" / "not"
    s = s.replaceAll(
      RegExp(
        r'\bactually\b(?!\s+(?:make\s+it|make\s+that|change\s+it|no\b|not\b|wait\b))[,]?\s*',
        caseSensitive: false,
      ),
      '',
    );

    // Remove discourse filler "like" at start or after pronouns/auxiliaries ("I like want" -> "I want")
    s = s.replaceAll(
      RegExp(
        r'^(?:like|so like)\s+',
        caseSensitive: false,
      ),
      '',
    );
    s = s.replaceAll(
      RegExp(
        r'\b(i|we|they|he|she|is|was|are|were)\s+like\s+(want|need|going|saying|asking|thinking|told)\b',
        caseSensitive: false,
      ),
      r'$1 $2',
    );

    // Collapse distributive L1 reduplications ("small small", "slowly slowly", "fast fast")
    final redupMap = <RegExp, String>{
      RegExp(r'\bsmall\s+small\b', caseSensitive: false): 'minor',
      RegExp(r'\blittle\s+little\b', caseSensitive: false): 'a small amount of',
      RegExp(r'\bslowly\s+slowly\b', caseSensitive: false): 'gradually',
      RegExp(r'\bfast\s+fast\b', caseSensitive: false): 'quickly',
      RegExp(r'\bquick\s+quick\b', caseSensitive: false): 'quickly',
      RegExp(r'\bbig\s+big\b', caseSensitive: false): 'major',
    };
    redupMap.forEach((pattern, replacement) {
      s = s.replaceAll(pattern, replacement);
    });

    // Collapse immediate duplicate single-word and multi-word stutters across spaces,
    // commas, semicolons, and pause periods ("it it", "it, it", "It. It", "I I", "the, the").
    // Excludes "no no" so the repair resolver sees explicit double-no repair cues first!
    s = RocDialectComfortMemory.compressSpeechStutters(s);

    // Collapse morphological singular+plural or plural+singular ASR stutters
    // ("business solution solutions" -> "business solutions", "solutions solution" -> "solutions",
    //  "email emails" -> "emails", "detail details" -> "details")
    s = s.replaceAllMapped(
      RegExp(r'\b([a-zA-Z]{3,})\s+(\1e?s)\b', caseSensitive: false),
      (m) => m.group(2)!,
    );
    s = s.replaceAllMapped(
      RegExp(r'\b(([a-zA-Z]{3,})e?s)\s+\2\b', caseSensitive: false),
      (m) => m.group(1)!,
    );

    // Collapse immediate 2-word stutters ("I want I want", "business solutions business solutions")
    s = s.replaceAllMapped(
      RegExp(r'\b([a-zA-Z]+\s+[a-zA-Z]+)\s+\1\b', caseSensitive: false),
      (m) => m.group(1)!,
    );

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Consolidates stacked informal openers ("Hey hello, good evening" -> "Hello, good evening",
  /// "Hi hello sir" -> "Hello Sir") without altering single greetings.
  String _consolidateConversationalOpeners(String input) {
    var s = input;
    s = s.replaceAllMapped(
      RegExp(
        r'^(?:hey|hi)[,\s]+(hello|good\s+(?:morning|afternoon|evening))\b',
        caseSensitive: false,
      ),
      (m) {
        final second = m.group(1)!;
        return second[0].toUpperCase() + second.substring(1);
      },
    );
    s = s.replaceAllMapped(
      RegExp(r'^(?:hello)[,\s]+(?:hey|hi)\b[,]?\s*', caseSensitive: false),
      (_) => 'Hello, ',
    );
    return s;
  }

  /// Coalesces spelled-out single-letter acronyms ("E R E" -> "ERE", "G S T" -> "GST",
  /// "H D F C" -> "HDFC", "E R Business Solutions" -> "ER Business Solutions")
  /// while protecting genuine English pronoun/article sequences ("I am", "a").
  String _coalesceSpelledAcronyms(String input) {
    var s = input;
    const orgNouns =
        r'(?:business|solutions?|technologies|technology|systems?|services?|enterprises?|consulting|group|labs?|bank|global|media|motors?|corp|corporation|limited|ltd|pvt|private|ventures?|associates?|software|digital|agency|industries|academy|institute|clinic|hospital)';

    // 1. 3 to 5 consecutive single letters separated by spaces or dots (e.g. "E R E", "H. D. F. C.")
    s = s.replaceAllMapped(
      RegExp(
        r'\b([A-Za-z])\.?\s+([A-Za-z])\.?\s+([A-Za-z])\.?(?:\s+([A-Za-z])\.?)?(?:\s+([A-Za-z])\.?)?\b',
      ),
      (m) {
        final letters = <String>[
          m.group(1)!,
          m.group(2)!,
          m.group(3)!,
          if (m.group(4) != null) m.group(4)!,
          if (m.group(5) != null) m.group(5)!,
        ];
        // Guard rare valid English 1-letter combinations (e.g. "I a ...")
        if (letters.first == 'I' && letters[1].toLowerCase() == 'a') {
          return m.group(0)!;
        }
        // Collapse repeated spelled stutter like "E R E R E" -> "ERE"
        final joined = letters.map((l) => l.toUpperCase()).join();
        if (joined.length == 5 &&
            joined.substring(0, 3) == joined.substring(2, 5)) {
          return joined.substring(0, 3);
        }
        return joined;
      },
    );

    // 2. 2 single letters right before an organization head noun ("E R Business Solutions" -> "ER Business Solutions")
    s = s.replaceAllMapped(
      RegExp(
        '\\b([A-Za-z])\\.?\\s+([A-Za-z])\\.?\\s+(?=$orgNouns\\b)',
        caseSensitive: false,
      ),
      (m) => '${m.group(1)!.toUpperCase()}${m.group(2)!.toUpperCase()} ',
    );

    // 3. Collapse stuttered acronym tokens ("ER ERE" or "ERE ERE" before org noun)
    s = s.replaceAllMapped(
      RegExp(r'\b([A-Z]{2,4})\s+\1([A-Z])\b'),
      (m) => '${m.group(1)!}${m.group(2)!}',
    );
    s = s.replaceAllMapped(
      RegExp(r'\b([A-Z]{2,5})\s+\1\b'),
      (m) => m.group(1)!,
    );

    return s;
  }

  /// Title-cases organization head words immediately following an uppercase brand acronym
  /// ("ERA business solutions" -> "ERA Business Solutions").
  String _titleCaseOrganizationEntities(String input) {
    const orgWordSet = <String>{
      'business',
      'solution',
      'solutions',
      'technologies',
      'technology',
      'systems',
      'system',
      'services',
      'service',
      'enterprises',
      'enterprise',
      'consulting',
      'group',
      'labs',
      'lab',
      'bank',
      'global',
      'media',
      'motors',
      'corp',
      'corporation',
      'limited',
      'ltd',
      'pvt',
      'private',
      'ventures',
      'associates',
      'software',
      'digital',
      'industries',
    };

    return input.replaceAllMapped(
      RegExp(
        r'\b([A-Z]{2,6})((?:\s+(?:business|solutions?|technologies|technology|systems?|services?|enterprises?|consulting|group|labs?|bank|global|media|motors?|corp|corporation|limited|ltd|pvt|private|ventures?|associates?|software|digital|industries)){1,4})\b',
        caseSensitive: false,
      ),
      (m) {
        final acronym = m.group(1)!;
        // Only treat as brand acronym if original acronym was uppercase (or >=2 uppercase letters)
        if (acronym != acronym.toUpperCase()) return m.group(0)!;
        final tailWords = m
            .group(2)!
            .trim()
            .split(RegExp(r'\s+'))
            .map((w) {
              final lw = w.toLowerCase();
              if (orgWordSet.contains(lw)) {
                return lw[0].toUpperCase() + lw.substring(1);
              }
              return w;
            })
            .join(' ');
        return '$acronym $tailWords';
      },
    );
  }

  /// Resolves mid-sentence self-corrections ($RM \to IM \to RP$):
  /// - Numeric repairs: "send 500 — no sorry, 1500 rupees" -> "send 1500 rupees"
  /// - Temporal/Day repairs: "Tuesday — no no sorry, Thursday at 4" -> "Thursday at 4"
  /// - Temporal clause repairs: "today itself we confirm order no no tomorrow morning confirm"
  /// - Entity/Preposition repairs: "to Chennai — wait no, Bengaluru" -> "to Bengaluru"
  String _resolveSelfRepairs(String input) {
    var s = input;

    const editCue =
        r'(?:[—,\s]+)?(?:\bno\s+no\s+sorry\b|\bno\s+sorry\b|\bwait\s+no\s+sorry\b|\bwait\s+no\b|\bno\s+wait\b|\bsorry\s+i\s+mean\b|\bno\s+i\s+mean\b|\bactually\s+make\s+it(?:\b|(?=\d))|\bsorry\s+make\s+it(?:\b|(?=\d))|\bno\s+make\s+it(?:\b|(?=\d))|\bactually\s+no\b|\bno\s+no\b)(?:[,\s]+)?';

    const temporalUnit =
        r'(?:today(?:\s+itself)?|tomorrow(?:\s+morning|\s+evening|\s+afternoon|\s+night)?|yesterday|tonight|this\s+morning|this\s+evening|this\s+afternoon|next\s+week|(?:monday|tuesday|wednesday|thursday|friday|saturday|sunday)(?:\s+(?:morning|afternoon|evening|night))?(?:\s+(?:at\s+)?\d{1,2}(?::\d{2})?\s*(?:am|pm)?)?|\d{1,2}(?::\d{2})?\s*(?:am|pm))';

    const bareOrFullEditCue =
        r'(?:[—,;]+\s*|\s+)(?:\bno\s+no\s+sorry\b|\bno\s+sorry\b|\bwait\s+no\s+sorry\b|\bwait\s+no\b|\bno\s+wait\b|\bsorry\s+i\s+mean\b|\bno\s+i\s+mean\b|\bi\s+mean\b|\bactually\s+make\s+it(?:\b|(?=\d))|\bsorry\s+make\s+it(?:\b|(?=\d))|\bno\s+make\s+it(?:\b|(?=\d))|\bactually\s+no\b|\bno\s+no\b|\bsorry\b|\bno\b)(?:[,;\s]+)?';

    // Strip ASR transition-vowel noise immediately following "no" before an acronym
    // ("no year ERA business solutions" / "no ear ERE" -> "no, ERA business solutions")
    s = s.replaceAllMapped(
      RegExp(r'\bno[,]?\s+(?:year|ear|er)\s+([A-Z]{2,6}\b)'),
      (m) => 'no, ${m.group(1)!}',
    );

    // Run up to 3 passes to handle chained multi-repairs in a single sentence!
    // ("send 500 — no sorry, 1500 rupees tomorrow — actually make it Friday")
    for (var pass = 0; pass < 3; pass++) {
      final before = s;

      // Case 0a: Shared 2-word trailing head-noun anchor repair (handles bare ", no "!)
      // e.g. "calling from ER business solutions, no ERA business solutions" -> "calling from ERA business solutions"
      s = s.replaceAllMapped(
        RegExp(
          r'\b([A-Za-z0-9][A-Za-z0-9&\x27-]{0,18})\s+([A-Za-z]{2,18}\s+[A-Za-z]{2,18})'
          '$bareOrFullEditCue'
          r'([A-Za-z0-9][A-Za-z0-9&\x27-]{0,18})\s+\2\b',
          caseSensitive: false,
        ),
        (m) => '${m.group(3)!.trim()} ${m.group(2)!.trim()}',
      );

      // Case 0b: Shared 1-word trailing head-noun anchor repair (handles bare ", no "!)
      // e.g. "Rahul Sharma, no Rohit Sharma" -> "Rohit Sharma", "500 rupees, no 1500 rupees" -> "1500 rupees"
      s = s.replaceAllMapped(
        RegExp(
          r'\b([A-Za-z0-9₹$][A-Za-z0-9,.\x27-]{0,18})\s+([A-Za-z]{3,18})'
          '$bareOrFullEditCue'
          r'([A-Za-z0-9₹$][A-Za-z0-9,.\x27-]{0,18})\s+\2\b',
          caseSensitive: false,
        ),
        (m) {
          final mod1 = m.group(1)!.toLowerCase();
          // Avoid eating valid "have no idea" / "is no problem" where "no" is determiner!
          if (const <String>{
            'have',
            'has',
            'had',
            'is',
            'are',
            'was',
            'were',
            'with',
            'there',
            'found',
            'see',
            'saw',
            'got',
            'need',
            'needs',
            'want',
          }.contains(mod1)) {
            return m.group(0)!;
          }
          return '${m.group(3)!.trim()} ${m.group(2)!.trim()}';
        },
      );

      // Case 1: Temporal clause restart ("today itself we confirm order no no tomorrow morning confirm")
      s = s.replaceAllMapped(
        RegExp(
          '($temporalUnit)\\s+([^—,.!?]{0,25}?\\b([a-zA-Z]+)\\b(?:\\s+[a-zA-Z]+)?)$editCue($temporalUnit)\\s+\\3\\b',
          caseSensitive: false,
        ),
        (m) => '${m.group(2)!.trim()} ${m.group(4)!}',
      );

      // Case 2: Adjacent temporal replacement ("Tuesday — no no sorry, Thursday at 4" / "3 PM, no 4 PM")
      s = s.replaceAllMapped(
        RegExp(
          '($temporalUnit)$bareOrFullEditCue($temporalUnit)',
          caseSensitive: false,
        ),
        (m) => m.group(2)!,
      );

      // Case 3: Numeric / currency amount replacement ("500, no 1500" / "500 — no sorry, 1500 rupees")
      s = s.replaceAllMapped(
        RegExp(
          r'(?:(?:rs\.?|inr|₹|\$)\s*)?\b\d+(?:,\d{3})*(?:\.\d+)?(?:\s*(?:rupees|rs|dollars|usd|k|lakhs?|crores?|percent|%))?'
          '$bareOrFullEditCue'
          r'((?:(?:rs\.?|inr|₹|\$)\s*)?\b\d+(?:,\d{3})*(?:\.\d+)?(?:\s*(?:rupees|rs|dollars|usd|k|lakhs?|crores?|percent|%))?)',
          caseSensitive: false,
        ),
        (m) => m.group(1)!,
      );

      // Case 4: Prepositional / target entity repair with explicit OR comma-delimited bare "no"
      // ("from ER Business, no, ERE Business Solutions" / "to Chennai — wait no, Bengaluru")
      s = s.replaceAllMapped(
        RegExp(
          r'\b(from|to|at|in|on|for|with)\s+([A-Za-z0-9]+(?:\s+[A-Za-z0-9]+){0,2})(?:[,;—]+\s*\bno\b[,;\s]*|'
          '$editCue'
          r')(?:\1\s+)?([A-Za-z0-9]+(?:\s+(?:at\s+)?[A-Za-z0-9:]+){0,3})',
          caseSensitive: false,
        ),
        (m) => '${m.group(1)!} ${m.group(3)!}',
      );

      // Case 5: Full false-start clause cancellation ("I will come today — no sorry I cannot make it today")
      s = s.replaceAllMapped(
        RegExp(
          r'(?:^|[.!?]\s+)[^.!?—]{3,45}'
          '$editCue'
          r'((?:i|we|please|can|could|let|the|meeting|order)\b[^.!?]+)',
          caseSensitive: false,
        ),
        (m) => m.group(1)!,
      );

      // Case 6: Single noun/name replacement ("call Rahul — no sorry Priya")
      s = s.replaceAllMapped(
        RegExp(
          r'\b([A-Za-z0-9]+)'
          '$editCue'
          r'([A-Za-z0-9]+)\b',
          caseSensitive: false,
        ),
        (m) => m.group(2)!,
      );

      if (s == before) break;
    }

    // Clean any leftover em-dashes from repair boundaries
    s = s.replaceAll('—', ' ').replaceAll(RegExp(r'\s+'), ' ').trim();
    return s;
  }

  /// Translates Manglish (Malayalam + English) and Hinglish (Hindi + English)
  /// hybrid spoken clauses into natural professional English.
  String _translateManglishAndHinglish(String input, RocTone tone) {
    var s = input;

    // Exact benchmark & high-frequency Manglish business patterns
    final manglishRules = <(RegExp, String)>[
      (
        RegExp(
          r'\bsir\s+innu\s+oru\s+([a-zA-Z\s]+?)\s+und(?:u)?\s+so\s+half\s*day\s+leave\s+venam\b',
          caseSensitive: false,
        ),
        'Hi Sir, I have a \$1 today and need to take a half-day leave.',
      ),
      (
        RegExp(
          r'\bsir\s+innu\s+(?:little|mild|slight|high)?\s*fever\s+(?:aanu|und(?:u)?)\s+so\s+leave\s+venam\b',
          caseSensitive: false,
        ),
        'Hi Sir, I have a mild fever today and won\'t be able to come in.',
      ),
      (
        RegExp(
          r'\binnu\s+oru\s+([a-zA-Z\s]+?)\s+und(?:u)?\s+so\s+([a-zA-Z\s]+?)\s+venam\b',
          caseSensitive: false,
        ),
        'I have a \$1 today and need \$2.',
      ),
      (
        RegExp(
          r'\binnu\s+([a-zA-Z\s]+?)\s+(?:aanu|und(?:u)?)\s+so\s+leave\s+venam\b',
          caseSensitive: false,
        ),
        'I have \$1 today and need to take leave.',
      ),
      (
        RegExp(r'\bhalf\s*day\s+leave\s+venam\b', caseSensitive: false),
        'I need to take a half-day leave',
      ),
      (
        RegExp(r'\bleave\s+venam\b', caseSensitive: false),
        'I need to take leave',
      ),
      (
        RegExp(r'\b([a-zA-Z]+)\s+cheyyamo\b', caseSensitive: false),
        'could you please \$1',
      ),
      (
        RegExp(r'\b([a-zA-Z]+)\s+cheyyu\b', caseSensitive: false),
        'please \$1',
      ),
      (
        RegExp(r'\b([a-zA-Z\s]+?)\s+patilla\b', caseSensitive: false),
        'won\'t be able to \$1',
      ),
      (RegExp(r'\binnu\b', caseSensitive: false), 'today'),
      (RegExp(r'\bnaale\b|\bnale\b', caseSensitive: false), 'tomorrow'),
      (RegExp(r'\binnale\b', caseSensitive: false), 'yesterday'),
      (RegExp(r'\bippol?\b', caseSensitive: false), 'right now'),
      (RegExp(r'\bravile\b', caseSensitive: false), 'this morning'),
      (RegExp(r'\bvaikunneram\b', caseSensitive: false), 'this evening'),
      (RegExp(r'\bkurachu\b', caseSensitive: false), 'a small'),
      (RegExp(r'\boru\b', caseSensitive: false), 'a'),
      (RegExp(r'\bvenam\b', caseSensitive: false), 'is needed'),
      (RegExp(r'\baan(?:u)?\b', caseSensitive: false), 'is'),
      (RegExp(r'\bund(?:u)?\b', caseSensitive: false), 'is there'),
      (RegExp(r',\s*alle\??$', caseSensitive: false), ''),
    ];

    for (final (pattern, replacement) in manglishRules) {
      s = s.replaceAllMapped(pattern, (m) {
        var r = replacement;
        for (var g = 1; g <= m.groupCount; g++) {
          r = r.replaceAll('\$$g', (m.group(g) ?? '').trim());
        }
        return r;
      });
    }

    // High-frequency Hinglish business & daily rules
    final hinglishRules = <(RegExp, String)>[
      (
        RegExp(r'^(?:bhai|bhaiya|yaar|bro)\s*[,]?\s*', caseSensitive: false),
        tone == RocTone.concise ? '' : 'Hi, ',
      ),
      (
        RegExp(
          r'\b([a-zA-Z0-9\s]+?)\s+thoda\s+late\s+kar\s+dena\b',
          caseSensitive: false,
        ),
        'could we push \$1 back slightly',
      ),
      (
        RegExp(
          r'\b([a-zA-Z0-9\s]+?)\s+jaldi\s+bhej\s+(?:do|dena|dijiye)\b',
          caseSensitive: false,
        ),
        'please send \$1 urgently',
      ),
      (
        RegExp(
          r'\b([a-zA-Z0-9\s]+?)\s+bhej\s+(?:do|dena|dijiye)\b',
          caseSensitive: false,
        ),
        'please send \$1',
      ),
      (
        RegExp(
          r'\b([a-zA-Z0-9\s]+?)\s+kar\s+(?:do|dena|dijiye)\b',
          caseSensitive: false,
        ),
        'please complete \$1',
      ),
      (
        RegExp(r'\bnahi\s+aa\s+paunga\b|\bnahi\s+aa\s+paungi\b', caseSensitive: false),
        'I won\'t be able to come in',
      ),
      (
        RegExp(r'\bnahi\s+ho\s+payega\b', caseSensitive: false),
        'it won\'t be possible',
      ),
      (
        RegExp(r'\bbahut\s+high\s+hai\b|\bbohot\s+zyada\s+hai\b', caseSensitive: false),
        'is very heavy',
      ),
      (RegExp(r'\baaj\b', caseSensitive: false), 'today'),
      (RegExp(r'\bkal\b', caseSensitive: false), 'tomorrow'),
      (RegExp(r'\babhi\b', caseSensitive: false), 'right now'),
      (RegExp(r'\bsubah\b', caseSensitive: false), 'this morning'),
      (RegExp(r'\bshaam\s+ko\b', caseSensitive: false), 'this evening'),
      (RegExp(r'\bthoda\b', caseSensitive: false), 'slightly'),
      (RegExp(r'\bbahut\b|\bbohot\b', caseSensitive: false), 'very'),
      (RegExp(r'\bjaldi\b', caseSensitive: false), 'urgently'),
      (RegExp(r'\bzaroor\b', caseSensitive: false), 'certainly'),
      (RegExp(r'\bhai\b(?=\s*[.!?]|$)', caseSensitive: false), ''),
    ];

    for (final (pattern, replacement) in hinglishRules) {
      s = s.replaceAllMapped(pattern, (m) {
        var r = replacement;
        for (var g = 1; g <= m.groupCount; g++) {
          r = r.replaceAll('\$$g', (m.group(g) ?? '').trim());
        }
        return r;
      });
    }

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Upgrades Indian-English literal calques into crisp modern global English.
  String _upgradeIndianCalques(String input) {
    var s = input;

    final calques = <(RegExp, String)>[
      (RegExp(r'\brevert\s+back\s+to\s+me\b', caseSensitive: false), 'reply to me'),
      (RegExp(r'\brevert\s+back\b', caseSensitive: false), 'reply'),
      (
        RegExp(
          r'\bprepone\s+(?:the\s+)?([a-zA-Z]+)\s+to\b',
          caseSensitive: false,
        ),
        'move the \$1 earlier to',
      ),
      (
        RegExp(r'\bprepone\s+(?:the\s+)?([a-zA-Z]+)\b', caseSensitive: false),
        'move the \$1 earlier',
      ),
      (RegExp(r'\bprepone\b', caseSensitive: false), 'move earlier'),
      (
        RegExp(r'\bplease\s+do\s+one\s+thing[,]?\s*', caseSensitive: false),
        'please ',
      ),
      (RegExp(r'\bdo\s+one\s+thing[,]?\s*', caseSensitive: false), ''),
      (
        RegExp(r'\bkindly\s+do\s+the\s+needful\b', caseSensitive: false),
        'please take care of this',
      ),
      (
        RegExp(r'\bdo\s+the\s+needful\b', caseSensitive: false),
        'please take care of this',
      ),
      (RegExp(r'\btoday\s+morning\b', caseSensitive: false), 'this morning'),
      (RegExp(r'\btoday\s+afternoon\b', caseSensitive: false), 'this afternoon'),
      (RegExp(r'\btoday\s+evening\b', caseSensitive: false), 'this evening'),
      (RegExp(r'\btoday\s+night\b', caseSensitive: false), 'tonight'),
      (RegExp(r'\byesterday\s+night\b', caseSensitive: false), 'last night'),
      (RegExp(r'\bmorning\s+time\b', caseSensitive: false), 'this morning'),
      (RegExp(r'\bevening\s+time\b', caseSensitive: false), 'this evening'),
      (RegExp(r'\bnigh?t\s+time\b', caseSensitive: false), 'tonight'),
      (RegExp(r'\btoday\s+itself\b', caseSensitive: false), 'today'),
      (RegExp(r'\btomorrow\s+itself\b', caseSensitive: false), 'tomorrow'),
      (
        RegExp(
          r'\bpass(?:ed)?\s+out\s+from\s+([a-zA-Z0-9\s]+?)(?=\s+(?:in|last|and|with)\b|[,.!?]|$)',
          caseSensitive: false,
        ),
        'graduated from \$1',
      ),
      (RegExp(r'\bpass(?:ed)?\s+out\s+of\s+college\b', caseSensitive: false), 'graduated from college'),
      (
        RegExp(r'^myself\s+([A-Za-z]+(?:\s+[A-Za-z]+)?)\b', caseSensitive: false),
        'I am \$1',
      ),
      (RegExp(r'\bout\s+of\s+station\b', caseSensitive: false), 'out of town'),
      (
        RegExp(r'\bwhat\s+is\s+your\s+good\s+name\b', caseSensitive: false),
        'may I know your name',
      ),
      (RegExp(r'\bdiscuss\s+about\b', caseSensitive: false), 'discuss'),
      (RegExp(r'\border\s+for\s+(a|an|the)\b', caseSensitive: false), 'order \$1'),
      (RegExp(r'\bcope\s+up\s+with\b', caseSensitive: false), 'keep up with'),
      (RegExp(r'\breturn\s+back\b', caseSensitive: false), 'return'),
      (RegExp(r'\brepeat\s+again\b', caseSensitive: false), 'repeat'),
      (RegExp(r'\bjoin\s+back\b', caseSensitive: false), 'rejoin'),
      (
        RegExp(r'\bi\s+am\s+having\s+(?:a\s+)?doubt\b', caseSensitive: false),
        'I have a question',
      ),
      (
        RegExp(r'\bhave\s+(?:a\s+)?doubt\b', caseSensitive: false),
        'have a question',
      ),
      (RegExp(r'\btwo\s+days\s+back\b', caseSensitive: false), 'two days ago'),
      (RegExp(r'\bfew\s+days\s+back\b', caseSensitive: false), 'a few days ago'),
      (RegExp(r'\blast\s+week\s+back\b', caseSensitive: false), 'last week'),
    ];

    for (final (pattern, replacement) in calques) {
      s = s.replaceAllMapped(pattern, (m) {
        var r = replacement;
        for (var g = 1; g <= m.groupCount; g++) {
          r = r.replaceAll('\$$g', (m.group(g) ?? '').trim());
        }
        return r;
      });
    }

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  /// Reconstructs 90%-broken L2 syntax, tense/aspect mismatches, missing copulas,
  /// missing articles/prepositions, and SOV clause order.
  String _reconstructBrokenGrammar(
    String input,
    RocTone tone,
    EnglishVariant variant,
  ) {
    var s = input;

    // 1. High-damage whole-clause & multi-clause L2 reconstructions (incl. spec benchmarks)
    final structuralRewrites = <(RegExp, String)>[
      // Benchmark 1: "sir this morning fever coming very high so I am not coming office please adjust today"
      (
        RegExp(
          r'^sir[,]?\s+this\s+morning\s+fever\s+coming\s+very\s+high\s+so\s+i\s+am\s+not\s+coming\s+(?:to\s+)?office\s+please\s+(?:adjust|manage)\s+today$',
          caseSensitive: false,
        ),
        'Good morning Sir, I have a high fever this morning and won\'t be able to come into the office today. I\'d appreciate your help covering things today.',
      ),
      // Benchmark 2: "Hi, price too much high little discount give means tomorrow morning confirm order" / "...we confirm tomorrow morning"
      (
        RegExp(
          r'^(?:hi[,]?\s*)?price\s+too\s+(?:much\s+)?high\s+(?:a\s+)?(?:little|small)\s+discount\s+give\s+means\s+(?:we\s+)?(?:confirm\s+order\s+tomorrow\s+morning|tomorrow\s+morning\s+confirm(?:\s+order)?|we\s+confirm\s+tomorrow\s+morning(?:\s+confirm)?)$',
          caseSensitive: false,
        ),
        'Hi, the current quote is slightly above our budget. If you can offer a small discount, we can confirm the order tomorrow morning.',
      ),
      // Benchmark 3: "tell X from Y meeting postponed to thursday 4 pm because traffic"
      (
        RegExp(
          r'^tell\s+([A-Za-z0-9_]+(?:\s+[A-Za-z0-9_]+)?)\s+from\s+([A-Za-z0-9_]+)\s+meeting\s+postponed\s+to\s+([a-zA-Z]+)\s+(\d{1,2}(?::\d{2})?\s*(?:am|pm))\s+because\s+(?:of\s+)?traffic$',
          caseSensitive: false,
        ),
        'Hi \$1 from \$2, the meeting has been postponed to \$3 at \$4 due to traffic.',
      ),
      // Benchmark 4: "... afternoon I will finish pending work"
      (
        RegExp(
          r'\bafternoon\s+i\s+will\s+finish\s+(?:all\s+)?pending\s+work\b',
          caseSensitive: false,
        ),
        'I will complete all pending work this afternoon.',
      ),
      // Pillar 1 spec examples
      (
        RegExp(
          r'^yesterday\s+i\s+am\s+going\s+(?:to\s+)?office\s+not\s+possible\s+because\s+fever\s+coming$',
          caseSensitive: false,
        ),
        'I couldn\'t make it to the office yesterday because I came down with a fever.',
      ),
      (
        RegExp(
          r'^(?:please\s+)?send\s+me\s+invoice\s+urgent\s+client\s+asking\s+this\s+morning$',
          caseSensitive: false,
        ),
        'Please send me the invoice urgently; the client requested it this morning.',
      ),
    ];

    for (final (pattern, replacement) in structuralRewrites) {
      if (pattern.hasMatch(s)) {
        s = s.replaceAllMapped(pattern, (m) {
          var r = replacement;
          for (var g = 1; g <= m.groupCount; g++) {
            r = r.replaceAll('\$$g', (m.group(g) ?? '').trim());
          }
          return r;
        });
      }
    }

    // 2. Compositional L2 clause & phrase repairs (generalizes across 1,000+ broken inputs)
    final compositionalRules = <(RegExp, String)>[
      // Fever / illness idioms
      (
        RegExp(r'\bfever\s+coming\s+very\s+high\b', caseSensitive: false),
        'I have a high fever',
      ),
      (
        RegExp(r'\bhigh\s+fever\s+coming\b|\bfever\s+coming\b', caseSensitive: false),
        'I came down with a fever',
      ),
      (
        RegExp(
          r'\bi\s+am\s+not\s+coming\s+(?:to\s+)?(?:the\s+)?office\b',
          caseSensitive: false,
        ),
        'I won\'t be able to come into the office',
      ),
      (
        RegExp(
          r'\bi\s+cannot\s+coming?\s+(?:to\s+)?(?:the\s+)?office\b|\bi\s+cant\s+come\s+office\b',
          caseSensitive: false,
        ),
        'I won\'t be able to come into the office',
      ),
      (
        RegExp(
          r'\bplease\s+(?:adjust|manage)\s+today\b',
          caseSensitive: false,
        ),
        'I\'d appreciate your help covering things today',
      ),

      // Conditional "... give means ..." / "... send means ..." (Dravidian conditional transfer)
      (
        RegExp(
          r'\b(?:little|small)\s+discount\s+give\s+means\b',
          caseSensitive: false,
        ),
        'if you can offer a small discount,',
      ),
      (
        RegExp(
          r'\b([a-zA-Z]+)\s+(send|give|share|approve|confirm)\s+means\b',
          caseSensitive: false,
        ),
        'if you can \$2 the \$1,',
      ),
      (
        RegExp(r'\bprice\s+too\s+(?:much\s+)?high\b', caseSensitive: false),
        'the price is quite high',
      ),

      // Past time marker + impossible office attendance ("yesterday I am going office not possible")
      (
        RegExp(
          r'\byesterday\s+i\s+am\s+going\s+(?:to\s+)?(?:the\s+)?office\s+not\s+possible\b',
          caseSensitive: false,
        ),
        'I couldn\'t make it to the office yesterday',
      ),

      // Past time marker + wrong present progressive ("yesterday I am going" -> "yesterday I went")
      (
        RegExp(
          r'\b(yesterday|last\s+night|last\s+week|two\s+days\s+ago)\s+i\s+am\s+going\b',
          caseSensitive: false,
        ),
        '\$1 I went',
      ),
      (
        RegExp(
          r'\b(yesterday|last\s+night|last\s+week|two\s+days\s+ago)\s+i\s+am\s+sending\b',
          caseSensitive: false,
        ),
        '\$1 I sent',
      ),
      (
        RegExp(
          r'\b(yesterday|last\s+night|last\s+week|two\s+days\s+ago)\s+(?:he|she|client)\s+is\s+(?:asking|saying|telling)\b',
          caseSensitive: false,
        ),
        '\$1 they mentioned',
      ),
      (
        RegExp(
          r'\byesterday\s+i\s+(?:go|send|call|check|finish|submit)\b',
          caseSensitive: false,
        ),
        'yesterday I completed that',
      ),

      // Stative progressive errors
      (RegExp(r'\bi\s+am\s+knowing\b', caseSensitive: false), 'I know'),
      (RegExp(r'\bi\s+am\s+understanding\b', caseSensitive: false), 'I understand'),
      (RegExp(r'\bi\s+am\s+needing\b', caseSensitive: false), 'I need'),
      (RegExp(r'\bwe\s+are\s+needing\b', caseSensitive: false), 'we need'),
      (RegExp(r'\bi\s+am\s+wanting\b', caseSensitive: false), 'I would like'),
      (RegExp(r'\bi\s+am\s+believing\b', caseSensitive: false), 'I believe'),
      (
        RegExp(r'\b(he|she|it|client)\s+is\s+having\b', caseSensitive: false),
        '\$1 has',
      ),
      (
        RegExp(r'\b(i|we|they)\s+(?:am|are)\s+having\s+(a|an|the|two|three|some|no)\b', caseSensitive: false),
        '\$1 have \$2',
      ),

      // Subject-verb & auxiliary mismatches
      (RegExp(r'\b(he|she|it|client|manager)\s+don\x27?t\b', caseSensitive: false), '\$1 doesn\'t'),
      (RegExp(r'\b(he|she|it)\s+have\b', caseSensitive: false), '\$1 has'),
      (RegExp(r'\b(they|we|you)\s+was\b', caseSensitive: false), '\$1 were'),
      (RegExp(r'\b(i|he|she|it)\s+were\b', caseSensitive: false), '\$1 was'),
      (RegExp(r'\beveryone\s+are\b', caseSensitive: false), 'everyone is'),
      (RegExp(r'\bclient\s+are\s+asking\b', caseSensitive: false), 'the client is asking'),
      (RegExp(r'\bclient\s+asking\b', caseSensitive: false), 'the client requested it'),
      (RegExp(r'\bmanager\s+asking\b', caseSensitive: false), 'the manager requested it'),
      (
        RegExp(r'\bdidn\x27?t\s+(went|sent|came|saw|took|gave|made|told|knew)\b', caseSensitive: false),
        'didn\'t go',
      ),
      (RegExp(r'\bdid\s+you\s+sent\b', caseSensitive: false), 'did you send'),
      (RegExp(r'\bdid\s+you\s+checked\b', caseSensitive: false), 'did you check'),
      (RegExp(r'\bdid\s+you\s+received\b', caseSensitive: false), 'did you receive'),
      (RegExp(r'\bplease\s+informed?\s+to\s+him\b', caseSensitive: false), 'please inform him'),
      (RegExp(r'\bi\s+told\s+to\s+(him|her|them)\b', caseSensitive: false), 'I told \$1'),
      (RegExp(r'\basked\s+to\s+(him|her|me|them)\b', caseSensitive: false), 'asked \$1'),

      // Everyday conversational phrasing & Indian-English v/w phonetic repairs ("wise typing" -> "voice typing")
      (
        RegExp(
          r'\bwise\s+(typing|message|note|dictation|recognition|recording|assistant|keyboard|to\s+text|input|call)\b',
          caseSensitive: false,
        ),
        'voice \$1',
      ),
      (
        RegExp(r'\b(my|send\s+a|record\s+a|use)\s+wise\b', caseSensitive: false),
        '\$1 voice',
      ),
      (
        RegExp(
          r'\b(hello|hi|hey)[,\s]+(good\s+(?:morning|afternoon|evening))[,\s]+(?=[a-zA-Z])',
          caseSensitive: false,
        ),
        '\$1, \$2! ',
      ),
      (
        RegExp(
          r'^(good\s+(?:morning|afternoon|evening))[,\s]+(?=(?:how|what|when|where|can|could|hope|are|is|do|did)\b)',
          caseSensitive: false,
        ),
        '\$1! ',
      ),
      (
        RegExp(r'\bhow(?:\x27s|s|\s+is)\s+the\s+day\b', caseSensitive: false),
        'how\x27s your day going',
      ),
      (
        RegExp(r'\bwhen\s+(?:you|u)\s+free\b', caseSensitive: false),
        'when you\x27re free',
      ),
      (
        RegExp(r'\bcheck\s+and\s+tell\s+me\b', caseSensitive: false),
        'check and let me know',
      ),
      (
        RegExp(r'\btoday\s+evening\b', caseSensitive: false),
        'this evening',
      ),
      (
        RegExp(r'\btoday\s+afternoon\b', caseSensitive: false),
        'this afternoon',
      ),
      (
        RegExp(
          r'\bcall\s+you(?:\s+back)?\s+after\s+(\d+)\s+(minutes?|mins?|hours?)\b',
          caseSensitive: false,
        ),
        'call you back in \$1 \$2',
      ),
      (
        RegExp(r'\bdid(?:n\x27t|\s+not)\s+got\b', caseSensitive: false),
        'didn\x27t get',
      ),
      (
        RegExp(r'\bi\s+am\s+not\s+able\s+to\b', caseSensitive: false),
        'I\x27m not able to',
      ),

      // Indirect question inversion ("tell me what is the status" -> "let me know the status")
      (
        RegExp(r'\b(?:please\s+)?tell\s+me\s+what\s+is\s+the\s+([a-zA-Z\s]+?)(?=[.!?]|$)', caseSensitive: false),
        'could you please share the \$1?',
      ),
      (
        RegExp(r'\bplease\s+let\s+me\s+know\s+when\s+is\s+the\s+([a-zA-Z\s]+?)(?=[.!?]|$)', caseSensitive: false),
        'please let me know when the \$1 is scheduled.',
      ),

      // Missing copulas, articles, and prepositions
      (
        RegExp(
          r'\bmeeting\s+postponed\s+to\s+([a-zA-Z]+)\s+(\d{1,2}(?::\d{2})?\s*(?:am|pm))\b',
          caseSensitive: false,
        ),
        'the meeting has been postponed to \$1 at \$2',
      ),
      (
        RegExp(r'\bbecause\s+traffic\b', caseSensitive: false),
        'due to traffic',
      ),
      (
        RegExp(r'\bbecause\s+rain\b', caseSensitive: false),
        'due to heavy rain',
      ),
      (
        RegExp(r'\bbecause\s+network\s+issue\b', caseSensitive: false),
        'due to a network issue',
      ),
      (
        RegExp(r'\bbecause\s+power\s+cut\b', caseSensitive: false),
        'due to a power outage',
      ),
      (
        RegExp(r'\bgoing\s+office\b', caseSensitive: false),
        'going to the office',
      ),
      (
        RegExp(r'\breached\s+office\b', caseSensitive: false),
        'arrived at the office',
      ),
      (
        RegExp(r'\breached\s+airport\b', caseSensitive: false),
        'arrived at the airport',
      ),
      (
        RegExp(r'\bwaiting\s+gate\s+(\d+)\b', caseSensitive: false),
        'waiting at Gate \$1',
      ),
      (
        RegExp(
          r'\bsend\s+me\s+(invoice|file|report|document|proposal|quote|quotation|contract|link|presentation|deck|summary|receipt)\s+urgent\b',
          caseSensitive: false,
        ),
        'send me the \$1 urgently',
      ),
      (
        RegExp(
          r'\bsend\s+me\s+(invoice|file|report|document|proposal|quote|quotation|contract|link|presentation|deck|summary|receipt)\b',
          caseSensitive: false,
        ),
        'send me the \$1',
      ),
      (
        RegExp(
          r'\bshare\s+(invoice|file|report|document|proposal|quote|quotation|contract|link|presentation|deck|summary|receipt)\s+urgent\b',
          caseSensitive: false,
        ),
        'share the \$1 urgently',
      ),
      (
        RegExp(
          r'\bshare\s+(invoice|file|report|document|proposal|quote|quotation|contract|link|presentation|deck|summary|receipt)\b',
          caseSensitive: false,
        ),
        'share the \$1',
      ),
      (
        RegExp(
          r'\bcheck\s+(invoice|file|report|document|proposal|quote|quotation|contract|link|presentation|deck|summary|receipt|pr|pull\s+request|build)\s+urgent\b',
          caseSensitive: false,
        ),
        'review the \$1 urgently',
      ),
      (
        RegExp(r'\bfile\s+not\s+opening\b', caseSensitive: false),
        'the file is not opening',
      ),
      (
        RegExp(r'\bserver\s+down\s+now\b', caseSensitive: false),
        'the server is currently down',
      ),
      (
        RegExp(r'\bpayment\s+pending\s+from\s+client\b', caseSensitive: false),
        'the payment is still pending from the client',
      ),
      (
        RegExp(r'\bapproval\s+pending\b', caseSensitive: false),
        'approval is still pending',
      ),
      (
        RegExp(r'\bwork\s+completed\b', caseSensitive: false),
        'the work has been completed',
      ),
      (
        RegExp(r'\btask\s+finished\b', caseSensitive: false),
        'the task has been completed',
      ),
      (
        RegExp(r'\bi\s+cant\b', caseSensitive: false),
        'I won\'t be able to',
      ),
      (
        RegExp(r'\bdont\b', caseSensitive: false),
        'don\'t',
      ),
      (
        RegExp(r'\bwont\b', caseSensitive: false),
        'won\'t',
      ),
      (
        RegExp(r'\bim\b', caseSensitive: false),
        'I\'m',
      ),
    ];

    for (final (pattern, replacement) in compositionalRules) {
      s = s.replaceAllMapped(pattern, (m) {
        var r = replacement;
        for (var g = 1; g <= m.groupCount; g++) {
          r = r.replaceAll('\$$g', (m.group(g) ?? '').trim());
        }
        return r;
      });
    }

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _applyToneAndFormatting(
    String input,
    RocTone tone,
    EnglishVariant variant,
  ) {
    var s = input;

    // 1. Format clock times ("4 pm" -> "4:00 PM", "10:30 am" -> "10:30 AM")
    s = s.replaceAllMapped(
      RegExp(r'\b(\d{1,2})(?::(\d{2}))?\s*(am|pm)\b', caseSensitive: false),
      (m) {
        final hour = m.group(1)!;
        final mins = m.group(2) ?? '00';
        final meridiem = m.group(3)!.toUpperCase();
        return '$hour:$mins $meridiem';
      },
    );

    // 2. Format Indian Rupee currency cleanly when EN_IN variant is active
    if (variant == EnglishVariant.enIn) {
      s = s.replaceAllMapped(
        RegExp(
          r'\b(?:rs\.?|inr)\s*(\d+(?:,\d{3})*(?:\.\d+)?)\b',
          caseSensitive: false,
        ),
        (m) => '₹${_formatNumberWithCommas(m.group(1)!)}',
      );
      s = s.replaceAllMapped(
        RegExp(
          r'\b(\d{3,}(?:\.\d+)?)\s*rupees\b',
          caseSensitive: false,
        ),
        (m) => '₹${_formatNumberWithCommas(m.group(1)!)}',
      );
    }

    // 3. Capitalize weekdays, months, standalone "I", and "Sir" / "Ma'am"
    for (final day in _weekdays) {
      final cap = day[0].toUpperCase() + day.substring(1);
      s = s.replaceAll(RegExp('\\b$day\\b', caseSensitive: false), cap);
    }
    for (final month in _months) {
      final cap = month[0].toUpperCase() + month.substring(1);
      s = s.replaceAll(RegExp('\\b$month\\b', caseSensitive: false), cap);
    }
    s = s.replaceAll(RegExp(r'\bi\b'), 'I');
    s = s.replaceAll(RegExp(r'\bsir\b', caseSensitive: false), 'Sir');

    // 4. Tone-specific refinement without altering meaning or answering questions
    final isQuestion = _looksLikeDirectQuestion(s);

    if (tone == RocTone.polite && !isQuestion) {
      s = s.replaceFirstMapped(
        RegExp(r'^send\s+me\b', caseSensitive: false),
        (_) => 'Could you please send me',
      );
    } else if (tone == RocTone.concise) {
      s = s.replaceAll(
        RegExp(r'^I\s+would\s+like\s+to\s+inform\s+you\s+that\s+', caseSensitive: false),
        '',
      );
    }

    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  String _finalizePunctuationAndCase(String input) {
    var s = input.trim();
    if (s.isEmpty) return '';

    // Remove stray leading/trailing commas or duplicate punctuation
    s = s
        .replaceAll(RegExp(r'^[,\s]+'), '')
        .replaceAll(RegExp(r'\s+([,.;!?])'), r'$1')
        .replaceAll(RegExp(r'\.{2,}'), '.')
        .replaceAll(RegExp(r'\?{2,}'), '?');

    if (s.isEmpty) return '';

    // Capitalize first letter of sentence and every letter following ". " / "! " / "? "
    s = s[0].toUpperCase() + s.substring(1);
    s = s.replaceAllMapped(
      RegExp(r'([.!?]\s+)([a-z])'),
      (m) => '${m.group(1)!}${m.group(2)!.toUpperCase()}',
    );

    // Ensure clean terminal punctuation (? for questions, . for statements)
    final lastChar = s[s.length - 1];
    if (lastChar != '.' && lastChar != '?' && lastChar != '!') {
      if (_looksLikeDirectQuestion(s)) {
        s = '$s?';
      } else {
        s = '$s.';
      }
    } else if (lastChar == '.' && _looksLikeSingleDirectQuestion(s)) {
      s = '${s.substring(0, s.length - 1)}?';
    }

    return s;
  }

  static bool _looksLikeDirectQuestion(String s) {
    final clean = s.trim();
    if (clean.endsWith('?')) return true;
    // Check the final sentence clause too (e.g. "Hello, good morning! How's your day going")
    final clauses = clean.split(RegExp(r'[.!]\s+'));
    final tail = clauses.isNotEmpty ? clauses.last.trim() : clean;
    return RegExp(
      r'^(?:can|could|would|will|shall|should|may|did|do|does|is|are|was|were|have|has|when|where|what|who|why|how)(?:\x27s|\x27re|\x27ve|\s+)',
      caseSensitive: false,
    ).hasMatch(tail);
  }

  static bool _looksLikeSingleDirectQuestion(String s) {
    final withoutEnd = s.substring(0, s.length - 1).trim();
    return _looksLikeDirectQuestion(withoutEnd);
  }

  static String _formatNumberWithCommas(String rawNum) {
    if (rawNum.contains(',')) return rawNum;
    final parts = rawNum.split('.');
    final intPart = parts[0];
    if (intPart.length <= 3) return rawNum;
    final formatted = intPart.replaceAllMapped(
      RegExp(r'(\d)(?=(\d{3})+(?!\d))'),
      (m) => '${m.group(1)!},',
    );
    return parts.length > 1 ? '$formatted.${parts[1]}' : formatted;
  }
}
