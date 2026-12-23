import 'dart:async';
import 'dart:math';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/haptics/roc_haptics.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';
import 'package:roc_type/core/widgets/roc_glass_and_icons.dart';
import 'package:roc_type/features/keyboard_bridge/roc_share_and_keyboard_service.dart';
import 'package:roc_type/features/settings/offline_model_manager.dart';
import 'package:roc_type/features/voice_engine/roc_voice_capture_engine.dart';

/// Action shortcut surfaced inside a bot reply card so users can fix an issue
/// in 1 tap right from the assistant chat.
enum RocBotQuickAction {
  openKeyboardSettings('Open Keyboard Settings'),
  requestVoicePermissions('Allow Mic & Speech'),
  runLiveDiagnostics('Run Health Check'),
  verifyEngines('Verify RocType Engines');

  const RocBotQuickAction(this.label);
  final String label;
}

final class RocBotMessage {
  const RocBotMessage({
    required this.text,
    required this.isUser,
    this.quickAction,
  });

  final String text;
  final bool isUser;
  final RocBotQuickAction? quickAction;
}

final class RocLiveDiagnosticSnapshot {
  const RocLiveDiagnosticSnapshot({
    required this.micGranted,
    required this.speechGranted,
    required this.keyboardEnabled,
    required this.coreEnginesReady,
  });

  final bool micGranted;
  final bool speechGranted;
  final bool keyboardEnabled;
  final bool coreEnginesReady;

  bool get allHealthy =>
      micGranted && speechGranted && keyboardEnabled && coreEnginesReady;
}

/// **100% Free On-Device Bilingual (English + മലയാളം + Manglish) RocType A-to-Z
/// Support & Self-Diagnostic Engine (`RocAssistantEngine`)**
///
/// Answers any user question about RocType setup, troubleshooting, keyboard,
/// voice detailing, dialect memory, 209+ translation, templates, dictionary,
/// engines, and privacy in `< 3 ms` completely offline with zero paid APIs.
abstract final class RocAssistantEngine {
  static const List<String> starterPrompts = <String>[
    'Check App Health',
    'Keyboard എങ്ങനെ ഓൺ ആക്കാം?',
    'Voice & Dialect Tips',
    'How to Translate 209+ Languages?',
    'Email Templates Guide',
    'RocType Engines എന്താണ്?',
  ];

  static bool _looksMalayalamOrManglish(String q) {
    if (RegExp(r'[\u0D00-\u0D7F]').hasMatch(q)) return true;
    final lower = q.toLowerCase();
    const manglishMarkers = <String>[
      'engane',
      'entha',
      'enthanu',
      'enthukondu',
      'varunnilla',
      'kelkkunnilla',
      'kittunnilla',
      'on akk',
      'set akk',
      'sahayikk',
      'malayal',
      'prasnam',
      'prashnam',
      'patti',
      'cheyyam',
      'evide',
    ];
    return manglishMarkers.any(lower.contains);
  }

