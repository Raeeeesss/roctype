import 'dart:math';

import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/constants/roc_constants.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';
import 'package:roc_type/core/theme/roc_type_typography.dart';

/// Original RocType brand emblem: matte obsidian rounded keycap containing
/// 5 symmetric voice-wave bars with the center terracotta pulse bar.
class RocTypeMark extends StatelessWidget {
  const RocTypeMark({
    super.key,
    this.size = 34,
    this.showKeycapBadge = true,
  });

  final double size;
  final bool showKeycapBadge;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RocTypeMarkPainter(showKeycapBadge: showKeycapBadge),
      ),
    );
  }
}

final class _RocTypeMarkPainter extends CustomPainter {
  const _RocTypeMarkPainter({required this.showKeycapBadge});

  final bool showKeycapBadge;

  @override
  void paint(Canvas canvas, Size size) {
    final s = min(size.width, size.height);
    if (showKeycapBadge) {
      final badgeRect = Rect.fromLTWH(0, 0, s, s);
      final badgeRRect = RRect.fromRectAndRadius(
        badgeRect,
        Radius.circular(s * 0.25),
      );
      canvas.drawRRect(
        badgeRRect,
        Paint()..color = RocTypeColors.ctaMatteBlack,
      );
    }

    final barW = s * 0.095;
    final spacing = s * 0.155;
    const heights = <double>[0.22, 0.42, 0.62, 0.42, 0.22];
    final cy = s * 0.5;

    for (var i = 0; i < 5; i++) {
      final cx = (s * 0.5) + (i - 2) * spacing;
      final h = s * heights[i];
      final rect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: barW,
        height: h,
      );
      final rrect = RRect.fromRectAndRadius(
        rect,
        Radius.circular(barW * 0.5),
      );
      final color = i == 2
          ? RocTypeColors.accentTerracotta
          : (showKeycapBadge
              ? RocTypeColors.paperCanvas
                  .withValues(alpha: (i == 1 || i == 3) ? 1.0 : 0.72)
              : RocTypeColors.inkPrimary
                  .withValues(alpha: (i == 1 || i == 3) ? 0.92 : 0.55));
      canvas.drawRRect(rrect, Paint()..color = color);
    }
  }

  @override
  bool shouldRepaint(covariant _RocTypeMarkPainter oldDelegate) =>
      oldDelegate.showKeycapBadge != showKeycapBadge;
}

class TerracottaBreathingAura extends StatelessWidget {
  const TerracottaBreathingAura({
    super.key,
    required this.normalizedLevel,
    this.isActive = true,
  });

  final double normalizedLevel;
  final bool isActive;

