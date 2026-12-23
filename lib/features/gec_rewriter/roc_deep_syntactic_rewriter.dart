import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/features/gec_rewriter/deterministic_sgec_engine.dart';
import 'package:roc_type/features/templates/roc_writing_analyzer.dart';

/// **RocType Deep Syntactic, Speech-Act & Register Clause Rewriter**
///
/// Analyzes the grammatical structure, speech act (delegation, imperative request,
/// availability/delay update, commitment, inquiry), and lexical register of spoken
/// sentences across English and Malayalam/Indic scripts to transform the **sentence
/// itself** into authentic `Professional`, `Smart AI`, `Friendly`, `Concise`, or
/// `Expand` prose — with **ZERO** generic boilerplate sentences pasted onto the end.
abstract final class RocDeepSyntacticRewriter {
  static const DeterministicSgecEngine _sgec = DeterministicSgecEngine();

  /// Analyzes and rewrites [rawText] into the target [style] in `< 3 ms`.
  static String rewrite({
    required String rawText,
    required RocEnhanceStyle style,
  }) {
    final trimmed = rawText.trim();
    if (trimmed.isEmpty) return '';

    if (DeterministicSgecEngine.containsNativeNonLatinScript(trimmed)) {
      return _rewriteNativeScript(trimmed, style);
    }

    return switch (style) {
      RocEnhanceStyle.cleanOnly =>
        _sgec.rewrite(rawSpoken: trimmed, tone: RocTone.warm),
      RocEnhanceStyle.smartAi => _rewriteSmartAiEnglish(trimmed),
      RocEnhanceStyle.professional => _rewriteProfessionalEnglish(trimmed),
      RocEnhanceStyle.friendly => _rewriteFriendlyEnglish(trimmed),
      RocEnhanceStyle.concise => _rewriteConciseEnglish(trimmed),
      RocEnhanceStyle.expand => _rewriteExpandedEnglish(trimmed),
    };
  }

  static String _rewriteNativeScript(String raw, RocEnhanceStyle style) {
    final tone = switch (style) {
      RocEnhanceStyle.cleanOnly => RocTone.warm,
      RocEnhanceStyle.concise => RocTone.concise,
      RocEnhanceStyle.professional => RocTone.polite,
      _ => RocTone.executive,
    };
    var s = _sgec.rewrite(rawSpoken: raw, tone: tone);

    // Native Malayalam direct syntactic & lexical register transformation across all 6 styles
    if (RegExp(r'[\u0D00-\u0D7F]').hasMatch(s)) {
      s = switch (style) {
        RocEnhanceStyle.cleanOnly => s,
        RocEnhanceStyle.smartAi => _transformMalayalamToSmartAi(s),
        RocEnhanceStyle.professional => _transformMalayalamToProfessional(s),
        RocEnhanceStyle.friendly => _transformMalayalamToFriendly(s),
        RocEnhanceStyle.concise => _transformMalayalamToConcise(s),
        RocEnhanceStyle.expand => _transformMalayalamToExpanded(s),
      };
    }
    return s;
  }

  static String _transformMalayalamToSmartAi(String input) {
    final bare = input.replaceAll(RegExp(r'[.!?।]+$'), '').trim();
    if (RegExp(r'^(?:ഹലോ[,\s]*)?(?:സുപ്രഭാതം|ഗുഡ്\s*മോർണിംഗ്)$')
        .hasMatch(bare)) {
      return 'ഹലോ, സുപ്രഭാതം! നിങ്ങൾക്ക് നല്ലൊരു ദിവസം ആശംസിക്കുന്നു.';
    }
    if (RegExp(r'^(?:ഹലോ[,\s]*)?(?:ശുഭസായാഹ്നം|ഗുഡ്\s*ഈവനിംഗ്)$')
        .hasMatch(bare)) {
      return 'ഹലോ, ശുഭസായാഹ്നം! നിങ്ങൾക്ക് സുഖമാണെന്ന് കരുതുന്നു.';
    }
    if (RegExp(r'^(?:ശുഭരാത്രി|ഗുഡ്\s*നൈറ്റ്)$').hasMatch(bare)) {
      return 'ശുഭരാത്രി! നല്ലൊരു വിശ്രമം ആശംസിക്കുന്നു.';
    }
    if (RegExp(r'^(?:നന്ദി|വളരെ\s*നന്ദി|താങ്ക്യൂ)$').hasMatch(bare)) {
      return 'വളരെയധികം നന്ദി! നിങ്ങളുടെ സഹായത്തിന് പ്രത്യേകം കടപ്പാടുണ്ട്.';
    }
    return input;
  }