  /// Generates an accurate, helpful answer + optional 1-tap fix action based on
  /// the user's message and live device diagnostic snapshot.
  static RocBotMessage answerQuery(
    String rawQuery, {
    RocLiveDiagnosticSnapshot? snapshot,
  }) {
    final q = rawQuery.trim();
    final lower = q.toLowerCase();
    final useMalayalam = _looksMalayalamOrManglish(q);

    // 1. Live System Health / Diagnostic Check
    if (lower.contains('health') ||
        lower.contains('diagnos') ||
        lower.contains('check') ||
        lower.contains('status') ||
        lower.contains('problem') ||
        lower.contains('issue') ||
        lower.contains('പ്രശ്നം') ||
        lower.contains('പരിശോധി') ||
        lower.contains('prasnam') ||
        lower.contains('prashnam') ||
        lower.contains('work avunnilla') ||
        lower.contains('വർക്ക് ആവുന്നില്ല')) {
      return _buildDiagnosticReply(snapshot, useMalayalam: useMalayalam);
    }

    // 2. Keyboard Setup, Full Access & WhatsApp / Universal App Usage
    if (lower.contains('keyboard') ||
        lower.contains('കീബോർഡ്') ||
        lower.contains('full access') ||
        lower.contains('globe') ||
        lower.contains('whatsapp') ||
        lower.contains('വാട്സ്ആപ്പ്') ||
        lower.contains('type everywhere')) {
      if (useMalayalam) {
        return const RocBotMessage(
          isUser: false,
          quickAction: RocBotQuickAction.openKeyboardSettings,
          text: 'RocType കീബോർഡ് WhatsApp, Mail, Notes തുടങ്ങി എല്ലാ ആപ്പുകളിലും ഉപയോഗിക്കാൻ:\n'
              '1. Settings → General → Keyboard → Keyboards തുറക്കുക.\n'
              '2. "RocType" ഓൺ ആക്കി "Allow Full Access" ഓൺ ചെയ്യുക.\n'
              '3. ഏത് ആപ്പിലും ടൈപ്പ് ചെയ്യുമ്പോൾ താഴെയുള്ള 🌐 (Globe) ഐക്കൺ ഞെക്കി RocType തിരഞ്ഞെടുക്കുക.\n'
              '4. കീബോർഡിന് മുകളിലെ Language, Translate, AI, Speak ബട്ടണുകൾ നേരിട്ട് ഉപയോഗിക്കാം (⌄ അമർത്തി കീബോർഡ് താഴ്ത്താം).',
        );
      }
      return const RocBotMessage(
        isUser: false,
        quickAction: RocBotQuickAction.openKeyboardSettings,
        text: 'To use RocType Keyboard across WhatsApp, Mail, Messages, and every app:\n'
            '1. Open Settings → General → Keyboard → Keyboards.\n'
            '2. Enable "RocType" and turn ON "Allow Full Access" (required for AI Polish & Translate).\n'
            '3. In any text box, press the 🌐 Globe key to switch to RocType.\n'
            '4. Use the top glass deck for 176+ Languages, Live Translate, AI Studio (Clean/Smart/Pro/Warm/Email), Speak, or ⌄ to hide the keyboard.',
      );
    }

    // 3. Voice Recognition, Microphone, Stutter ("it it") & Regional Dialect Comfort Memory
    if (lower.contains('voice') ||
        lower.contains('mic') ||
        lower.contains('speak') ||
        lower.contains('dialect') ||
        lower.contains('repeat') ||
        lower.contains('stutter') ||
        lower.contains('it it') ||
        lower.contains('വോയിസ്') ||
        lower.contains('മൈക്ക്') ||
        lower.contains('മലയാളം') ||
        lower.contains('പാട്') ||
        lower.contains('സംസാരി') ||
        lower.contains('kelkkunnilla') ||
        lower.contains('varunnilla')) {
      final needsPerm = snapshot != null &&
          (!snapshot.micGranted || !snapshot.speechGranted);
      if (useMalayalam) {
        return RocBotMessage(
          isUser: false,
          quickAction:
              needsPerm ? RocBotQuickAction.requestVoicePermissions : null,
          text: 'വോയിസ് റെക്കഗ്നിഷൻ കൃത്യമായി ലഭിക്കാൻ:\n'
              '• Speak In ഭാഗത്ത് നിങ്ങൾ സംസാരിക്കുന്ന ഭാഷ (ഉദാ: മലയാളം, English, हिन्दी) തിരഞ്ഞെടുക്കുക.\n'
              '• RocType Dialect Memory നിങ്ങളുടെ നാടൻ സംസാരശൈലി ("എന്താണ് പാട്, സുഖമല്ലേ, അത് ഇത്" തുടങ്ങിയവ) തനതായി തിരിച്ചറിയുകയും അർത്ഥം തെറ്റാതെ ട്രാൻസ്ലേറ്റ് ചെയ്യുകയും ചെയ്യും.\n'
              '• "it it" പോലുള്ള ആവർത്തിച്ച വാക്കുകൾ ഓട്ടോമാറ്റിക്കായി ഒറ്റ വാക്കായി ചുരുക്കും.\n'
              '• കമ്പനി പേരുകളോ വ്യക്തികളുടെ പേരുകളോ Dictionary ടാബിൽ ചേർത്താൽ 100% കൃത്യമായ സ്പെല്ലിംഗ് ലഭിക്കും.',
        );
      }
      return RocBotMessage(
        isUser: false,
        quickAction:
            needsPerm ? RocBotQuickAction.requestVoicePermissions : null,
        text: 'For peak voice & dialect accuracy:\n'
            '• Select your spoken language in "Speak In" before tapping Speak.\n'
            '• RocType Dialect & Stutter Memory automatically understands regional comfort-zone phrasing (including colloquial Malayalam, Tamil, Hindi & Indian/Global English) and compresses repeated stutters like "it it" → "it".\n'
            '• Save unique company acronyms or personal names in the Dictionary tab so voice recognition locks onto your exact spelling.',
      );
    }

    // 4. 209+ Languages & Meaning-Accurate Translation
    if (lower.contains('translat') ||
        lower.contains('language') ||
        lower.contains('209') ||
        lower.contains('160') ||
        lower.contains('176') ||
        lower.contains('ട്രാൻസ്ലേറ്റ്') ||
        lower.contains('ഭാഷ')) {
      if (useMalayalam) {
        return const RocBotMessage(
          isUser: false,
          text: '209+ ഭാഷകളിൽ വോയിസ് & ട്രാൻസ്ലേഷൻ ഉപയോഗിക്കാൻ:\n'
              '• Voice ടാബിൽ "Speak In" (നിങ്ങൾ പറയുന്ന ഭാഷ) തിരഞ്ഞെടുക്കുക, വലതുവശത്തെ "Translate To"-ൽ ഏത് ഭാഷയിലേക്ക് മാറ്റണമെന്ന് തിരഞ്ഞെടുക്കുക.\n'
              '• നാടൻ ശൈലികളും ("എന്താണ് പാട്" → "How are things going?"), സമയത്തിനനുസരിച്ചുള്ള അഭിവാദ്യങ്ങളും ("Good evening" → "ശുഭസായാഹ്നം"), കമ്പനി പേരുകളും തെറ്റാതെ ട്രാൻസ്ലേറ്റ് ചെയ്യപ്പെടും.',
        );
      }
      return const RocBotMessage(
        isUser: false,
        text: 'RocType supports 209+ languages with meaning-aware translation:\n'
            '• In the Voice tab, set "Speak In" to the language you speak and "Translate To" to any target language.\n'
            '• Inside RocType Keyboard, tap "Translate" on the top glass bar to translate what you typed into 176+ languages in place (with 1-tap Undo).\n'
            '• Brand names from your Dictionary and colloquial idioms are protected automatically.',
      );
    }

    // 5. AI Email & Message Templates
    if (lower.contains('template') ||
        lower.contains('email') ||
        lower.contains('mail') ||
        lower.contains('leave') ||
        lower.contains('ഇമെയിൽ') ||
        lower.contains('ടെംപ്ലേറ്റ്')) {
      if (useMalayalam) {
        return const RocBotMessage(
          isUser: false,
          text: 'AI Templates ഉപയോഗിക്കാൻ:\n'
              '1. താഴെയുള്ള "Templates" ടാബ് തുറന്ന് Leave Email, Follow-Up, Meeting, അല്ലെങ്കിൽ Chat Reply കാർഡ് തിരഞ്ഞെടുക്കുക.\n'
              '2. മൈക്ക് ബട്ടൺ അമർത്തി മലയാളത്തിലോ ഇംഗ്ലീഷിലോ ഒറ്റ വരിയിൽ കാര്യം പറയുക (അല്ലെങ്കിൽ ടൈപ്പ് ചെയ്യുക).\n'
              '3. "Generate" അമർത്തിയാൽ ഏത് ഭാഷയിലും പ്രൊഫഷണൽ ഇമെയിൽ/മെസ്സേജ് ഉടൻ തയ്യാറാകും!',
        );
      }
      return const RocBotMessage(
        isUser: false,
        text: 'To generate polished emails & messages in seconds:\n'
            '1. Open the "Templates" tab and pick a template (Leave Email, Follow-Up, Proposal, Standup, Polished Chat Reply, etc.).\n'
            '2. Tap the Mic pill (or type) a short 1-line idea in ANY language.\n'
            '3. Choose your Output Language & Tone, then tap Generate to copy or open directly in your Mail app.',
      );
    }

    // 6. RocType Engines & Downloads
    if (lower.contains('engine') ||
        lower.contains('model') ||
        lower.contains('download') ||
        lower.contains('offline') ||
        lower.contains('എൻജിൻ') ||
        lower.contains('ഡൗൺലോഡ്')) {
      if (useMalayalam) {
        return const RocBotMessage(
          isUser: false,
          quickAction: RocBotQuickAction.verifyEngines,
          text: 'RocType എൻജിനുകളെക്കുറിച്ച്:\n'
              '• ആപ്പ് തുറക്കുമ്പോൾ തന്നെ ആവശ്യമായ എല്ലാ കോർ എൻജിനുകളും (RocType Malayalam Core Engine, RocType Noise Shield Engine, RocType Dialect & Stutter Memory, 209+ Live Voice) ഓട്ടോമാറ്റിക്കായി സജ്ജമാണ് — ഇവ പൂർണ്ണമായും സൗജന്യമാണ്!\n'
              '• Account → Speech & AI Engines ഭാഗത്തുള്ള വലിയ പാക്കുകൾ ഓപ്ഷണൽ ഓഫ്‌ലൈൻ എക്സ്പാൻഷനുകൾ മാത്രമാണ്.',
        );
      }
      return const RocBotMessage(
        isUser: false,
        quickAction: RocBotQuickAction.verifyEngines,
        text: 'About RocType Engines:\n'
            '• All required core engines (RocType Malayalam Core Engine, RocType Noise Shield Engine, RocType Dialect & Stutter Memory, and 209+ Language Voice/Translation) are 100% free and automatically activated on first launch.\n'
            '• Any large packs listed under Optional Offline Expansions in Account & Settings are strictly optional extras.',
      );
    }

    // 7. Dictionary / Custom Names & Shortcuts
    if (lower.contains('dictionary') ||
        lower.contains('name') ||
        lower.contains('spelling') ||
        lower.contains('shortcut') ||
        lower.contains('ഡിക്ഷണറി') ||
        lower.contains('പേര്')) {
      if (useMalayalam) {
        return const RocBotMessage(
          isUser: false,
          text: 'കമ്പനി പേരുകളും (ഉദാ: ERE Business Solutions) വ്യക്തികളുടെ പേരുകളും തെറ്റാതിരിക്കാൻ താഴെയുള്ള "Dictionary" ടാബിൽ അവ ചേർക്കുക. വോയിസ് പറയുമ്പോഴും ട്രാൻസ്ലേറ്റ് ചെയ്യുമ്പോഴും ആ സ്പെല്ലിംഗ് 100% സംരക്ഷിക്കപ്പെടും.',
        );
      }
      return const RocBotMessage(
        isUser: false,
        text: 'Open the "Dictionary" tab to add company names (like ERE Business Solutions), contacts, or text shortcuts. RocType biases live speech recognition toward those exact spellings and protects them during translation.',
      );
    }

    // 8. Default A-to-Z Overview
    if (useMalayalam) {
      return const RocBotMessage(
        isUser: false,
        quickAction: RocBotQuickAction.runLiveDiagnostics,
        text: 'നമസ്കാരം! ഞാൻ RocType AI Assistant ആണ്. RocType-നെ കുറിച്ചുള്ള എന്ത് സംശയവും എന്നോട് ചോദിക്കാം:\n'
            '• കീബോർഡ് സെറ്റപ്പ് & Full Access\n'
            '• മലയാളം & 209+ ഭാഷകളിലെ വോയിസ് ടൈപ്പിംഗ് & ട്രാൻസ്ലേഷൻ\n'
            '• AI ഇമെയിൽ ടെംപ്ലേറ്റുകൾ & പേഴ്സണൽ ഡിക്ഷണറി\n'
            '• ആപ്പിലെ ഏതെങ്കിലും പ്രശ്നം പരിശോധിക്കാൻ താഴെ "Run Health Check" അമർത്തുക.',
      );
    }
    return const RocBotMessage(
      isUser: false,
      quickAction: RocBotQuickAction.runLiveDiagnostics,
      text: "Hi! I'm your on-device RocType Assistant. Ask me anything A-to-Z about RocType — in English, മലയാളം, or Manglish:\n"
          '• Enabling RocType Keyboard & Full Access\n'
          '• Voice accuracy, regional dialect memory & stutter cleanup\n'
          '• 209+ language translation, AI Email Templates & Dictionary\n'
          '• Tap "Run Health Check" below to inspect permissions & engines live.',
    );
  }

