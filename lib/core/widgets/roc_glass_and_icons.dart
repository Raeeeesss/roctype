import 'dart:math';
import 'dart:ui';

import 'package:material_ui/material_ui.dart';
import 'package:roc_type/core/theme/roc_type_colors.dart';

/// Complete **Apple-HIG Optical Precision Custom Vector Icon Catalog** crafted
/// specifically for **RocType** (`1.65pt` balanced stroke weight, continuous
/// rounded geometry, zero stock Material icons, zero rose/pink glow).
enum RocVectorIconKind {
  // 5 Custom Bottom Navigation Tab Icons
  tabVoiceMic,
  tabTemplatesCompose,
  tabKeyboardGrid,
  tabDictionaryBook,
  tabAccountProfile,

  // Action & Toolbar Apple-Style Icons
  actionCopy,
  actionAnalyze,
  actionShare,
  actionEdit,
  actionRawLines,
  actionTrash,
  actionMail,
  actionBell,

  // 6 Enhance Styles
  naturalWave,
  smartSpark,
  proBriefcase,
  friendlyHeart,
  conciseTrim,
  expandUnfold,

  // 12 AI Templates & Categories
  leaveCalendar,
  followUpArrow,
  meetingClock,
  jobIntroBadge,
  thankYouBloom,
  apologyShield,
  standupChecklist,
  proposalDoc,
  politeDecline,
  warmGreetingSun,
  polishedChatBubble,
  linkedinFrame,

  // Engines & Core Features
  neuralCore,
  noiseShield,
  dialectGlobe,
  translateBridge,
  keyboardDeck,
  dictionaryVault,
}

/// Clean Editorial Paper Canvas Wrapper (`RocAmbientCloudBackdrop`).
/// Keeps the background 100% pure, crisp `#FAF8F5` Warm Cream Paper (or `#161514`
/// Dark Obsidian) with **ZERO** unwanted rose/pink background glow or color spread.
class RocAmbientCloudBackdrop extends StatelessWidget {
  const RocAmbientCloudBackdrop({
    super.key,
    required this.child,
    this.intensity = 1.0,
  });

  final Widget child;
  final double intensity;

  @override
  Widget build(BuildContext context) {
    return child;
  }
}

/// **Clean Apple-Style Frosted Glass Container (`RocGlassContainer`)**
///
/// Uses pure neutral alabaster / obsidian frosted glass (`BackdropFilter` blur),
/// a crisp `1.0 px` neutral hairline border, and an ultra-subtle neutral shadow —
/// with **ZERO** rose/pink tint wash or colored glow spread.
class RocGlassContainer extends StatelessWidget {
  const RocGlassContainer({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.borderRadius = 20,
    this.blurSigma = 14.0,
    this.highlighted = false,
    this.tintColor,
    this.onTap,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final double borderRadius;
  final double blurSigma;
  final bool highlighted;
  final Color? tintColor;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final radius = BorderRadius.circular(borderRadius);

    final surfaceColor = palette.card.withValues(
      alpha: palette.isDark ? 0.90 : 0.94,
    );

    final borderCol = highlighted
        ? palette.inkPrimary.withValues(alpha: palette.isDark ? 0.45 : 0.32)
        : palette.border;

    final decoratedCard = Container(
      padding: padding,
      decoration: BoxDecoration(
        color: surfaceColor,
        borderRadius: radius,
        border: Border.all(
          color: borderCol,
          width: highlighted ? 1.3 : 0.9,
        ),
        boxShadow: const <BoxShadow>[
          BoxShadow(
            color: Color(0x09000000),
            blurRadius: 14,
            offset: Offset(0, 4),
          ),
        ],
      ),
      child: Material(
        type: MaterialType.transparency,
        child: child,
      ),
    );

    final isHeadlessTest =
        WidgetsBinding.instance.runtimeType.toString().contains('Test');

    Widget surface = ClipRRect(
      borderRadius: radius,
      child: isHeadlessTest
          ? decoratedCard
          : BackdropFilter(
              filter: ImageFilter.blur(sigmaX: blurSigma, sigmaY: blurSigma),
              child: decoratedCard,
            ),
    );

    if (onTap != null) {
      surface = GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: surface,
      );
    }
    return surface;
  }
}

/// **Line-by-Line Animated RocType Emblem (`RocAnimatedSplashMark`)**
/// Kept clean on pure cream paper with zero background rose halo.
class RocAnimatedSplashMark extends StatelessWidget {
  const RocAnimatedSplashMark({
    super.key,
    required this.progress,
    this.size = 84,
  });

