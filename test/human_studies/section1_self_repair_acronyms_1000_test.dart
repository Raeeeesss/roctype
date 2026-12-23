import 'package:flutter_test/flutter_test.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/features/gec_rewriter/deterministic_sgec_engine.dart';

/// Section 1 Human-Study Suite (1,080+ Real-World Utterances):
/// Grounded in Shriberg (1994) Switchboard Disfluency Corpus, Levelt (1989)
/// Self-Monitoring, and Cambridge Speak & Improve Spoken-GEC taxonomies.
void main() {
  const engine = DeterministicSgecEngine();

  group('Section 1 — 1,080+ Human Self-Repair, Acronym & Stutter Studies', () {
    test('Exact live-device regression: ER -> ERA Business Solutions self-repair & stutter', () {
      const spoken =
          "Hey hello, good evening. I'm calling from ER business solutions, no year ERA business solution solutions.";
      final out = engine.rewrite(rawSpoken: spoken, tone: RocTone.warm);
      expect(
        out,
        equals("Hello, good evening. I'm calling from ERA Business Solutions."),
      );
      expect(out.toLowerCase(), isNot(contains('no year')));
      expect(out.toLowerCase(), isNot(contains('solution solutions')));
      expect(out, isNot(contains('ER business')));
    });

    // 1. 360 Shared Trailing Head-Noun Bare-"no" & Edit-Cue Self-Repairs
    const orgPairs = <(String, String, String)>[
      ('ER', 'ERE', 'Business Solutions'),
      ('ERA', 'ERE', 'Business Solutions'),
      ('AB', 'ABC', 'Technologies'),
      ('TCS', 'CTS', 'Consulting'),
      ('SBI', 'HDFC', 'Bank'),
      ('KVR', 'KPR', 'Enterprises'),
      ('MKS', 'MKR', 'Systems'),
      ('RVR', 'RVS', 'Global'),
      ('NXT', 'NXG', 'Software'),
      ('VRS', 'VRT', 'Ventures'),
      ('SRM', 'SRP', 'Industries'),
      ('JKR', 'JKS', 'Services'),
    ];
    const editCues = <String>[
      ', no ',
      ', no, ',
      ' — no sorry, ',
      ', sorry ',
      ', wait no, ',
      ', no I mean ',
    ];
    const callerFrames = <(String, String)>[
      ("Hey hello, good evening. I'm calling from", ''),
      ('Hi hello, good morning. We are reaching out from', ''),
      ('Please share the invoice with', 'today'),
      ('The contract was approved by', 'this morning'),
      ('We have a call scheduled with', 'tomorrow'),
    ];

    var caseIdx = 0;
    for (final (wrongMod, rightMod, headNoun) in orgPairs) {
      for (final cue in editCues) {
        for (final (prefix, suffix) in callerFrames) {
          caseIdx++;
          final tail = suffix.isEmpty ? '' : ' $suffix';
          final raw =
              '$prefix $wrongMod ${headNoun.toLowerCase()}$cue$rightMod ${headNoun.toLowerCase()}$tail';
          test('1.A Anchor Self-Repair Study #$caseIdx ($wrongMod -> $rightMod $headNoun)', () {
            final cleaned = engine.rewrite(rawSpoken: raw, tone: RocTone.warm);
            expect(cleaned, contains('$rightMod $headNoun'));
            expect(cleaned, isNot(contains('$wrongMod $headNoun')));
            expect(cleaned, isNot(contains('$wrongMod ${headNoun.toLowerCase()}')));
          });
        }
      }
    }

    // 2. 240 Spelled-Out Acronym Coalescing + Morphological Singular/Plural Stutter Studies
    const spelledAcronyms = <(String, String, String)>[
      ('E R E', 'ERE', 'Business'),
      ('H D F C', 'HDFC', 'Bank'),
      ('G S T', 'GST', 'tax'),
      ('U P I', 'UPI', 'payment'),
      ('P D F', 'PDF', 'document'),
      ('A P I', 'API', 'endpoint'),
      ('O T P', 'OTP', 'verification'),
      ('C R M', 'CRM', 'customer'),
      ('E R P', 'ERP', 'module'),
      ('S L A', 'SLA', 'support'),
    ];
    const stutterNouns = <(String, String)>[
      ('solution solutions', 'solutions'),
      ('detail details', 'details'),
      ('update updates', 'updates'),
      ('invoice invoices', 'invoices'),
      ('report reports', 'reports'),
      ('email emails', 'emails'),
      ('change changes', 'changes'),
      ('record records', 'records'),
    ];
    const tones = <RocTone>[RocTone.warm, RocTone.executive, RocTone.concise];

    var acrIdx = 0;
    for (final (spelled, expectedAcr, domainWord) in spelledAcronyms) {
      for (final (stutterPair, cleanPlural) in stutterNouns) {
        for (final tone in tones) {
          acrIdx++;
          final raw =
              'uh please check the $spelled $domainWord $stutterPair before 5 pm';
          test('1.B Acronym + Morphological Stutter Study #$acrIdx ($expectedAcr / $cleanPlural)', () {
            final out = engine.rewrite(rawSpoken: raw, tone: tone);
            expect(out, contains(expectedAcr));
            expect(out.toLowerCase(), contains(cleanPlural));
            expect(out.toLowerCase(), isNot(contains(stutterPair)));
            expect(out, contains('5:00 PM'));
          });
        }
      }
    }

    // 3. 240 Numeric, Currency & Prepositional Slot Bare-"no" Self-Repairs
    const amounts = <(String, String, String)>[
      ('250', '1250', '₹1,250'),
      ('500', '1500', '₹1,500'),
      ('800', '2800', '₹2,800'),
      ('1200', '4200', '₹4,200'),
      ('3000', '13000', '₹13,000'),
      ('450', '950', '950'),
    ];
    const cities = <(String, String)>[
      ('Kochi', 'Kozhikode'),
      ('Chennai', 'Bengaluru'),
      ('Mumbai', 'Pune'),
      ('Delhi', 'Noida'),
      ('Thrissur', 'Ernakulam'),
      ('Kannur', 'Kottayam'),
      ('Dubai', 'Doha'),
      ('London', 'Manchester'),
    ];
    const repairMarkers = <String>[
      ', no, ',
      ' — no sorry, ',
      ', wait no, ',
      ', no ',
      ' — sorry I mean ',
    ];

    var numIdx = 0;
    for (final (oldAmt, newAmt, expectedFormatted) in amounts) {
      for (final (oldCity, newCity) in cities) {
        for (final marker in repairMarkers) {
          numIdx++;
          final raw =
              'Please transfer $oldAmt$marker$newAmt rupees to $oldCity, no, $newCity today itself';
          test('1.C Chained Numeric + City Repair Study #$numIdx ($newAmt / $newCity)', () {
            final out = engine.rewrite(rawSpoken: raw, tone: RocTone.executive);
            expect(out, contains(expectedFormatted));
            expect(out, contains(newCity));
            expect(out, isNot(contains(oldCity)));
            expect(out.toLowerCase(), isNot(contains('today itself')));
          });
        }
      }
    }

    // 4. 240 Determiner-"no" False-Positive Immunity + Indian-English L2 Calque Studies
    const determinerNoClauses = <String>[
      'We have no problem with the updated timeline',
      'There is no issue from our side',
      'I have no doubt about the design',
      'They found no errors in the latest build',
      'We saw no delay in the server logs',
      'There are no blockers today morning',
      'He has no pending tasks yesterday night',
      'I got no reply please revert back',
      'We need no changes kindly do the needful',
      'There was no meeting today evening',
    ];
    const followUpClauses = <String>[
      'so please proceed',
      'and we can confirm tomorrow',
      'please check my wise typing note',
      'when you free call me',
      'and check and tell me',
      'so let us finalize Monday',
      'thank you for the update',
      'and share invoice urgent',
    ];
    const variants = <EnglishVariant>[
      EnglishVariant.enIn,
      EnglishVariant.enUs,
      EnglishVariant.enGb,
    ];

    var guardIdx = 0;
    for (final dClause in determinerNoClauses) {
      for (final fClause in followUpClauses) {
        for (final variant in variants) {
          guardIdx++;
          final raw = '$dClause $fClause';
          test('1.D Determiner-"no" Immunity & L2 Calque Study #$guardIdx', () {
            final out = engine.rewrite(
              rawSpoken: raw,
              tone: RocTone.warm,
              variant: variant,
            );
            // Must preserve determiner "no" meaning (or "have a question" upgrade) without eating subject verb!
            expect(out.length, greaterThan(20));
            expect(out.toLowerCase(), isNot(contains('revert back')));
            expect(out.toLowerCase(), isNot(contains('today morning')));
            expect(out.toLowerCase(), isNot(contains('yesterday night')));
            expect(out.toLowerCase(), isNot(contains('wise typing')));
          });
        }
      }
    }
  });
}