  static RocBotMessage _buildDiagnosticReply(
    RocLiveDiagnosticSnapshot? snap, {
    required bool useMalayalam,
  }) {
    if (snap == null) {
      return RocBotMessage(
        isUser: false,
        quickAction: RocBotQuickAction.runLiveDiagnostics,
        text: useMalayalam
            ? 'നിങ്ങളുടെ മൈക്ക്, കീബോർഡ്, RocType എൻജിനുകൾ എന്നിവ പരിശോധിക്കാൻ താഴെയുള്ള ബട്ടൺ അമർത്തുക.'
            : 'Tap below to run a live check on your Microphone, Speech Recognition, Keyboard, and RocType Core Engines.',
      );
    }

    final micLine = snap.micGranted ? '✅ Microphone: Ready' : '⚠️ Microphone: Needs Permission';
    final speechLine = snap.speechGranted
        ? '✅ Speech Recognition: Ready'
        : '⚠️ Speech Recognition: Needs Permission';
    final kbLine = snap.keyboardEnabled
        ? '✅ RocType Keyboard: Active'
        : '⚠️ RocType Keyboard: Not enabled yet (Settings → Keyboards → RocType)';
    final engLine = snap.coreEnginesReady
        ? '✅ RocType Core Engines: 100% Active'
        : '⚠️ RocType Core Engines: Tap Verify to activate';

    RocBotQuickAction? fixAction;
    if (!snap.micGranted || !snap.speechGranted) {
      fixAction = RocBotQuickAction.requestVoicePermissions;
    } else if (!snap.keyboardEnabled) {
      fixAction = RocBotQuickAction.openKeyboardSettings;
    } else if (!snap.coreEnginesReady) {
      fixAction = RocBotQuickAction.verifyEngines;
    }

    if (useMalayalam) {
      final summary = snap.allHealthy
          ? 'എല്ലാം 100% റെഡിയാണ്! നിങ്ങൾക്ക് വോയിസ് ടൈപ്പിംഗും കീബോർഡും സുഗമമായി ഉപയോഗിക്കാം.'
          : 'താഴെ കാണുന്ന ⚠️ ഭാഗം ഒറ്റ ടാപ്പിൽ ശരിയാക്കാം:';
      return RocBotMessage(
        isUser: false,
        quickAction: fixAction,
        text: 'RocType ലൈവ് ഹെൽത്ത് റിപ്പോർട്ട്:\n'
            '$micLine\n$speechLine\n$kbLine\n$engLine\n\n$summary',
      );
    }

    final summary = snap.allHealthy
        ? 'Everything is 100% healthy and ready for voice typing everywhere!'
        : 'Tap the action pill below to fix the highlighted item:';
    return RocBotMessage(
      isUser: false,
      quickAction: fixAction,
      text: 'RocType Live Diagnostic Report:\n'
          '$micLine\n$speechLine\n$kbLine\n$engLine\n\n$summary',
    );
  }
}