  final double progress;
  final double size;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _AnimatedSplashMarkPainter(progress: progress.clamp(0.0, 1.0)),
      ),
    );
  }
}

final class _AnimatedSplashMarkPainter extends CustomPainter {
  const _AnimatedSplashMarkPainter({required this.progress});

  final double progress;

  @override
  void paint(Canvas canvas, Size size) {
    final s = min(size.width, size.height);
    final badgeProgress = Curves.easeOutCubic.transform(
      (progress / 0.28).clamp(0.0, 1.0),
    );

    canvas.save();
    final scale = 0.86 + (0.14 * badgeProgress);
    canvas.translate(s * 0.5, s * 0.5);
    canvas.scale(scale);
    canvas.translate(-s * 0.5, -s * 0.5);

    final badgeRect = Rect.fromLTWH(0, 0, s, s);
    final badgeRRect = RRect.fromRectAndRadius(
      badgeRect,
      Radius.circular(s * 0.25),
    );
    canvas.drawRRect(
      badgeRRect,
      Paint()
        ..color = RocTypeColors.ctaMatteBlack.withValues(alpha: badgeProgress),
    );

    final barW = s * 0.096;
    final spacing = s * 0.155;
    const targetHeights = <double>[0.22, 0.43, 0.64, 0.43, 0.22];
    final cy = s * 0.5;

    for (var i = 0; i < 5; i++) {
      final barStart = 0.16 + (i * 0.125);
      final barRaw = ((progress - barStart) / 0.26).clamp(0.0, 1.0);
      if (barRaw <= 0.0) continue;

      final barCurve = Curves.easeOutBack.transform(barRaw).clamp(0.0, 1.12);
      final cx = (s * 0.5) + (i - 2) * spacing;
      final h = max(barW, s * targetHeights[i] * barCurve);
      final rect = Rect.fromCenter(
        center: Offset(cx, cy),
        width: barW,
        height: h,
      );
      final rrect = RRect.fromRectAndRadius(
        rect,
        Radius.circular(barW * 0.5),
      );

      if (i == 2) {
        canvas.drawRRect(
          rrect,
          Paint()..color = RocTypeColors.accentTerracotta,
        );
      } else {
        final alpha = ((i == 1 || i == 3) ? 1.0 : 0.76) * barRaw;
        canvas.drawRRect(
          rrect,
          Paint()..color = RocTypeColors.paperCanvas.withValues(alpha: alpha),
        );
      }
    }

    canvas.restore();
  }

  @override
  bool shouldRepaint(covariant _AnimatedSplashMarkPainter oldDelegate) =>
      oldDelegate.progress != progress;
}

/// **Clean Apple-HIG Monochrome Squircle Icon Badge (`RocVectorIconBadge`)**
///
/// Renders a crisp Apple-standard geometric vector icon inside a neutral stone
/// squircle (or matte-black active squircle) — zero rose/pink background wash!
class RocVectorIconBadge extends StatelessWidget {
  const RocVectorIconBadge({
    super.key,
    required this.kind,
    this.size = 34,
    this.active = false,
    this.accentColor,
  });

  final RocVectorIconKind kind;
  final double size;
  final bool active;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final fillCol = active
        ? (accentColor ?? palette.ctaFill)
        : palette.subtle;
    final fgCol = active
        ? (accentColor != null ? Colors.white : palette.ctaText)
        : (accentColor ?? palette.inkPrimary);

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: fillCol,
        borderRadius: BorderRadius.circular(size * 0.30),
        border: Border.all(
          color: active ? fillCol : palette.border,
          width: 0.85,
        ),
      ),
      child: Center(
        child: RocCustomVectorIcon(
          kind: kind,
          size: size * 0.52,
          color: fgCol,
          filled: active,
        ),
      ),
    );
  }
}

/// Pure `CustomPainter` Apple-HIG vector icon renderer for [RocVectorIconKind].
class RocCustomVectorIcon extends StatelessWidget {
  const RocCustomVectorIcon({
    super.key,
    required this.kind,
    required this.color,
    this.size = 18,
    this.filled = false,
  });

  final RocVectorIconKind kind;
  final Color color;
  final double size;
  final bool filled;

  @override
  Widget build(BuildContext context) {
    return SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _RocCustomVectorIconPainter(
          kind: kind,
          color: color,
          filled: filled,
        ),
      ),
    );
  }
}