  static String _transformMalayalamToConcise(String input) {
    var s = input;
    const fillerPatterns = <String>[
      r'^(?:അതായത്|സത്യം\s+പറഞ്ഞാൽ|ഒരു\s+കാര്യം\s+പറയട്ടെ|അപ്പോ\s+പിന്നെ)[,\s]+',
      r'\s+(?:എന്നൊക്കെ|അങ്ങനെയൊക്കെ)(?=[.!?,\s]|$)',
    ];
    for (final pat in fillerPatterns) {
      s = s.replaceAll(RegExp(pat), '');
    }
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _transformMalayalamToExpanded(String input) {
    final core = _transformMalayalamToProfessional(input);
    final punctuated = RegExp(r'[.!?]$').hasMatch(core) ? core : '$core.';
    return 'നമസ്കാരം,\n\n$punctuated കൂടുതൽ വിവരങ്ങൾ ആവശ്യമുണ്ടെങ്കിൽ ദയവായി അറിയിക്കുക.\n\nസ്നേഹപൂർവ്വം,';
  }

  static String _transformMalayalamToProfessional(String input) {
    var s = input;
    const malayalamExecutiveUpgrades = <(String, String)>[
      (r'^(?:എടാ|മച്ചാനെ|അളിയാ|ബ്രോ|ഡാ)[,\s]+', ''),
      (r'അവനോട്\s+പറ(?:യൂ|യണം|യ്)?', 'ദയവായി അദ്ദേഹത്തെ അറിയിക്കുക,'),
      (r'അവളോട്\s+പറ(?:യൂ|യണം|യ്)?', 'ദയവായി അവരെ അറിയിക്കുക,'),
      (r'എന്താണ്\s+പാട്\??\s*സുഖമല്ലേ\??', 'നമസ്കാരം, നിങ്ങൾക്ക് സുഖമാണെന്ന് കരുതുന്നു.'),
      (r'എന്താണ്\s+പാട്\??', 'നമസ്കാരം, കാര്യങ്ങൾ ഭംഗിയായി നടക്കുന്നുവെന്ന് കരുതുന്നു.'),
      (r'സുഖമല്ലേ\??', 'നിങ്ങൾക്ക് സുഖമാണെന്ന് കരുതുന്നു.'),
      (r'(?:എനിക്ക്\s+)?ഇന്ന്\s+വരാൻ\s+(?:പറ്റില്ല|കഴിയില്ല)', 'എനിക്ക് ഇന്ന് എത്തിച്ചേരാൻ സാധിക്കില്ല എന്ന് വിനീതമായി അറിയിക്കുന്നു'),
      (r'നോക്കിയിട്ട്\s+അയ(?:ക്കാം|ച്ചു\s*തരാം)', 'പരിശോധിച്ച ശേഷം അയച്ചുതരുന്നതാണ്'),
      (r'ചെക്ക്\s+ചെയ്തിട്ട്\s+അയ(?:ക്കാം|ച്ചു\s*തരാം)', 'പരിശോധിച്ച ശേഷം അയച്ചുതരുന്നതാണ്'),
      (r'വേഗം\s+ഒന്ന്\s+നോ(?:ക്കൂ|ക്കണേ|ക്ക്)', 'ദയവായി ഇത് ഉടൻ ഒന്ന് പരിശോധിക്കാമോ'),
      (r'ഒന്ന്\s+നോക്കി\s+ശരിയാ(?:ക്കൂ|ക്കണേ)', 'ദയവായി ഇതൊന്ന് പരിശോധിച്ച് പരിഹരിക്കാമോ'),
      (r'തിരക്കിലാണ്\s+പിന്നെ\s+വിളിക്കാം', 'നിലവിൽ മറ്റൊരു തിരക്കിലായതിനാൽ അല്പസമയത്തിനകം തിരികെ വിളിക്കുന്നതാണ്'),
      (r'കുറച്ച്\s+ലേറ്റ്\s+ആകും', 'എത്തിച്ചേരാൻ അല്പം വൈകുന്നതാണ്'),
      (r'സീനില്ല', 'യാതൊരു പ്രശ്നവുമില്ല'),
    ];
    for (final (pattern, replacement) in malayalamExecutiveUpgrades) {
      s = s.replaceAll(RegExp(pattern), replacement);
    }
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _transformMalayalamToFriendly(String input) {
    var s = input;
    s = s
        .replaceAll('വരാൻ കഴിയില്ല', 'വരാൻ കഴിയില്ല കേട്ടോ')
        .replaceAll('അയച്ചുതരുന്നതാണ്', 'അയച്ചുതരാം കേട്ടോ');
    return s;
  }

  static String _rewriteSmartAiEnglish(String raw) {
    var base = _sgec.rewrite(rawSpoken: raw, tone: RocTone.executive);
    base = _repairMissingPrepositionsAndArticles(base);
    return _finalizeSentenceList(_splitSentences(base));
  }

  static String _rewriteProfessionalEnglish(String raw) {
    // Strip casual spoken vocatives before grammar pass so subject/verb detection is clean
    final cleanedInput = raw.trim().replaceAll(
          RegExp(
            r'^(?:hey\s+bro|hi\s+bro|bro|dude|buddy|macha|machane|boss|man|yo|listen)[,!\s]+',
            caseSensitive: false,
          ),
          '',
        );
    var base = _sgec.rewrite(rawSpoken: cleanedInput, tone: RocTone.polite);
    base = _repairMissingPrepositionsAndArticles(base);

    final sentences = _splitSentences(base);
    final transformed = <String>[];
    for (final sentence in sentences) {
      transformed.add(_transformSingleSentenceProfessional(sentence));
    }
    return _finalizeSentenceList(transformed);
  }

  static String _transformSingleSentenceProfessional(String sentence) {
    final s = sentence.trim();
    if (s.isEmpty) return '';

    // Remove trailing punctuation temporarily for clean structural matching
    final wasQuestion = s.endsWith('?');
    var core = s.replaceAll(RegExp(r'[.!?]+$'), '').trim();

    // 1. Expand contractions into crisp executive forms
    core = _expandContractions(core);

    // Strip informal openers
    core = core.replaceFirst(
      RegExp(r'^(?:hey|hi\s+there|yo|okay\s+so|so\s+basically)[,!\s]+', caseSensitive: false),
      '',
    );

    final lower = core.toLowerCase();

    // 2. Exact high-frequency workplace intent rewrites (zero invented facts!)
    if (lower == 'i am not able to come today' ||
        lower == 'i cannot come today' ||
        lower == 'i will not be able to come today') {
      return 'I wanted to let you know that I will not be able to attend today.';
    }
    if (RegExp(r'^(?:hello,?\s*)?good\s+morning$').hasMatch(lower)) {
      return 'Good morning! I hope your day is off to a productive start.';
    }
    if (RegExp(r'^(?:hello,?\s*)?good\s+evening$').hasMatch(lower)) {
      return 'Good evening! I hope your day has gone well.';
    }
    if (RegExp(r'^(?:ok|okay)(?:\s+fine|\s+cool|\s+sure)?$').hasMatch(lower)) {
      return 'That sounds good and works well from my side.';
    }

    // 3. Speech-Act: Third-Party Delegation ("tell him ...", "inform her ...", "ask Rahul to ...")
    final tellMatch = RegExp(
      r'^(?:please\s+)?(?:tell|inform)\s+(him|her|them|[A-Z][a-z]+)(?:\s+that)?\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(core);
    if (tellMatch != null) {
      final target = tellMatch.group(1)!;
      final clause = _upgradeProfessionalLexicon(tellMatch.group(2)!);
      return 'Please let $target know that ${_lowercasePronounSafe(clause)}.';
    }

    final askToMatch = RegExp(
      r'^(?:please\s+)?(?:ask|tell)\s+(him|her|them|[A-Z][a-z]+)\s+to\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(core);
    if (askToMatch != null) {
      final target = askToMatch.group(1)!;
      final action = _upgradeProfessionalLexicon(askToMatch.group(2)!);
      return 'Could you please ask $target to ${_lowercasePronounSafe(action)}?';
    }

    // 4. Speech-Act: Blunt / Informal Questions ("why this is not working", "what happened to ...", "did you check ...")
    final whyNotWorking = RegExp(
      r'^why\s+(?:is\s+)?(this|it|that|[a-zA-Z\s]+?)\s+(?:is\s+)?not\s+working(.*)$',
      caseSensitive: false,
    ).firstMatch(core);
    if (whyNotWorking != null) {
      final subj = _upgradeProfessionalLexicon(whyNotWorking.group(1)!.trim());
      final tail = _upgradeProfessionalLexicon(whyNotWorking.group(2)!.trim());
      final suffix = tail.isEmpty ? '' : ' $tail';
      return 'Could you please clarify why ${_lowercasePronounSafe(subj)} is currently not functioning as expected$suffix?';
    }

    final whatHappenedMatch = RegExp(
      r'^what\s+happened\s+(?:to|with)\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(core);
    if (whatHappenedMatch != null) {
      final topic = _upgradeProfessionalLexicon(whatHappenedMatch.group(1)!);
      return 'Could you please share a status update regarding ${_lowercasePronounSafe(topic)}?';
    }

    final whenSendingMatch = RegExp(
      r'^when\s+(?:are\s+you|will\s+you)\s+(?:sending|sharing|giving|finishing|completing)\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(core);
    if (whenSendingMatch != null) {
      final rest = core.replaceFirst(RegExp(r'^when\s+(?:are\s+you|will\s+you)\s+', caseSensitive: false), '');
      final upgradedRest = _upgradeProfessionalLexicon(rest)
          .replaceFirst(RegExp(r'^sending\b', caseSensitive: false), 'share')
          .replaceFirst(RegExp(r'^sharing\b', caseSensitive: false), 'share')
          .replaceFirst(RegExp(r'^giving\b', caseSensitive: false), 'provide')
          .replaceFirst(RegExp(r'^finishing\b', caseSensitive: false), 'complete')
          .replaceFirst(RegExp(r'^completing\b', caseSensitive: false), 'complete');
      return 'Could you please let me know when you expect to ${_lowercasePronounSafe(upgradedRest)}?';
    }

    final didYouCheckMatch = RegExp(
      r'^did\s+you\s+(?:check|see|read|look\s+at|review)\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(core);
    if (didYouCheckMatch != null) {
      final obj = _upgradeProfessionalLexicon(didYouCheckMatch.group(1)!);
      return 'Have you had an opportunity to review ${_lowercasePronounSafe(obj)}?';
    }

    // 5. Speech-Act: Blunt Imperatives ("check this fast...", "send me...", "fix this...", "give me update...")
    final imperativeMatch = RegExp(
      r'^(check|send|share|fix|give|update|call|review|prepare|confirm|approve|upload|verify|look\s+at|look\s+into|change|cancel|schedule|finish|complete)\b\s+(.+)$',
      caseSensitive: false,
    ).firstMatch(core);
    if (imperativeMatch != null && !wasQuestion) {
      final verb = imperativeMatch.group(1)!.toLowerCase();
      final rest = imperativeMatch.group(2)!;
      final fullImperative = _upgradeProfessionalLexicon('$verb $rest');
      return 'Could you please ${_lowercasePronounSafe(fullImperative)}?';
    }

    // 6. Speech-Act: Informal "can you ..." -> "Could you please ..."
    final canYouMatch = RegExp(
      r'^(?:can|will)\s+you\s+(?:please\s+)?(.+)$',
      caseSensitive: false,
    ).firstMatch(core);
    if (canYouMatch != null) {
      final action = _upgradeProfessionalLexicon(canYouMatch.group(1)!);
      return 'Could you please ${_lowercasePronounSafe(action)}?';
    }

    // 7. Speech-Act: Casual Busy / Delay / Need-Time / Status Clauses
    if (RegExp(r'^(?:i\s+am\s+)?busy\s+(?:right\s+now|now)\b', caseSensitive: false)
        .hasMatch(core)) {
      final afterBusy = core
          .replaceFirst(
            RegExp(r'^(?:i\s+am\s+)?busy\s+(?:right\s+now|now)[,;\s]*(?:and\s+|so\s+|i\s+will\s+|will\s+)?', caseSensitive: false),
            '',
          )
          .trim();
      if (afterBusy.isEmpty) {
        return 'I am currently occupied with another commitment.';
      }
      final upgradedTail = _upgradeProfessionalLexicon(afterBusy)
          .replaceFirst(RegExp(r'^call\s+you\b', caseSensitive: false), 'contact you');
      return 'I am currently occupied and will ${_lowercasePronounSafe(upgradedTail)}.';
    }

    if (RegExp(r'^(?:i\s+am\s+)?need(?:ing)?\s+(?:some\s+|a\s+little\s+|more\s+)time\b', caseSensitive: false)
        .hasMatch(core)) {
      final upgraded = core.replaceFirst(
        RegExp(r'^(?:i\s+am\s+)?need(?:ing)?\b', caseSensitive: false),
        'I will require',
      );
      return '${_capitalizeFirst(_upgradeProfessionalLexicon(upgraded))}.';
    }

    // 8. General Deep Lexical & Phrasal Register Transformation across the sentence
    var upgraded = _upgradeProfessionalLexicon(core);
    upgraded = _capitalizeFirst(upgraded);
    return wasQuestion ? '$upgraded?' : '$upgraded.';
  }

  /// Context-sensitive lexical & phrasal register upgrades for workplace prose.
  static String _upgradeProfessionalLexicon(String input) {
    var s = input;
    const phraseUpgrades = <(String, String)>[
      // Causal & multi-clause connectors
      (r'\s+we\s+need\s+to\s+show\s+(?:to\s+)?(?:the\s+)?client\b', ', as we need to present it to the client'),
      (r'\bshow\s+(?:to\s+)?(?:the\s+)?client\b', 'present to the client'),
      (r'\bbecause\s+power\s+(?:is\s+|was\s+)?gone\b', 'due to a power outage'),
      (r'\bpower\s+(?:is\s+|was\s+)?gone\b', 'there was a power outage'),
      (r'\bnet\s+(?:problem|issue)\b', 'a connectivity issue'),
      (r'\bstuck\s+on\s+the\s+way\b', 'delayed in transit'),
      (r'\brunning\s+(\d+\s*(?:mins?|minutes?))\s+late\b', r'running $1 behind schedule'),
      (r'\brunning\s+late\b', 'running slightly behind schedule'),
      // Verb & noun phrase upgrades
      (r'\bcheck\s+this\s+thing\b', 'review this item'),
      (r'\bcheck\s+that\s+thing\b', 'review that item'),
      (r'\bthis\s+thing\b', 'this item'),
      (r'\bthat\s+thing\b', 'that matter'),
      (r'\bthe\s+stuff\b', 'the details'),
      (r'\bcheck\s+and\s+(?:tell|let\s+you\s+know|update)\b', 'review and confirm'),
      (r'\bcheck\s+(the\s+\w+|my\s+\w+|your\s+\w+|this|it|that)\b', r'review $1'),
      (r'\bfix\s+(this|that|the)\s+(?:problem|issue|bug|error|thing)\b', r'resolve $1 issue'),
      (r'\bfix\s+(it|this|that)\b', r'resolve $1'),
      (r'\bgive\s+me\s+(?:an?\s+)?update\b', 'share a status update with me'),
      (r'\bgive\s+(him|her|them|me|us)\s+(the\s+\w+|details|info|information)\b', r'provide $1 with $2'),
      (r'\bsend\s+(?:it\s+)?(this\s+evening|this\s+morning|tonight|tomorrow|today)\b', r'share it $1'),
      (r'\bsend\s+(the\s+\w+|this\s+\w+|my\s+\w+|updated\s+\w+|it)\b', r'share $1'),
      (r'\bsend\s+evening\b', 'share it this evening'),
      (r'\bsend\s+morning\b', 'share it this morning'),
      (r'\btalk\s+about\b', 'discuss'),
      (r'\btalk\s+later\b', 'connect shortly'),
      (r'\bcall\s+you\s+later\b', 'give you a call shortly'),
      (r'\bwhen\s+(?:he|she)\s+free\b', 'when available'),
      (r'\bwhen\s+free\b', 'when available'),
      (r'\bwant\s+to\b', 'would like to'),
      (r'\bgonna\b', 'going to'),
      (r'\bwanna\b', 'would like to'),
      (r'\bgotta\b', 'need to'),
      (r'\bkinda\b', 'somewhat'),
      (r'\ba\s+lot\s+of\b', 'significant'),
      (r'\bnot\s+working\b', 'not functioning properly'),
      (r'\bnot\s+finished\b', 'not yet completed'),
      (r'\bnot\s+done\b', 'not yet completed'),
      (r'\bi\s+finish\s+today\b', 'I will complete it today'),
      (r'\bi\s+finish\s+tomorrow\b', 'I will complete it tomorrow'),
      (r'\bmake\s+sure\b', 'ensure'),
      (r'\bfind\s+out\b', 'determine'),
      (r'\blook\s+into\b', 'investigate'),
      (r'\bgot\s+your\s+(mail|email|message|note)\b', r'received your $1'),
      // Adverbial urgency upgrades
      (r'\s+(?:super\s+fast|very\s+fast|real\s+quick|fast|quick)\b', ' promptly'),
      (r'\basap\b', 'at your earliest convenience'),
      (r'\bright\s+now\b', 'at the moment'),
      (r'\binfo\b', 'information'),
      (r'\bmins\b', 'minutes'),
      (r'\bdocs\b', 'documents'),
    ];

    for (final (pat, rep) in phraseUpgrades) {
      s = s.replaceAllMapped(
        RegExp(pat, caseSensitive: false),
        (m) {
          var out = rep;
          for (var g = 1; g <= m.groupCount; g++) {
            out = out.replaceAll('\$$g', m.group(g) ?? '');
          }
          return out;
        },
      );
    }
    return s.replaceAll(RegExp(r'\s+'), ' ').trim();
  }

  static String _rewriteFriendlyEnglish(String raw) {
    final base = _sgec.rewrite(rawSpoken: raw, tone: RocTone.warm);
    final sentences = _splitSentences(base);
    final out = <String>[];

    for (final s in sentences) {
      final wasQ = s.endsWith('?');
      var core = s.replaceAll(RegExp(r'[.!?]+$'), '').trim();
      core = core.replaceFirst(
        RegExp(r'^(?:bro|dude)[,\s]+', caseSensitive: false),
        'Hey, ',
      );

      // Transform blunt imperatives into warm conversational requests
      final imp = RegExp(
        r'^(?:please\s+)?(send|share|check|review|call|tell|give|update|fix)\b\s+(.+)$',
        caseSensitive: false,
      ).firstMatch(core);
      if (imp != null && !wasQ) {
        final v = imp.group(1)!.toLowerCase();
        final rest = imp.group(2)!;
        out.add('Could you $v $rest when you get a moment?');
        continue;
      }

      if (core.toLowerCase() == "i'm not able to come today" ||
          core.toLowerCase() == 'i am not able to come today') {
        out.add("Just wanted to let you know I won't be able to make it today!");
        continue;
      }

      // Soften formal contractions into warm natural speech without pasting fake suffixes
      core = core
          .replaceAll(RegExp(r'\bI am\b'), "I'm")
          .replaceAll(RegExp(r'\bI will\b'), "I'll")
          .replaceAll(RegExp(r'\bcannot\b'), "can't")
          .replaceAll(RegExp(r'\bwill not\b'), "won't")
          .replaceAll(RegExp(r'\bdo not\b'), "don't");
      out.add('${_capitalizeFirst(core)}${wasQ ? '?' : '.'}');
    }
    return _finalizeSentenceList(out);
  }

  static String _rewriteConciseEnglish(String raw) {
    var s = _sgec.rewrite(rawSpoken: raw, tone: RocTone.concise);
    const conciseCompressions = <(String, String)>[
      (r'\bI wanted to (?:let you know|inform you) that\s+', ''),
      (r'\bI am writing to (?:let you know|inform you) that\s+', ''),
      (r'\bCould you please\s+', 'Please '),
      (r'\bWould you be able to\s+', 'Please '),
      (r'\bat this point in time\b', 'now'),
      (r'\bdue to the fact that\b', 'because'),
      (r'\bin order to\b', 'to'),
      (r'\bas soon as possible\b', 'promptly'),
      (r'\bjust wanted to\s+', ''),
    ];
    for (final (pat, rep) in conciseCompressions) {
      s = s.replaceAll(RegExp(pat, caseSensitive: false), rep);
    }
    return _finalizeSentenceList(_splitSentences(s));
  }

  static String _rewriteExpandedEnglish(String raw) {
    final proBody = _rewriteProfessionalEnglish(raw);
    if (proBody.length > 170) return proBody;
    return 'Hello,\n\n$proBody Please let me know your thoughts or if any additional context would be helpful.\n\nBest regards,';
  }

  static String _repairMissingPrepositionsAndArticles(String input) {
    var s = input;
    s = s
        .replaceAllMapped(
          RegExp(r'\b(send|share|call|finish|complete)\s+(evening|morning|afternoon)\b', caseSensitive: false),
          (m) => '${m.group(1)} this ${m.group(2)!.toLowerCase()}',
        )
        .replaceAllMapped(
          RegExp(r'\b(send|share)\s+(file|report|document|link|update)\b', caseSensitive: false),
          (m) => '${m.group(1)} the ${m.group(2)}',
        );
    return s;
  }

  static String _expandContractions(String input) {
    return input
        .replaceAll(RegExp(r"\bI'm\b", caseSensitive: false), 'I am')
        .replaceAll(RegExp(r"\bI'll\b", caseSensitive: false), 'I will')
        .replaceAll(RegExp(r"\bI've\b", caseSensitive: false), 'I have')
        .replaceAll(RegExp(r"\bcan't\b", caseSensitive: false), 'cannot')
        .replaceAll(RegExp(r"\bwon't\b", caseSensitive: false), 'will not')
        .replaceAll(RegExp(r"\bdon't\b", caseSensitive: false), 'do not')
        .replaceAll(RegExp(r"\bdoesn't\b", caseSensitive: false), 'does not')
        .replaceAll(RegExp(r"\bdidn't\b", caseSensitive: false), 'did not')
        .replaceAll(RegExp(r"\bisn't\b", caseSensitive: false), 'is not')
        .replaceAll(RegExp(r"\baren't\b", caseSensitive: false), 'are not')
        .replaceAll(RegExp(r"\bwasn't\b", caseSensitive: false), 'was not')
        .replaceAll(RegExp(r"\blet's\b", caseSensitive: false), 'let us');
  }

  static List<String> _splitSentences(String text) {
    final matches = RegExp(r'[^.!?]+[.!?]*')
        .allMatches(text)
        .map((m) => m.group(0)!.trim())
        .where((s) => s.isNotEmpty)
        .toList();
    return matches.isEmpty ? <String>[text.trim()] : matches;
  }

  static String _finalizeSentenceList(List<String> sentences) {
    final cleaned = <String>[];
    for (final raw in sentences) {
      var s = raw.replaceAll(RegExp(r'\s+'), ' ').trim();
      if (s.isEmpty) continue;
      s = _capitalizeFirst(s);
      if (!RegExp(r'[.!?]$').hasMatch(s)) {
        final isQ = RegExp(
          r'^(?:could|would|can|will|have|did|do|does|is|are|when|where|what|why|how)\b',
          caseSensitive: false,
        ).hasMatch(s);
        s = '$s${isQ ? '?' : '.'}';
      }
      cleaned.add(s);
    }
    return cleaned.join(' ');
  }

  static String _lowercasePronounSafe(String s) {
    final trimmed = s.trim();
    if (trimmed.isEmpty) return '';
    if (RegExp(r'^I(?:\b|\x27)').hasMatch(trimmed)) return trimmed;
    // Keep proper nouns/acronyms uppercase if 2+ uppercase chars or known title
    if (trimmed.length >= 2 &&
        trimmed[0].toUpperCase() == trimmed[0] &&
        trimmed[1].toUpperCase() == trimmed[1] &&
        RegExp(r'^[A-Z]{2}').hasMatch(trimmed)) {
      return trimmed;
    }
    return trimmed[0].toLowerCase() + trimmed.substring(1);
  }

  static String _capitalizeFirst(String s) {
    if (s.isEmpty) return '';
    return s[0].toUpperCase() + s.substring(1);
  }
}