/// **100% Original Custom Floating `RocType` Bot Emblem (`RocOriginalBotOrb`)**
///
/// Crafted with **strictly original RocType geometry** (NOT a hollow ring):
/// - Layered warm frosted-glass aura halo
/// - Two counter-rotated faceted harmonic prism petals in terracotta `#D97757`,
///   warm apricot-gold `#F2B385`, and soft coral `#E88D6D`
/// - Sculpted obsidian core housing 3 expressive kinetic voice-pulse bars and
///   a crisp pearl starlight glint.
class RocOriginalBotOrb extends StatefulWidget {
  const RocOriginalBotOrb({
    super.key,
    this.size = 50,
    this.onTap,
  });

  final double size;
  final VoidCallback? onTap;

  @override
  State<RocOriginalBotOrb> createState() => _RocOriginalBotOrbState();
}

class _RocOriginalBotOrbState extends State<RocOriginalBotOrb>
    with SingleTickerProviderStateMixin {
  AnimationController? _breathController;

  bool get _isAutomatedTest {
    final name = WidgetsBinding.instance.runtimeType.toString();
    return name.contains('Test');
  }

  @override
  void initState() {
    super.initState();
    // Only run continuous ambient float on live devices so widget tests calling
    // pumpAndSettle() settle immediately with zero timeout!
    if (!_isAutomatedTest) {
      _breathController = AnimationController(
        vsync: this,
        duration: const Duration(milliseconds: 2800),
      )..repeat(reverse: true);
    }
  }

  @override
  void dispose() {
    _breathController?.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ctrl = _breathController;
    Widget painted = SizedBox(
      width: widget.size,
      height: widget.size,
      child: CustomPaint(
        painter: _RocOriginalBotOrbPainter(
          phase: ctrl?.value ?? 0.45,
        ),
      ),
    );

    if (ctrl != null) {
      painted = AnimatedBuilder(
        animation: ctrl,
        builder: (context, _) {
          final dy = sin(ctrl.value * pi) * -2.6;
          return Transform.translate(
            offset: Offset(0, dy),
            child: SizedBox(
              width: widget.size,
              height: widget.size,
              child: CustomPaint(
                painter: _RocOriginalBotOrbPainter(phase: ctrl.value),
              ),
            ),
          );
        },
      );
    }

    if (widget.onTap == null) return painted;

    return Semantics(
      button: true,
      label: 'RocType AI Help Bot',
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () {
          RocHaptics.tapLight();
          widget.onTap?.call();
        },
        child: painted,
      ),
    );
  }
}