final class _RocCustomVectorIconPainter extends CustomPainter {
  const _RocCustomVectorIconPainter({
    required this.kind,
    required this.color,
    required this.filled,
  });

  final RocVectorIconKind kind;
  final Color color;
  final bool filled;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final stroke = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = max(1.45, w * 0.092)
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final fill = Paint()
      ..color = color
      ..style = PaintingStyle.fill;

    switch (kind) {
      // --- 5 Custom Apple-HIG Bottom Navigation Tab Icons ---
      case RocVectorIconKind.tabVoiceMic:
        final capRect = RRect.fromRectAndRadius(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.34),
            width: w * 0.34,
            height: h * 0.48,
          ),
          Radius.circular(w * 0.17),
        );
        canvas.drawRRect(capRect, filled ? fill : stroke);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.40),
            width: w * 0.62,
            height: h * 0.56,
          ),
          0,
          pi,
          false,
          stroke,
        );
        canvas.drawLine(Offset(w * 0.50, h * 0.68), Offset(w * 0.50, h * 0.86), stroke);
        canvas.drawLine(Offset(w * 0.34, h * 0.86), Offset(w * 0.66, h * 0.86), stroke);

      case RocVectorIconKind.tabTemplatesCompose:
        // Custom Apple Compose Sheet + Precision Pen Nib (NO generic sparkles!)
        final sheet = Path()
          ..moveTo(w * 0.62, h * 0.14)
          ..lineTo(w * 0.24, h * 0.14)
          ..quadraticBezierTo(w * 0.14, h * 0.14, w * 0.14, h * 0.24)
          ..lineTo(w * 0.14, h * 0.76)
          ..quadraticBezierTo(w * 0.14, h * 0.86, w * 0.24, h * 0.86)
          ..lineTo(w * 0.76, h * 0.86)
          ..quadraticBezierTo(w * 0.86, h * 0.86, w * 0.86, h * 0.76)
          ..lineTo(w * 0.86, h * 0.44);
        canvas.drawPath(sheet, stroke);
        // Editorial lines inside compose sheet
        canvas.drawLine(Offset(w * 0.28, h * 0.36), Offset(w * 0.52, h * 0.36), stroke);
        canvas.drawLine(Offset(w * 0.28, h * 0.54), Offset(w * 0.46, h * 0.54), stroke);
        // Precision Apple diagonal pen nib writing onto the card
        final pen = Path()
          ..moveTo(w * 0.78, h * 0.12)
          ..lineTo(w * 0.90, h * 0.24)
          ..lineTo(w * 0.56, h * 0.58)
          ..lineTo(w * 0.42, h * 0.60)
          ..lineTo(w * 0.44, h * 0.46)
          ..close();
        canvas.drawPath(pen, filled ? fill : stroke);

      case RocVectorIconKind.tabKeyboardGrid:
        final kbRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.10, h * 0.22, w * 0.80, h * 0.56),
          Radius.circular(w * 0.14),
        );
        canvas.drawRRect(kbRect, stroke);
        final dotR = w * (filled ? 0.052 : 0.044);
        for (var c = 0; c < 4; c++) {
          final x = w * (0.26 + c * 0.16);
          canvas.drawCircle(Offset(x, h * 0.39), dotR, fill);
        }
        for (var c = 0; c < 3; c++) {
          final x = w * (0.34 + c * 0.16);
          canvas.drawCircle(Offset(x, h * 0.52), dotR, fill);
        }
        canvas.drawLine(Offset(w * 0.32, h * 0.66), Offset(w * 0.68, h * 0.66), stroke);

      case RocVectorIconKind.tabDictionaryBook:
        final bookRect = RRect.fromRectAndRadius(
          Rect.fromLTWH(w * 0.18, h * 0.14, w * 0.64, h * 0.72),
          Radius.circular(w * 0.11),
        );
        canvas.drawRRect(bookRect, stroke);
        canvas.drawLine(Offset(w * 0.33, h * 0.15), Offset(w * 0.33, h * 0.85), stroke);
        // Apple bookmark ribbon hanging from top edge
        final ribbon = Path()
          ..moveTo(w * 0.52, h * 0.15)
          ..lineTo(w * 0.52, h * 0.44)
          ..lineTo(w * 0.60, h * 0.37)
          ..lineTo(w * 0.68, h * 0.44)
          ..lineTo(w * 0.68, h * 0.15);
        canvas.drawPath(ribbon, filled ? fill : stroke);

      case RocVectorIconKind.tabAccountProfile:
        canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.40, stroke);
        canvas.drawCircle(
          Offset(w * 0.50, h * 0.38),
          w * 0.14,
          filled ? fill : stroke,
        );
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.78),
            width: w * 0.52,
            height: h * 0.38,
          ),
          pi * 1.10,
          pi * 0.80,
          false,
          stroke,
        );

      // --- Action & Toolbar Apple-HIG Vector Icons ---
      case RocVectorIconKind.actionCopy:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.30, h * 0.28, w * 0.54, h * 0.56),
            Radius.circular(w * 0.11),
          ),
          stroke,
        );
        final backCard = Path()
          ..moveTo(w * 0.28, h * 0.70)
          ..lineTo(w * 0.22, h * 0.70)
          ..quadraticBezierTo(w * 0.14, h * 0.70, w * 0.14, h * 0.62)
          ..lineTo(w * 0.14, h * 0.24)
          ..quadraticBezierTo(w * 0.14, h * 0.16, w * 0.22, h * 0.16)
          ..lineTo(w * 0.62, h * 0.16)
          ..quadraticBezierTo(w * 0.70, h * 0.16, w * 0.70, h * 0.24);
        canvas.drawPath(backCard, stroke);

      case RocVectorIconKind.actionAnalyze:
        canvas.drawLine(Offset(w * 0.24, h * 0.78), Offset(w * 0.24, h * 0.52), stroke);
        canvas.drawLine(Offset(w * 0.50, h * 0.78), Offset(w * 0.50, h * 0.24), stroke);
        canvas.drawLine(Offset(w * 0.76, h * 0.78), Offset(w * 0.76, h * 0.38), stroke);

      case RocVectorIconKind.actionShare:
        // Classic Apple iOS square.and.arrow.up
        canvas.drawLine(Offset(w * 0.50, h * 0.60), Offset(w * 0.50, h * 0.14), stroke);
        final upHead = Path()
          ..moveTo(w * 0.34, h * 0.28)
          ..lineTo(w * 0.50, h * 0.13)
          ..lineTo(w * 0.66, h * 0.28);
        canvas.drawPath(upHead, stroke);
        final tray = Path()
          ..moveTo(w * 0.30, h * 0.42)
          ..lineTo(w * 0.22, h * 0.42)
          ..quadraticBezierTo(w * 0.16, h * 0.42, w * 0.16, h * 0.50)
          ..lineTo(w * 0.16, h * 0.78)
          ..quadraticBezierTo(w * 0.16, h * 0.86, w * 0.24, h * 0.86)
          ..lineTo(w * 0.76, h * 0.86)
          ..quadraticBezierTo(w * 0.84, h * 0.86, w * 0.84, h * 0.78)
          ..lineTo(w * 0.84, h * 0.50)
          ..quadraticBezierTo(w * 0.84, h * 0.42, w * 0.78, h * 0.42)
          ..lineTo(w * 0.70, h * 0.42);
        canvas.drawPath(tray, stroke);

      case RocVectorIconKind.actionEdit:
        final pencil = Path()
          ..moveTo(w * 0.72, h * 0.16)
          ..lineTo(w * 0.84, h * 0.28)
          ..lineTo(w * 0.34, h * 0.78)
          ..lineTo(w * 0.18, h * 0.82)
          ..lineTo(w * 0.22, h * 0.66)
          ..close();
        canvas.drawPath(pencil, stroke);

      case RocVectorIconKind.actionRawLines:
        canvas.drawLine(Offset(w * 0.18, h * 0.28), Offset(w * 0.82, h * 0.28), stroke);
        canvas.drawLine(Offset(w * 0.18, h * 0.50), Offset(w * 0.82, h * 0.50), stroke);
        canvas.drawLine(Offset(w * 0.18, h * 0.72), Offset(w * 0.56, h * 0.72), stroke);

      case RocVectorIconKind.actionTrash:
        canvas.drawLine(Offset(w * 0.20, h * 0.26), Offset(w * 0.80, h * 0.26), stroke);
        canvas.drawLine(Offset(w * 0.40, h * 0.18), Offset(w * 0.60, h * 0.18), stroke);
        final bin = Path()
          ..moveTo(w * 0.26, h * 0.28)
          ..lineTo(w * 0.30, h * 0.80)
          ..quadraticBezierTo(w * 0.31, h * 0.86, w * 0.38, h * 0.86)
          ..lineTo(w * 0.62, h * 0.86)
          ..quadraticBezierTo(w * 0.69, h * 0.86, w * 0.70, h * 0.80)
          ..lineTo(w * 0.74, h * 0.28);
        canvas.drawPath(bin, stroke);
        canvas.drawLine(Offset(w * 0.43, h * 0.42), Offset(w * 0.44, h * 0.70), stroke);
        canvas.drawLine(Offset(w * 0.57, h * 0.42), Offset(w * 0.56, h * 0.70), stroke);

      case RocVectorIconKind.actionMail:
      case RocVectorIconKind.followUpArrow:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.12, h * 0.22, w * 0.76, h * 0.56),
            Radius.circular(w * 0.12),
          ),
          stroke,
        );
        final flap = Path()
          ..moveTo(w * 0.16, h * 0.28)
          ..lineTo(w * 0.50, h * 0.54)
          ..lineTo(w * 0.84, h * 0.28);
        canvas.drawPath(flap, stroke);

      case RocVectorIconKind.actionBell:
        final bell = Path()
          ..moveTo(w * 0.22, h * 0.68)
          ..quadraticBezierTo(w * 0.26, h * 0.60, w * 0.26, h * 0.44)
          ..arcToPoint(
            Offset(w * 0.74, h * 0.44),
            radius: Radius.circular(w * 0.24),
          )
          ..quadraticBezierTo(w * 0.74, h * 0.60, w * 0.78, h * 0.68)
          ..close();
        canvas.drawPath(bell, stroke);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.72),
            width: w * 0.20,
            height: h * 0.18,
          ),
          0,
          pi,
          false,
          stroke,
        );

      // --- 6 Enhance Styles & 12 Template Vector Icons ---
      case RocVectorIconKind.naturalWave:
        canvas.drawLine(Offset(w * 0.22, h * 0.36), Offset(w * 0.22, h * 0.64), stroke);
        canvas.drawLine(Offset(w * 0.50, h * 0.16), Offset(w * 0.50, h * 0.84), stroke);
        canvas.drawLine(Offset(w * 0.78, h * 0.32), Offset(w * 0.78, h * 0.68), stroke);

      case RocVectorIconKind.smartSpark:
        // Apple-style precision slider / tuning wand (clean geometric, not generic sparkles)
        canvas.drawLine(Offset(w * 0.16, h * 0.32), Offset(w * 0.84, h * 0.32), stroke);
        canvas.drawCircle(Offset(w * 0.62, h * 0.32), w * 0.11, fill);
        canvas.drawLine(Offset(w * 0.16, h * 0.68), Offset(w * 0.84, h * 0.68), stroke);
        canvas.drawCircle(Offset(w * 0.36, h * 0.68), w * 0.11, fill);

      case RocVectorIconKind.proBriefcase:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.14, h * 0.32, w * 0.72, h * 0.52),
            Radius.circular(w * 0.14),
          ),
          stroke,
        );
        final handle = Path()
          ..moveTo(w * 0.36, h * 0.32)
          ..lineTo(w * 0.36, h * 0.20)
          ..lineTo(w * 0.64, h * 0.20)
          ..lineTo(w * 0.64, h * 0.32);
        canvas.drawPath(handle, stroke);
        canvas.drawLine(Offset(w * 0.16, h * 0.55), Offset(w * 0.84, h * 0.55), stroke);

      case RocVectorIconKind.friendlyHeart:
        canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.37, stroke);
        canvas.drawCircle(Offset(w * 0.38, h * 0.41), w * 0.045, fill);
        canvas.drawCircle(Offset(w * 0.62, h * 0.41), w * 0.045, fill);
        canvas.drawArc(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.52),
            width: w * 0.34,
            height: h * 0.26,
          ),
          pi * 0.12,
          pi * 0.76,
          false,
          stroke,
        );

      case RocVectorIconKind.conciseTrim:
        canvas.drawLine(Offset(w * 0.18, h * 0.26), Offset(w * 0.82, h * 0.26), stroke);
        canvas.drawLine(Offset(w * 0.28, h * 0.50), Offset(w * 0.72, h * 0.50), stroke);
        canvas.drawLine(Offset(w * 0.38, h * 0.74), Offset(w * 0.62, h * 0.74), stroke);

      case RocVectorIconKind.expandUnfold:
        canvas.drawLine(Offset(w * 0.22, h * 0.78), Offset(w * 0.78, h * 0.22), stroke);
        final topArrow = Path()
          ..moveTo(w * 0.54, h * 0.22)
          ..lineTo(w * 0.78, h * 0.22)
          ..lineTo(w * 0.78, h * 0.46);
        final botArrow = Path()
          ..moveTo(w * 0.46, h * 0.78)
          ..lineTo(w * 0.22, h * 0.78)
          ..lineTo(w * 0.22, h * 0.54);
        canvas.drawPath(topArrow, stroke);
        canvas.drawPath(botArrow, stroke);

      case RocVectorIconKind.leaveCalendar:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.14, h * 0.24, w * 0.72, h * 0.62),
            Radius.circular(w * 0.14),
          ),
          stroke,
        );
        canvas.drawLine(Offset(w * 0.32, h * 0.14), Offset(w * 0.32, h * 0.30), stroke);
        canvas.drawLine(Offset(w * 0.68, h * 0.14), Offset(w * 0.68, h * 0.30), stroke);
        canvas.drawLine(Offset(w * 0.16, h * 0.42), Offset(w * 0.84, h * 0.42), stroke);
        canvas.drawCircle(Offset(w * 0.50, h * 0.63), w * 0.085, fill);

      case RocVectorIconKind.meetingClock:
        canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.37, stroke);
        final hands = Path()
          ..moveTo(w * 0.50, h * 0.28)
          ..lineTo(w * 0.50, h * 0.50)
          ..lineTo(w * 0.66, h * 0.60);
        canvas.drawPath(hands, stroke);

      case RocVectorIconKind.jobIntroBadge:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.14, h * 0.20, w * 0.72, h * 0.60),
            Radius.circular(w * 0.14),
          ),
          stroke,
        );
        canvas.drawCircle(Offset(w * 0.36, h * 0.46), w * 0.09, stroke);
        canvas.drawLine(Offset(w * 0.54, h * 0.42), Offset(w * 0.74, h * 0.42), stroke);
        canvas.drawLine(Offset(w * 0.54, h * 0.58), Offset(w * 0.70, h * 0.58), stroke);

      case RocVectorIconKind.thankYouBloom:
        // Apple check-seal ribbon badge
        canvas.drawCircle(Offset(w * 0.50, h * 0.44), w * 0.28, stroke);
        final check = Path()
          ..moveTo(w * 0.38, h * 0.44)
          ..lineTo(w * 0.47, h * 0.53)
          ..lineTo(w * 0.63, h * 0.36);
        canvas.drawPath(check, stroke);
        canvas.drawLine(Offset(w * 0.38, h * 0.68), Offset(w * 0.32, h * 0.86), stroke);
        canvas.drawLine(Offset(w * 0.62, h * 0.68), Offset(w * 0.68, h * 0.86), stroke);

      case RocVectorIconKind.apologyShield:
      case RocVectorIconKind.noiseShield:
        final shield = Path()
          ..moveTo(w * 0.50, h * 0.14)
          ..lineTo(w * 0.82, h * 0.26)
          ..quadraticBezierTo(w * 0.82, h * 0.66, w * 0.50, h * 0.86)
          ..quadraticBezierTo(w * 0.18, h * 0.66, w * 0.18, h * 0.26)
          ..close();
        canvas.drawPath(shield, stroke);
        final check = Path()
          ..moveTo(w * 0.36, h * 0.50)
          ..lineTo(w * 0.46, h * 0.60)
          ..lineTo(w * 0.66, h * 0.40);
        canvas.drawPath(check, stroke);

      case RocVectorIconKind.standupChecklist:
        for (var row = 0; row < 3; row++) {
          final y = h * (0.28 + row * 0.22);
          canvas.drawCircle(Offset(w * 0.24, y), w * 0.055, fill);
          canvas.drawLine(Offset(w * 0.38, y), Offset(w * 0.80, y), stroke);
        }

      case RocVectorIconKind.proposalDoc:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.20, h * 0.14, w * 0.60, h * 0.72),
            Radius.circular(w * 0.12),
          ),
          stroke,
        );
        canvas.drawLine(Offset(w * 0.34, h * 0.36), Offset(w * 0.66, h * 0.36), stroke);
        canvas.drawLine(Offset(w * 0.34, h * 0.52), Offset(w * 0.66, h * 0.52), stroke);
        canvas.drawLine(Offset(w * 0.34, h * 0.68), Offset(w * 0.54, h * 0.68), stroke);

      case RocVectorIconKind.politeDecline:
        canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.36, stroke);
        canvas.drawLine(Offset(w * 0.34, h * 0.50), Offset(w * 0.66, h * 0.50), stroke);

      case RocVectorIconKind.warmGreetingSun:
        canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.20, stroke);
        for (var i = 0; i < 8; i++) {
          final a = i * (pi / 4);
          canvas.drawLine(
            Offset(w * 0.50 + cos(a) * w * 0.30, h * 0.50 + sin(a) * h * 0.30),
            Offset(w * 0.50 + cos(a) * w * 0.39, h * 0.50 + sin(a) * h * 0.39),
            stroke,
          );
        }

      case RocVectorIconKind.polishedChatBubble:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.14, h * 0.18, w * 0.72, h * 0.52),
            Radius.circular(w * 0.18),
          ),
          stroke,
        );
        final tail = Path()
          ..moveTo(w * 0.28, h * 0.70)
          ..lineTo(w * 0.22, h * 0.84)
          ..lineTo(w * 0.42, h * 0.70);
        canvas.drawPath(tail, stroke);
        canvas.drawLine(Offset(w * 0.32, h * 0.39), Offset(w * 0.68, h * 0.39), stroke);
        canvas.drawLine(Offset(w * 0.32, h * 0.52), Offset(w * 0.54, h * 0.52), stroke);

      case RocVectorIconKind.linkedinFrame:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.16, h * 0.16, w * 0.68, h * 0.68),
            Radius.circular(w * 0.16),
          ),
          stroke,
        );
        canvas.drawCircle(Offset(w * 0.34, h * 0.35), w * 0.055, fill);
        canvas.drawLine(Offset(w * 0.34, h * 0.48), Offset(w * 0.34, h * 0.68), stroke);
        final arch = Path()
          ..moveTo(w * 0.50, h * 0.68)
          ..lineTo(w * 0.50, h * 0.52)
          ..quadraticBezierTo(w * 0.59, h * 0.42, w * 0.68, h * 0.52)
          ..lineTo(w * 0.68, h * 0.68);
        canvas.drawPath(arch, stroke);

      case RocVectorIconKind.neuralCore:
        // Apple CPU / Neural Engine chip geometry
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.24, h * 0.24, w * 0.52, h * 0.52),
            Radius.circular(w * 0.12),
          ),
          stroke,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.38, h * 0.38, w * 0.24, h * 0.24),
            Radius.circular(w * 0.05),
          ),
          filled ? fill : stroke,
        );
        for (final pos in const <double>[0.38, 0.62]) {
          canvas.drawLine(Offset(w * pos, h * 0.12), Offset(w * pos, h * 0.24), stroke);
          canvas.drawLine(Offset(w * pos, h * 0.76), Offset(w * pos, h * 0.88), stroke);
          canvas.drawLine(Offset(w * 0.12, h * pos), Offset(w * 0.24, h * pos), stroke);
          canvas.drawLine(Offset(w * 0.76, h * pos), Offset(w * 0.88, h * pos), stroke);
        }

      case RocVectorIconKind.dialectGlobe:
        canvas.drawCircle(Offset(w * 0.50, h * 0.50), w * 0.37, stroke);
        canvas.drawOval(
          Rect.fromCenter(
            center: Offset(w * 0.50, h * 0.50),
            width: w * 0.36,
            height: h * 0.74,
          ),
          stroke,
        );
        canvas.drawLine(Offset(w * 0.15, h * 0.50), Offset(w * 0.85, h * 0.50), stroke);

      case RocVectorIconKind.translateBridge:
        canvas.drawLine(Offset(w * 0.20, h * 0.36), Offset(w * 0.78, h * 0.36), stroke);
        final rHead = Path()
          ..moveTo(w * 0.64, h * 0.22)
          ..lineTo(w * 0.80, h * 0.36)
          ..lineTo(w * 0.64, h * 0.50);
        canvas.drawPath(rHead, stroke);
        canvas.drawLine(Offset(w * 0.80, h * 0.66), Offset(w * 0.22, h * 0.66), stroke);
        final lHead = Path()
          ..moveTo(w * 0.36, h * 0.52)
          ..lineTo(w * 0.20, h * 0.66)
          ..lineTo(w * 0.36, h * 0.80);
        canvas.drawPath(lHead, stroke);

      case RocVectorIconKind.keyboardDeck:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.12, h * 0.24, w * 0.76, h * 0.52),
            Radius.circular(w * 0.12),
          ),
          stroke,
        );
        for (var col = 0; col < 3; col++) {
          final x = w * (0.30 + col * 0.20);
          canvas.drawCircle(Offset(x, h * 0.42), w * 0.045, fill);
        }
        canvas.drawLine(Offset(w * 0.32, h * 0.60), Offset(w * 0.68, h * 0.60), stroke);

      case RocVectorIconKind.dictionaryVault:
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromLTWH(w * 0.20, h * 0.16, w * 0.60, h * 0.68),
            Radius.circular(w * 0.10),
          ),
          stroke,
        );
        canvas.drawLine(Offset(w * 0.34, h * 0.18), Offset(w * 0.34, h * 0.82), stroke);
        canvas.drawLine(Offset(w * 0.48, h * 0.40), Offset(w * 0.68, h * 0.40), stroke);
    }
  }

  @override
  bool shouldRepaint(covariant _RocCustomVectorIconPainter oldDelegate) =>
      oldDelegate.kind != kind ||
      oldDelegate.color != color ||
      oldDelegate.filled != filled;
}

