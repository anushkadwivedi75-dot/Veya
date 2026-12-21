import 'dart:math' as math;
import 'package:flutter/material.dart';
import '../theme/app_colors.dart';

/// Minimal geometric brand emblem for VEYA — two overlapping soft petals
/// forming a quiet drop/vessel silhouette symbolizing clarity and balance.
class VeyaLogoMark extends StatelessWidget {
  const VeyaLogoMark({
    super.key,
    this.size = 40,
    this.showWordmark = false,
    this.wordmarkColor,
  });

  final double size;
  final bool showWordmark;
  final Color? wordmarkColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final mark = SizedBox(
      width: size,
      height: size,
      child: CustomPaint(
        painter: _VeyaLogoPainter(
          primary: isDark ? AppColors.darkPrimary : AppColors.primary,
          secondary: isDark ? AppColors.darkSecondary : AppColors.secondary,
          accent: isDark ? AppColors.darkSage : AppColors.sage,
        ),
      ),
    );

    if (!showWordmark) return mark;
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        mark,
        SizedBox(width: size * 0.28),
        Text(
          'VEYA',
          style: Theme.of(context).textTheme.titleLarge?.copyWith(
                letterSpacing: 3.2,
                fontWeight: FontWeight.w700,
                color: wordmarkColor ?? AppColors.textMain(context),
                fontSize: size * 0.52,
              ),
        ),
      ],
    );
  }
}

class _VeyaLogoPainter extends CustomPainter {
  const _VeyaLogoPainter({
    required this.primary,
    required this.secondary,
    required this.accent,
  });

  final Color primary;
  final Color secondary;
  final Color accent;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final bgPaint = Paint()
      ..shader = LinearGradient(
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
        colors: [primary.withValues(alpha: 0.22), secondary.withValues(alpha: 0.14)],
      ).createShader(Rect.fromLTWH(0, 0, w, h));

    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(0, 0, w, h),
        Radius.circular(w * 0.3),
      ),
      bgPaint,
    );

    // Subtle left petal / V-wing
    final leftPath = Path()
      ..moveTo(w * 0.24, h * 0.28)
      ..quadraticBezierTo(w * 0.26, h * 0.62, w * 0.50, h * 0.77)
      ..quadraticBezierTo(w * 0.44, h * 0.48, w * 0.24, h * 0.28)
      ..close();

    canvas.drawPath(leftPath, Paint()..color = secondary);

    // Soft right petal
    final rightPath = Path()
      ..moveTo(w * 0.76, h * 0.28)
      ..quadraticBezierTo(w * 0.74, h * 0.62, w * 0.50, h * 0.77)
      ..quadraticBezierTo(w * 0.56, h * 0.48, w * 0.76, h * 0.28)
      ..close();

    canvas.drawPath(rightPath, Paint()..color = primary);

    // Center sage nucleus dot
    canvas.drawCircle(
      Offset(w * 0.50, h * 0.36),
      w * 0.085,
      Paint()..color = accent,
    );
  }

  @override
  bool shouldRepaint(covariant _VeyaLogoPainter oldDelegate) =>
      oldDelegate.primary != primary ||
      oldDelegate.secondary != secondary ||
      oldDelegate.accent != accent;
}

/// Abstract hormone molecule & organic flow illustration for Welcome, Onboarding,
/// and hero headers.
class HormoneMoleculeArtwork extends StatelessWidget {
  const HormoneMoleculeArtwork({
    super.key,
    this.height = 240,
    this.variant = ArtworkVariant.welcome,
  });

  final double height;
  final ArtworkVariant variant;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: double.infinity,
      height: height,
      child: CustomPaint(
        painter: _HormoneArtworkPainter(variant: variant, isDark: isDark),
      ),
    );
  }
}

enum ArtworkVariant { welcome, pcos, perimenopause, hormones, reports, tests }

class _HormoneArtworkPainter extends CustomPainter {
  const _HormoneArtworkPainter({required this.variant, required this.isDark});

  final ArtworkVariant variant;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;