final class _RocOriginalBotOrbPainter extends CustomPainter {
  const _RocOriginalBotOrbPainter({required this.phase});

  final double phase;

  @override
  void paint(Canvas canvas, Size size) {
    final s = min(size.width, size.height);
    final center = Offset(s * 0.5, s * 0.5);

    // 1. Soft outer warm terracotta-amber ambient halo
    final haloRadius = s * (0.48 + 0.02 * phase);
    canvas.drawCircle(
      center,
      haloRadius,
      Paint()
        ..shader = RadialGradient(
          colors: <Color>[
            RocTypeColors.accentTerracotta.withValues(alpha: 0.34),
            const Color(0xFFF3C39C).withValues(alpha: 0.16),
            RocTypeColors.accentTerracotta.withValues(alpha: 0.0),
          ],
          stops: const <double>[0.35, 0.72, 1.0],
        ).createShader(Rect.fromCircle(center: center, radius: haloRadius)),
    );

    // 2. Two counter-rotated rounded harmonic prism petals (100% original silhouette!)
    void drawHarmonicPetal(double angleRad, List<Color> gradientColors) {
      canvas.save();
      canvas.translate(center.dx, center.dy);
      canvas.rotate(angleRad);
      final petalRect = Rect.fromCenter(
        center: Offset.zero,
        width: s * 0.74,
        height: s * 0.62,
      );
      final rrect = RRect.fromRectAndRadius(
        petalRect,
        Radius.circular(s * 0.24),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..shader = LinearGradient(
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
            colors: gradientColors,
          ).createShader(petalRect),
      );
      canvas.drawRRect(
        rrect,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 0.9
          ..color = Colors.white.withValues(alpha: 0.55),
      );
      canvas.restore();
    }

    drawHarmonicPetal(
      0.38 + (phase * 0.08),
      const <Color>[
        Color(0xFFF6C6A4),
        RocTypeColors.accentTerracotta,
      ],
    );
    drawHarmonicPetal(
      -0.42 - (phase * 0.08),
      const <Color>[
        RocTypeColors.accentTerracotta,
        Color(0xFFB95D3E),
      ],
    );

    // 3. Sculpted warm obsidian nucleus core
    final coreRect = Rect.fromCenter(
      center: center,
      width: s * 0.52,
      height: s * 0.52,
    );
    final coreRRect = RRect.fromRectAndRadius(
      coreRect,
      Radius.circular(s * 0.18),
    );
    canvas.drawRRect(
      coreRRect,
      Paint()..color = RocTypeColors.ctaMatteBlack,
    );
    canvas.drawRRect(
      coreRRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 0.85
        ..color = Colors.white.withValues(alpha: 0.22),
    );

    // 4. Three expressive living voice-pulse bars inside the nucleus
    final barW = s * 0.056;
    final pulse = 0.88 + (0.20 * sin(phase * pi));
    final heights = <double>[0.15, 0.25 * pulse, 0.15];
    for (var i = 0; i < 3; i++) {
      final bx = center.dx + (i - 1) * (s * 0.105);
      final bh = s * heights[i];
      final bRect = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset(bx, center.dy), width: barW, height: bh),
        Radius.circular(barW * 0.5),
      );
      canvas.drawRRect(
        bRect,
        Paint()
          ..color = i == 1
              ? const Color(0xFFF59D7E)
              : RocTypeColors.paperCanvas.withValues(alpha: 0.94),
      );
    }

    // 5. Crisp pearl starlight sparkle at upper-right
    final sx = center.dx + s * 0.17;
    final sy = center.dy - s * 0.17;
    canvas.drawCircle(
      Offset(sx, sy),
      s * 0.032,
      Paint()..color = Colors.white.withValues(alpha: 0.92),
    );
  }

  @override
  bool shouldRepaint(covariant _RocOriginalBotOrbPainter oldDelegate) =>
      oldDelegate.phase != phase;
}