RocVectorIconKind rocIconForEnhanceLabel(String label) {
  switch (label.toLowerCase()) {
    case 'natural':
      return RocVectorIconKind.naturalWave;
    case 'smart ai':
      return RocVectorIconKind.smartSpark;
    case 'professional':
      return RocVectorIconKind.proBriefcase;
    case 'friendly':
      return RocVectorIconKind.friendlyHeart;
    case 'concise':
      return RocVectorIconKind.conciseTrim;
    case 'expand':
      return RocVectorIconKind.expandUnfold;
    default:
      return RocVectorIconKind.tabTemplatesCompose;
  }
}

RocVectorIconKind rocIconForTemplateId(String id) {
  switch (id) {
    case 'email_leave':
      return RocVectorIconKind.leaveCalendar;
    case 'email_followup':
      return RocVectorIconKind.followUpArrow;
    case 'email_meeting':
      return RocVectorIconKind.meetingClock;
    case 'email_job':
      return RocVectorIconKind.jobIntroBadge;
    case 'email_thankyou':
      return RocVectorIconKind.thankYouBloom;
    case 'email_apology':
      return RocVectorIconKind.apologyShield;
    case 'work_standup':
      return RocVectorIconKind.standupChecklist;
    case 'work_proposal':
      return RocVectorIconKind.proposalDoc;
    case 'work_decline':
      return RocVectorIconKind.politeDecline;
    case 'msg_greeting':
      return RocVectorIconKind.warmGreetingSun;
    case 'msg_quick_reply':
      return RocVectorIconKind.polishedChatBubble;
    case 'social_linkedin':
      return RocVectorIconKind.linkedinFrame;
    default:
      return RocVectorIconKind.tabTemplatesCompose;
  }
}