  @override
  Widget build(BuildContext context) {
    final targetScale = isActive
        ? (0.96 + (normalizedLevel.clamp(0.0, 1.0) * 0.12))
        : 0.94;

    return IgnorePointer(
      child: AnimatedOpacity(
        opacity: isActive ? 0.35 : 0.0,
        duration: const Duration(milliseconds: 220),
        child: AnimatedScale(
          scale: targetScale,
          duration: const Duration(milliseconds: 90),
          curve: Curves.easeOut,
          child: Container(
            height: 200,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: RadialGradient(
                center: Alignment(0.0, 0.80),
                radius: 0.85,
                colors: <Color>[
                  RocTypeColors.auraTerracottaCore,
                  RocTypeColors.auraPeachEdge,
                  Color(0x00FAF8F5),
                ],
                stops: <double>[0.0, 0.50, 1.0],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class SymmetricWaveformBarStrip extends StatelessWidget {
  const SymmetricWaveformBarStrip({
    super.key,
    required this.bars,
    this.height = 44,
  });

  final List<double> bars;
  final double height;

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    return SizedBox(
      height: height,
      width: double.infinity,
      child: CustomPaint(
        painter: _SymmetricWaveformPainter(
          bars: bars,
          mutedColor: palette.inkMuted,
          peakColor: palette.isDark
              ? RocTypeColors.darkInkPrimary
              : RocTypeColors.waveformPeak,
        ),
      ),
    );
  }
}

final class _SymmetricWaveformPainter extends CustomPainter {
  const _SymmetricWaveformPainter({
    required this.bars,
    required this.mutedColor,
    required this.peakColor,
  });

  final List<double> bars;
  final Color mutedColor;
  final Color peakColor;

  @override
  void paint(Canvas canvas, Size size) {
    if (bars.isEmpty || size.width <= 0) return;

    const barWidth = 3.0;
    const barGap = 3.0;
    const step = barWidth + barGap;

    final maxFitBars = max(8, ((size.width + barGap) / step).floor());
    final count = min(bars.length, maxFitBars);
    final totalWidth = (count * barWidth) + ((count - 1) * barGap);
    final startX = (size.width - totalWidth) / 2.0;
    final centerY = size.height / 2.0;
    final startOffsetInBars = (bars.length - count) ~/ 2;

    canvas.drawLine(
      Offset(0, centerY),
      Offset(size.width, centerY),
      Paint()
        ..color = mutedColor.withValues(alpha: 0.22)
        ..strokeWidth = 1.0,
    );

    final paint = Paint()..style = PaintingStyle.fill;

    for (var i = 0; i < count; i++) {
      final level = bars[startOffsetInBars + i].clamp(0.10, 1.0);
      final barHeight = max(4.0, level * size.height);
      final x = startX + (i * step);
      final rect = RRect.fromRectAndRadius(
        Rect.fromCenter(
          center: Offset(x + (barWidth / 2.0), centerY),
          width: barWidth,
          height: barHeight,
        ),
        const Radius.circular(99),
      );
      paint.color = Color.lerp(mutedColor, peakColor, level) ?? mutedColor;
      canvas.drawRRect(rect, paint);
    }
  }

  @override
  bool shouldRepaint(covariant _SymmetricWaveformPainter oldDelegate) =>
      oldDelegate.bars != bars ||
      oldDelegate.mutedColor != mutedColor ||
      oldDelegate.peakColor != peakColor;
}

/// Floating Bottom Waveform Dock:
/// - 40-bar symmetric grey waveform
/// - Centered matte black `Speak` / `Finish` pill with terracotta dot
/// - Post-finish universal actions: `Copy Text`, `Share`, `Speak Again` (zero single-app bias!)
/// - Bottom clickable language selector (`Current language: Auto / മലയാളം / हिन्दी / English. Tap to change.`)
class FloatingEditorialWaveformDock extends StatelessWidget {
  const FloatingEditorialWaveformDock({
    super.key,
    required this.isRecording,
    required this.hasFinishedOutput,
    required this.bars,
    required this.activeTone,
    required this.activeLanguage,
    required this.onPrimaryTap,
    required this.onCopyTap,
    required this.onShareTap,
    required this.onRepolishToneTap,
    required this.onLanguageFooterTap,
  });

  final bool isRecording;
  final bool hasFinishedOutput;
  final List<double> bars;
  final RocTone activeTone;
  final RocVoiceLanguage activeLanguage;
  final VoidCallback onPrimaryTap;
  final VoidCallback onCopyTap;
  final VoidCallback onShareTap;
  final VoidCallback onRepolishToneTap;
  final VoidCallback onLanguageFooterTap;

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);

    return Padding(
      padding: const EdgeInsets.fromLTRB(16, 0, 16, 12),
      child: Container(
        padding: const EdgeInsets.fromLTRB(16, 18, 16, 14),
        decoration: BoxDecoration(
          color: palette.card,
          borderRadius: BorderRadius.circular(28),
          border: Border.all(color: palette.border, width: 0.8),
          boxShadow: const <BoxShadow>[
            BoxShadow(
              color: RocTypeColors.dockWarmShadow,
              blurRadius: 28,
              offset: Offset(0, 10),
            ),
          ],
        ),
        child: ConstrainedBox(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.sizeOf(context).height * 0.50,
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                SymmetricWaveformBarStrip(bars: bars, height: 44),
                const SizedBox(height: 14),
                if (!isRecording && hasFinishedOutput)
                  Wrap(
                    alignment: WrapAlignment.center,
                    spacing: 8,
                    runSpacing: 8,
                    children: <Widget>[
                      _MatteActionPill(
                        label: 'Copy Text',
                        icon: Icons.copy_rounded,
                        onTap: onCopyTap,
                      ),
                      _OutlineActionPill(
                        label: 'Share',
                        icon: Icons.ios_share_rounded,
                        onTap: onShareTap,
                      ),
                      _OutlineActionPill(
                        label: 'Style: ${activeTone.label}',
                        icon: Icons.auto_awesome_outlined,
                        onTap: onRepolishToneTap,
                      ),
                      _OutlineActionPill(
                        label: 'Speak Again',
                        icon: Icons.mic_none_rounded,
                        onTap: onPrimaryTap,
                      ),
                    ],
                  )
                else
                  _FinishOrSpeakPrimaryPill(
                    isRecording: isRecording,
                    onTap: onPrimaryTap,
                  ),
                const SizedBox(height: 12),
                InkWell(
                  borderRadius: BorderRadius.circular(12),
                  onTap: onLanguageFooterTap,
                  child: Padding(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 2),
                    child: Text.rich(
                      TextSpan(
                        style: RocTypeTypography.uiFooterCaption(
                          color: palette.inkMuted,
                        ),
                        children: <InlineSpan>[
                          const TextSpan(text: 'Current language '),
                          TextSpan(
                            text: activeLanguage.displayName,
                            style: RocTypeTypography.uiFooterCaption(
                              color: RocTypeColors.accentTerracotta,
                            ).copyWith(fontWeight: FontWeight.w600),
                          ),
                          const TextSpan(text: '. Tap to change.'),
                        ],
                      ),
                      textAlign: TextAlign.center,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _FinishOrSpeakPrimaryPill extends StatelessWidget {
  const _FinishOrSpeakPrimaryPill({
    required this.isRecording,
    required this.onTap,
  });

  final bool isRecording;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);

    return Material(
      color: palette.ctaFill,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minWidth: 118, minHeight: 44),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 10),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    shape: BoxShape.circle,
                    border: Border.all(
                      color:
                          RocTypeColors.accentTerracotta.withValues(alpha: 0.55),
                      width: 1.5,
                    ),
                  ),
                  alignment: Alignment.center,
                  child: Container(
                    width: 8,
                    height: 8,
                    decoration: const BoxDecoration(
                      shape: BoxShape.circle,
                      color: RocTypeColors.accentTerracotta,
                    ),
                  ),
                ),
                const SizedBox(width: 9),
                Flexible(
                  child: Text(
                    isRecording ? 'Finish' : 'Speak',
                    style: RocTypeTypography.uiPillCta(color: palette.ctaText),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _MatteActionPill extends StatelessWidget {
  const _MatteActionPill({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    return Material(
      color: palette.ctaFill,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 42),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 9),
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                Icon(icon, size: 16, color: palette.ctaText),
                const SizedBox(width: 7),
                Flexible(
                  child: Text(
                    label,
                    style: RocTypeTypography.uiPillCta(
                      color: palette.ctaText,
                    ).copyWith(fontSize: 13.5),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OutlineActionPill extends StatelessWidget {
  const _OutlineActionPill({
    required this.label,
    required this.icon,
    required this.onTap,
  });

  final String label;
  final IconData icon;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    return Material(
      color: palette.subtle,
      borderRadius: BorderRadius.circular(999),
      child: InkWell(
        borderRadius: BorderRadius.circular(999),
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 42),
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 9),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(999),
            border: Border.all(color: palette.border, width: 0.8),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(icon, size: 15, color: palette.inkPrimary),
              const SizedBox(width: 6),
              Flexible(
                child: Text(
                  label,
                  style: RocTypeTypography.uiCardTitle(
                    color: palette.inkPrimary,
                  ).copyWith(fontSize: 13.0),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