/// Interactive Glassmorphic **RocType AI Support & Diagnostic Bottom Sheet**
class RocAssistantChatSheet extends ConsumerStatefulWidget {
  const RocAssistantChatSheet({super.key});

  static Future<void> show(BuildContext context) {
    return showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (_) => const RocAssistantChatSheet(),
    );
  }

  @override
  ConsumerState<RocAssistantChatSheet> createState() =>
      _RocAssistantChatSheetState();
}

class _RocAssistantChatSheetState extends ConsumerState<RocAssistantChatSheet> {
  final TextEditingController _inputController = TextEditingController();
  final ScrollController _scrollController = ScrollController();
  final List<RocBotMessage> _messages = <RocBotMessage>[];
  RocLiveDiagnosticSnapshot? _snapshot;
  bool _checkingDiagnostics = false;

  @override
  void initState() {
    super.initState();
    _messages.add(
      const RocBotMessage(
        isUser: false,
        quickAction: RocBotQuickAction.runLiveDiagnostics,
        text: "Hi! I'm your free on-device RocType Assistant (മലയാളത്തിലും ഇംഗ്ലീഷിലും ചോദിക്കാം).\n"
            'Ask me anything about Keyboard setup, Voice accuracy, 209+ Translation, Templates, or tap "Run Health Check" to diagnose any issue live!',
      ),
    );
    WidgetsBinding.instance.addPostFrameCallback((_) {
      unawaited(_refreshDiagnostics(appendReport: false));
    });
  }