RocVectorIconKind rocIconForCategoryLabel(String label) {
  final lower = label.toLowerCase();
  if (lower.contains('email')) return RocVectorIconKind.followUpArrow;
  if (lower.contains('work')) return RocVectorIconKind.proBriefcase;
  if (lower.contains('message')) return RocVectorIconKind.polishedChatBubble;
  if (lower.contains('social')) return RocVectorIconKind.linkedinFrame;
  return RocVectorIconKind.tabTemplatesCompose;
}

/// **Clean Apple-HIG Style Pill (`RocStyleGlassChip`)**
///
/// Crisp white surface with `1.0px` neutral border when unselected, solid Matte
/// Black `#141413` when selected — **ZERO** rose/pink glow or colored smudge!
class RocStyleGlassChip extends StatelessWidget {
  const RocStyleGlassChip({
    super.key,
    required this.label,
    required this.iconKind,
    required this.selected,
    required this.onTap,
    this.useTerracottaSelection = false,
  });

  final String label;
  final RocVectorIconKind iconKind;
  final bool selected;
  final VoidCallback onTap;
  final bool useTerracottaSelection;

  @override
  Widget build(BuildContext context) {
    final palette = RocEditorialPalette.of(context);
    final bg = selected ? palette.ctaFill : palette.card;
    final fg = selected ? palette.ctaText : palette.inkPrimary;
    final iconColor = selected ? palette.ctaText : palette.inkSecondary;

    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 150),
        curve: Curves.easeOutCubic,
        padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 7.5),
        decoration: BoxDecoration(
          color: bg,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? palette.ctaFill : palette.border,
            width: 0.95,
          ),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: <Widget>[
            RocCustomVectorIcon(
              kind: iconKind,
              size: 13.5,
              color: iconColor,
              filled: selected,
            ),
            const SizedBox(width: 5.5),
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontFamily: 'Inter',
                  fontSize: 11.5,
                  fontWeight: FontWeight.w600,
                  color: fg,
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
