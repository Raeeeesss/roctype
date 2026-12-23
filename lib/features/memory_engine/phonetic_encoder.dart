import 'dart:math';

/// High-speed Double-Metaphone-inspired phonetic skeleton encoder tuned for
/// Global + Indian/Dravidian/Arabic proper nouns and compound brand mishearings
/// (e.g., "alex tomas" == "Alex Thomas", "tech rix" == "Teqrix", "koji code" == "Kozhikode").
abstract final class PhoneticEncoder {
  static final RegExp _nonAlphaNum = RegExp(r'[^a-z0-9]');

  /// Primary phonetic skeleton key stored in `memory_vocabulary.metaphone_key`.
  static String encodePhrase(String input) {
    return encodeVariants(input).first;
  }

  /// Produces 1 or 2 phonetic skeleton keys (primary + Dravidian/aspirated alternate)
  /// after collapsing spaces so split-word ASR errors ("tech rix" vs "Teqrix",
  /// "koji code" vs "Kozhikode") hash to the exact same key.
  static List<String> encodeVariants(String input) {
    final cleaned = input.toLowerCase().replaceAll(_nonAlphaNum, '');
    if (cleaned.isEmpty) return const <String>[''];

    final primary = _buildSkeleton(cleaned, alternateMode: false);
    final alternate = _buildSkeleton(cleaned, alternateMode: true);
    if (primary == alternate || alternate.isEmpty) {
      return <String>[primary];
    }
    return <String>[primary, alternate];
  }

  static String _buildSkeleton(String s, {required bool alternateMode}) {
    // Normalize common multi-character phonetic clusters
    var w = s
        .replaceAll('tch', 'ch')
        .replaceAll('ck', 'k')
        .replaceAll('qu', 'kw')
        .replaceAll('ph', 'f')
        .replaceAll('gh', 'g')
        .replaceAll('sh', 'S')
        .replaceAll('zh', alternateMode ? 'l' : 'j')
        .replaceAll('bh', 'b')
        .replaceAll('dh', 'd')
        .replaceAll('th', 't')
        .replaceAll('kh', 'k');

    // Handle 'ch': in tech/christ/chem/mechanic/arch or alternate mode -> 'k', else 'X'
    if (alternateMode ||
        w.contains('tech') ||
        w.contains('mech') ||
        w.contains('chr') ||
        w.contains('chem')) {
      w = w.replaceAll('ch', 'k');
    } else {
      w = w.replaceAll('ch', 'X');
    }

    final buf = StringBuffer();
    String? prevCode;

    for (var i = 0; i < w.length; i++) {
      final ch = w[i];
      final next = (i + 1 < w.length) ? w[i + 1] : '';
      String code = '';

      switch (ch) {
        case 'a':
        case 'e':
        case 'i':
        case 'o':
        case 'u':
        case 'y':
          // Keep leading vowel marker only at index 0 for short vowel-led names (e.g., Anto, Arun)
          if (i == 0) code = 'A';
        case 'b':
        case 'p':
          code = ch.toUpperCase();
        case 'c':
          if (next == 'e' || next == 'i' || next == 'y') {
            code = 'S';
          } else {
            code = 'K';
          }
        case 'd':
          code = 'D';
        case 'f':
          code = 'F';
        case 'g':
          if (!alternateMode && (next == 'e' || next == 'i' || next == 'y')) {
            code = 'J';
          } else {
            code = 'G';
          }
        case 'h':
          if (i == 0) code = 'H';
        case 'j':
          code = 'J';
        case 'k':
        case 'q':
          code = 'K';
        case 'l':
          code = 'L';
        case 'm':
          code = 'M';
        case 'n':
          code = 'N';
        case 'r':
          code = 'R';
        case 's':
        case 'z':
          code = 'S';
        case 'S':
          code = 'S';
        case 'X':
          code = alternateMode ? 'K' : 'X';
        case 't':
          code = 'T';
        case 'v':
        case 'w':
          code = 'V';
        case 'x':
          code = 'KS';
        default:
          if (ch.codeUnitAt(0) >= 48 && ch.codeUnitAt(0) <= 57) {
            code = ch;
          }
      }

      if (code.isNotEmpty) {
        for (var cIdx = 0; cIdx < code.length; cIdx++) {
          final unit = code[cIdx];
          if (unit != prevCode) {
            buf.write(unit);
            prevCode = unit;
          }
        }
      }
    }

    return buf.toString();
  }

  /// Normalized similarity in [0.0, 1.0] combining phonetic skeleton similarity
  /// and raw character Levenshtein similarity.
  static double phoneticSimilarity(String a, String b) {
    final normA = a.toLowerCase().replaceAll(_nonAlphaNum, '');
    final normB = b.toLowerCase().replaceAll(_nonAlphaNum, '');
    if (normA.isEmpty || normB.isEmpty) return 0.0;
    if (normA == normB) return 1.0;

    final variantsA = encodeVariants(a);
    final variantsB = encodeVariants(b);

    var bestSkeletonSim = 0.0;
    for (final ka in variantsA) {
      for (final kb in variantsB) {
        if (ka.isNotEmpty && ka == kb) {
          bestSkeletonSim = 1.0;
          break;
        }
        final sim = normalizedLevenshtein(ka, kb);
        if (sim > bestSkeletonSim) {
          bestSkeletonSim = sim;
        }
      }
      if (bestSkeletonSim == 1.0) break;
    }

    final surfaceSim = normalizedLevenshtein(normA, normB);
    return (0.72 * bestSkeletonSim) + (0.28 * surfaceSim);
  }

  static double normalizedLevenshtein(String a, String b) {
    if (a == b) return 1.0;
    if (a.isEmpty || b.isEmpty) return 0.0;
    final maxLen = max(a.length, b.length);
    final dist = levenshteinDistance(a, b);
    return (1.0 - (dist / maxLen)).clamp(0.0, 1.0);
  }

  static int levenshteinDistance(String s, String t) {
    final n = s.length;
    final m = t.length;
    if (n == 0) return m;
    if (m == 0) return n;

    var prev = List<int>.generate(m + 1, (i) => i);
    var curr = List<int>.filled(m + 1, 0);

    for (var i = 1; i <= n; i++) {
      curr[0] = i;
      final sc = s.codeUnitAt(i - 1);
      for (var j = 1; j <= m; j++) {
        final cost = (sc == t.codeUnitAt(j - 1)) ? 0 : 1;
        curr[j] = min(
          min(curr[j - 1] + 1, prev[j] + 1),
          prev[j - 1] + cost,
        );
      }
      final tmp = prev;
      prev = curr;
      curr = tmp;
    }
    return prev[m];
  }
}