    final Color c1;
    final Color c2;
    final Color c3;
    switch (variant) {
      case ArtworkVariant.welcome:
        c1 = isDark ? AppColors.darkPrimary : AppColors.primary;
        c2 = isDark ? AppColors.darkSage : AppColors.sage;
        c3 = isDark ? AppColors.darkRose : AppColors.rose;
      case ArtworkVariant.pcos:
        c1 = isDark ? AppColors.darkPrimary : AppColors.primary;
        c2 = isDark ? AppColors.darkSecondary : AppColors.secondary;
        c3 = isDark ? AppColors.darkSage : AppColors.sage;
      case ArtworkVariant.perimenopause:
        c1 = isDark ? AppColors.darkRose : AppColors.rose;
        c2 = isDark ? AppColors.darkPrimary : AppColors.primary;
        c3 = isDark ? AppColors.darkSecondary : AppColors.secondary;
      case ArtworkVariant.hormones:
        c1 = isDark ? AppColors.darkSecondary : AppColors.secondary;
        c2 = isDark ? AppColors.darkPrimary : AppColors.primary;
        c3 = isDark ? AppColors.darkSage : AppColors.sage;
      case ArtworkVariant.reports:
        c1 = isDark ? AppColors.darkRose : AppColors.rose;
        c2 = isDark ? AppColors.darkSage : AppColors.sage;
        c3 = isDark ? AppColors.darkPrimary : AppColors.primary;
      case ArtworkVariant.tests:
        c1 = isDark ? AppColors.darkPrimary : AppColors.primary;
        c2 = isDark ? AppColors.darkSage : AppColors.sage;
        c3 = isDark ? AppColors.darkSecondary : AppColors.secondary;
    }

    // Soft organic backdrop blobs
    canvas.drawCircle(
      Offset(w * 0.25, h * 0.45),
      math.min(w, h) * 0.42,
      Paint()..color = c1.withValues(alpha: isDark ? 0.14 : 0.16),
    );
    canvas.drawCircle(
      Offset(w * 0.72, h * 0.52),
      math.min(w, h) * 0.36,
      Paint()..color = c2.withValues(alpha: isDark ? 0.13 : 0.18),
    );
    canvas.drawCircle(
      Offset(w * 0.52, h * 0.28),
      math.min(w, h) * 0.24,
      Paint()..color = c3.withValues(alpha: isDark ? 0.12 : 0.18),
    );

    // Subtle orbital arcs
    final orbitPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2
      ..color = c1.withValues(alpha: isDark ? 0.32 : 0.34);

    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.52),
        width: w * 0.74,
        height: h * 0.58,
      ),
      orbitPaint,
    );
    canvas.drawOval(
      Rect.fromCenter(
        center: Offset(w * 0.5, h * 0.52),
        width: w * 0.50,
        height: h * 0.80,
      ),
      orbitPaint..color = c2.withValues(alpha: isDark ? 0.28 : 0.30),
    );

    // Hexagonal steroid-inspired molecular ring
    final center = Offset(w * 0.5, h * 0.5);
    final hexR = math.min(w, h) * 0.19;
    final bondPaint = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.8
      ..strokeCap = StrokeCap.round
      ..color = (isDark ? AppColors.darkTextPrimary : AppColors.secondary)
          .withValues(alpha: 0.55);

    final hexPoints = _hexagonPoints(center, hexR);
    final hexPath = Path()..addPolygon(hexPoints, true);
    canvas.drawPath(
      hexPath,
      Paint()..color = (isDark ? AppColors.darkSurface : Colors.white).withValues(alpha: 0.65),
    );
    canvas.drawPath(hexPath, bondPaint);

    // Adjacent secondary ring for scientific elegance
    final secondCenter = Offset(center.dx + hexR * 1.72, center.dy - hexR * 0.38);
    final secondPoints = _hexagonPoints(secondCenter, hexR * 0.72);
    final secondPath = Path()..addPolygon(secondPoints, true);
    canvas.drawPath(secondPath, bondPaint..strokeWidth = 1.4);

    // Left linked node
    final leftNode = Offset(center.dx - hexR * 1.75, center.dy + hexR * 0.5);
    canvas.drawLine(hexPoints[3], leftNode, bondPaint);

    // Top-left floating node
    final topNode = Offset(center.dx - hexR * 0.9, center.dy - hexR * 1.35);
    canvas.drawLine(hexPoints[5], topNode, bondPaint);

    // Draw nodes
    void drawNode(Offset pt, double r, Color color) {
      canvas.drawCircle(pt, r + 4, Paint()..color = color.withValues(alpha: 0.22));
      canvas.drawCircle(pt, r, Paint()..color = color);
      canvas.drawCircle(
        pt,
        r * 0.38,
        Paint()..color = Colors.white.withValues(alpha: 0.85),
      );
    }

    drawNode(hexPoints[0], 6.5, c1);
    drawNode(hexPoints[2], 5.5, c2);
    drawNode(hexPoints[4], 6.0, c3);
    drawNode(secondPoints[1], 5.0, c1);
    drawNode(leftNode, 7.5, c3);
    drawNode(topNode, 5.5, c2);

    // Minimal flowing sine wave near bottom
    final wavePath = Path();
    for (double x = 0; x <= w; x += 6) {
      final t = x / w;
      final y = h * 0.82 + math.sin(t * math.pi * 2.4) * (h * 0.06);
      if (x == 0) {
        wavePath.moveTo(x, y);
      } else {
        wavePath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      wavePath,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.6
        ..color = c1.withValues(alpha: 0.38),
    );
  }

  List<Offset> _hexagonPoints(Offset center, double radius) {
    return List.generate(6, (i) {
      final angle = (math.pi / 3) * i - math.pi / 6;
      return Offset(
        center.dx + radius * math.cos(angle),
        center.dy + radius * math.sin(angle),
      );
    });
  }

  @override
  bool shouldRepaint(covariant _HormoneArtworkPainter oldDelegate) =>
      oldDelegate.variant != variant || oldDelegate.isDark != isDark;
}