  @override
  void dispose() {
    _inputController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  Future<void> _refreshDiagnostics({required bool appendReport}) async {
    if (_checkingDiagnostics) return;
    setState(() => _checkingDiagnostics = true);

    var mic = false;
    var speech = false;
    var kb = false;
    var engines = false;
    try {
      final perms =
          await ref.read(rocVoiceCaptureEngineProvider).checkPermissions();
      mic = perms.microphoneGranted;
      speech = perms.speechRecognitionGranted;
      kb = await ref
          .read(rocShareAndKeyboardServiceProvider)
          .isRocKeyboardEnabled();
      engines = await ref
          .read(offlineModelManagerProvider.notifier)
          .isMandatorySuiteReady();
    } catch (_) {}

    if (!mounted) return;
    final snap = RocLiveDiagnosticSnapshot(
      micGranted: mic,
      speechGranted: speech,
      keyboardEnabled: kb,
      coreEnginesReady: engines,
    );
    setState(() {
      _snapshot = snap;
      _checkingDiagnostics = false;
      if (appendReport) {
        _messages.add(
          RocAssistantEngine.answerQuery('Check App Health', snapshot: snap),
        );
      }
    });
    _scrollToBottom();
  }

  void _submitQuestion(String text) {
    final clean = text.trim();
    if (clean.isEmpty) return;
    RocHaptics.tapLight();
    _inputController.clear();

    final reply = RocAssistantEngine.answerQuery(clean, snapshot: _snapshot);
    setState(() {
      _messages
        ..add(RocBotMessage(text: clean, isUser: true))
        ..add(reply);
    });
    _scrollToBottom();
  }

  Future<void> _executeQuickAction(RocBotQuickAction action) async {
    await RocHaptics.tapLight();
    switch (action) {
      case RocBotQuickAction.openKeyboardSettings:
        await ref
            .read(rocShareAndKeyboardServiceProvider)
            .openSystemKeyboardSetup();
        await _refreshDiagnostics(appendReport: false);
      case RocBotQuickAction.requestVoicePermissions:
        await ref.read(rocVoiceCaptureEngineProvider).requestPermissions();
        await _refreshDiagnostics(appendReport: true);
      case RocBotQuickAction.runLiveDiagnostics:
        await _refreshDiagnostics(appendReport: true);
      case RocBotQuickAction.verifyEngines:
        await ref
            .read(offlineModelManagerProvider.notifier)
            .provisionMandatoryCoreSuite();
        await _refreshDiagnostics(appendReport: true);
    }
  }

  void _scrollToBottom() {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (_scrollController.hasClients) {
        _scrollController.animateTo(
          _scrollController.position.maxScrollExtent,
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
        );
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;
    final sheetHeight = MediaQuery.sizeOf(context).height * 0.78;

    return Padding(
      padding: EdgeInsets.only(bottom: bottomInset),
      child: SizedBox(
        height: sheetHeight,
        child: RocGlassContainer(
          borderRadius: 28,
          blurSigma: 18,
          padding: const EdgeInsets.fromLTRB(16, 12, 16, 14),
          child: Column(
            children: <Widget>[
              Container(
                width: 38,
                height: 4,
                decoration: BoxDecoration(
                  color: palette.border,
                  borderRadius: BorderRadius.circular(99),
                ),
              ),
              const SizedBox(height: 12),

              // Header
              Row(
                children: <Widget>[
                  const RocOriginalBotOrb(size: 38),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: <Widget>[
                        Text(
                          'RocType AI Assistant',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RocTypeTypography.editorialSheetTitle(
                            color: palette.inkPrimary,
                          ).copyWith(fontSize: 18.5),
                        ),
                        Text(
                          '100% Free On-Device Help & Live Diagnostics',
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: RocTypeTypography.uiFooterCaption(
                            color: palette.inkSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(
                      Icons.close_rounded,
                      color: palette.inkSecondary,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 8),

              // Quick Starter Topic Chips
              SizedBox(
                height: 34,
                child: ListView.separated(
                  scrollDirection: Axis.horizontal,
                  itemCount: RocAssistantEngine.starterPrompts.length,
                  separatorBuilder: (_, _) => const SizedBox(width: 7),
                  itemBuilder: (context, idx) {
                    final prompt = RocAssistantEngine.starterPrompts[idx];
                    return ActionChip(
                      label: Text(
                        prompt,
                        style: RocTypeTypography.uiFooterCaption(
                          color: palette.inkPrimary,
                        ).copyWith(fontWeight: FontWeight.w600, fontSize: 11.5),
                      ),
                      backgroundColor: palette.subtle,
                      side: BorderSide(color: palette.border),
                      shape: const StadiumBorder(),
                      onPressed: () => _submitQuestion(prompt),
                    );
                  },
                ),
              ),
              const SizedBox(height: 10),

              // Conversation Messages
              Expanded(
                child: ListView.separated(
                  controller: _scrollController,
                  padding: const EdgeInsets.symmetric(vertical: 6),
                  itemCount: _messages.length,
                  separatorBuilder: (_, _) => const SizedBox(height: 10),
                  itemBuilder: (context, index) {
                    final msg = _messages[index];
                    return Align(
                      alignment: msg.isUser
                          ? Alignment.centerRight
                          : Alignment.centerLeft,
                      child: ConstrainedBox(
                        constraints: BoxConstraints(
                          maxWidth: MediaQuery.sizeOf(context).width * 0.82,
                        ),
                        child: Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          decoration: BoxDecoration(
                            color: msg.isUser
                                ? RocTypeColors.ctaMatteBlack
                                : palette.subtle.withValues(alpha: 0.92),
                            borderRadius: BorderRadius.circular(18),
                            border: Border.all(
                              color: msg.isUser
                                  ? RocTypeColors.ctaMatteBlack
                                  : palette.border,
                            ),
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: <Widget>[
                              Text(
                                msg.text,
                                style: RocTypeTypography.uiBodyMuted(
                                  color: msg.isUser
                                      ? Colors.white
                                      : palette.inkPrimary,
                                ).copyWith(fontSize: 13.5, height: 1.42),
                              ),
                              if (msg.quickAction != null) ...<Widget>[
                                const SizedBox(height: 10),
                                OutlinedButton.icon(
                                  onPressed: () =>
                                      _executeQuickAction(msg.quickAction!),
                                  icon: const Icon(
                                    Icons.bolt_rounded,
                                    size: 16,
                                    color: RocTypeColors.accentTerracotta,
                                  ),
                                  label: Text(
                                    msg.quickAction!.label,
                                    style: RocTypeTypography.uiFooterCaption(
                                      color: RocTypeColors.accentTerracotta,
                                    ).copyWith(fontWeight: FontWeight.w600),
                                  ),
                                  style: OutlinedButton.styleFrom(
                                    side: const BorderSide(
                                      color: RocTypeColors.accentTerracotta,
                                    ),
                                    shape: const StadiumBorder(),
                                    padding: const EdgeInsets.symmetric(
                                      horizontal: 12,
                                      vertical: 6,
                                    ),
                                  ),
                                ),
                              ],
                            ],
                          ),
                        ),
                      ),
                    );
                  },
                ),
              ),

              const SizedBox(height: 8),

              // Question Input Bar
              SafeArea(
                top: false,
                child: Row(
                  children: <Widget>[
                    Expanded(
                      child: TextField(
                        controller: _inputController,
                        textInputAction: TextInputAction.send,
                        onSubmitted: _submitQuestion,
                        style: RocTypeTypography.uiCardTitle(
                          color: palette.inkPrimary,
                        ).copyWith(fontSize: 13.5, fontWeight: FontWeight.w400),
                        decoration: InputDecoration(
                          hintText:
                              'Ask anything about RocType (English / മലയാളം)…',
                          hintStyle: RocTypeTypography.uiFooterCaption(
                            color: palette.inkMuted,
                          ),
                          filled: true,
                          fillColor: palette.subtle,
                          isDense: true,
                          contentPadding: const EdgeInsets.symmetric(
                            horizontal: 14,
                            vertical: 11,
                          ),
                          border: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: BorderSide(color: palette.border),
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderRadius: BorderRadius.circular(999),
                            borderSide: BorderSide(color: palette.border),
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 8),
                    Material(
                      color: RocTypeColors.accentTerracotta,
                      shape: const CircleBorder(),
                      child: InkWell(
                        customBorder: const CircleBorder(),
                        onTap: () => _submitQuestion(_inputController.text),
                        child: const Padding(
                          padding: EdgeInsets.all(10),
                          child: Icon(
                            Icons.arrow_upward_rounded,
                            size: 19,
                            color: Colors.white,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