/// Schematic illustration of a compatible urine lateral-flow test strip
/// with C (Control) and T (Test) indicator lines.
class TestStripIllustration extends StatelessWidget {
  const TestStripIllustration({
    super.key,
    this.width = 58,
    this.height = 170,
    this.testLineIntensity = 0.65,
    this.showLabels = true,
    this.accentColor,
  });

  final double width;
  final double height;
  final double testLineIntensity;
  final bool showLabels;
  final Color? accentColor;

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    return SizedBox(
      width: showLabels ? width + 30 : width,
      height: height,
      child: CustomPaint(
        painter: _TestStripPainter(
          isDark: isDark,
          testLineIntensity: testLineIntensity.clamp(0.0, 1.0),
          showLabels: showLabels,
          accentColor: accentColor ??
              (isDark ? AppColors.darkPrimary : AppColors.secondary),
        ),
      ),
    );
  }
}

class _TestStripPainter extends CustomPainter {
  const _TestStripPainter({
    required this.isDark,
    required this.testLineIntensity,
    required this.showLabels,
    required this.accentColor,
  });

  final bool isDark;
  final double testLineIntensity;
  final bool showLabels;
  final Color accentColor;

  @override
  void paint(Canvas canvas, Size size) {
    final stripWidth = showLabels ? size.width - 30 : size.width;
    final stripRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(0, 0, stripWidth, size.height),
      const Radius.circular(12),
    );

    // Strip casing
    canvas.drawRRect(
      stripRect,
      Paint()..color = isDark ? const Color(0xFFEEEAF4) : Colors.white,
    );
    canvas.drawRRect(
      stripRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4
        ..color = isDark ? AppColors.darkBorder : AppColors.border,
    );

    // Top handle tint
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(1, 1, stripWidth - 2, size.height * 0.2),
        topLeft: const Radius.circular(11),
        topRight: const Radius.circular(11),
      ),
      Paint()..color = accentColor.withValues(alpha: 0.22),
    );

    // Result window
    final windowRect = RRect.fromRectAndRadius(
      Rect.fromLTWH(
        stripWidth * 0.22,
        size.height * 0.30,
        stripWidth * 0.56,
        size.height * 0.34,
      ),
      const Radius.circular(6),
    );
    canvas.drawRRect(
      windowRect,
      Paint()..color = const Color(0xFFF6F2F9),
    );
    canvas.drawRRect(
      windowRect,
      Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1
        ..color = AppColors.border,
    );

    // C (Control) line
    final cY = size.height * 0.41;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(stripWidth * 0.27, cY - 2, stripWidth * 0.46, 4),
        const Radius.circular(2),
      ),
      Paint()..color = AppColors.roseDeep.withValues(alpha: 0.88),
    );

    // T (Test) line
    final tY = size.height * 0.53;
    canvas.drawRRect(
      RRect.fromRectAndRadius(
        Rect.fromLTWH(stripWidth * 0.27, tY - 2, stripWidth * 0.46, 4),
        const Radius.circular(2),
      ),
      Paint()
        ..color = AppColors.roseDeep.withValues(
          alpha: 0.12 + testLineIntensity * 0.78,
        ),
    );

    // Sample pad at bottom
    canvas.drawRRect(
      RRect.fromRectAndCorners(
        Rect.fromLTWH(
          stripWidth * 0.18,
          size.height * 0.76,
          stripWidth * 0.64,
          size.height * 0.18,
        ),
        bottomLeft: const Radius.circular(6),
        bottomRight: const Radius.circular(6),
      ),
      Paint()..color = AppColors.surfaceAlt,
    );

    if (showLabels) {
      final style = TextStyle(
        color: isDark ? AppColors.darkTextSecondary : AppColors.textSecondary,
        fontSize: 11,
        fontWeight: FontWeight.w700,
      );
      _paintText(canvas, 'C', Offset(stripWidth + 8, cY - 7), style);
      _paintText(canvas, 'T', Offset(stripWidth + 8, tY - 7), style);
    }
  }

  void _paintText(Canvas canvas, String text, Offset offset, TextStyle style) {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style),
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, offset);
  }

  @override
  bool shouldRepaint(covariant _TestStripPainter oldDelegate) =>
      oldDelegate.testLineIntensity != testLineIntensity ||
      oldDelegate.isDark != isDark ||
      oldDelegate.accentColor != accentColor;
}
