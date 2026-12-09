// Shared building blocks: pattern header, cards, progress ring, bars.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/app_theme.dart';

/// Eight-point-star geometric pattern, drawn in code (no image files).
class PatternPainter extends CustomPainter {
  final Color color;

  const PatternPainter(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.2;
    const step = 46.0;
    for (var row = 0; row * step < size.height + step; row++) {
      for (var col = 0; col * step < size.width + step; col++) {
        final offset = row.isOdd ? step / 2 : 0.0;
        final center = Offset(col * step + offset, row * step * 0.9);
        _star(canvas, center, step * 0.44, paint);
      }
    }
  }

  void _star(Canvas canvas, Offset c, double r, Paint paint) {
    for (var k = 0; k < 2; k++) {
      final path = Path();
      for (var i = 0; i < 4; i++) {
        final a = (math.pi / 2) * i + (k == 0 ? math.pi / 4 : 0.0);
        final x = c.dx + r * math.cos(a);
        final y = c.dy + r * math.sin(a);
        if (i == 0) {
          path.moveTo(x, y);
        } else {
          path.lineTo(x, y);
        }
      }
      path.close();
      canvas.drawPath(path, paint);
    }
  }

  @override
  bool shouldRepaint(covariant PatternPainter oldDelegate) =>
      oldDelegate.color != color;
}

/// Midnight gradient banner with a faint gold star pattern behind [child].
/// An optional [backdrop] (e.g. big calligraphy) sits behind the content.
class HeaderBanner extends StatelessWidget {
  final Widget child;
  final Widget? backdrop;
  final EdgeInsetsGeometry padding;
  final double bottomRadius;

  const HeaderBanner({
    super.key,
    required this.child,
    this.backdrop,
    this.padding = const EdgeInsets.fromLTRB(20, 16, 20, 28),
    this.bottomRadius = 32,
  });

  @override
  Widget build(BuildContext context) {
    final radius = BorderRadius.vertical(
      bottom: Radius.circular(bottomRadius),
    );
    return Container(
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [Color(0xFF1B2A4A), Color(0xFF111B33), AppColors.ink],
        ),
        borderRadius: radius,
        border: Border(
          bottom: BorderSide(
            color: AppColors.gold.withValues(alpha: 0.55),
            width: 1.2,
          ),
        ),
      ),
      child: ClipRRect(
        borderRadius: radius,
        child: Stack(
          children: [
            Positioned.fill(
              child: CustomPaint(
                painter: PatternPainter(
                  AppColors.gold.withValues(alpha: 0.07),
                ),
              ),
            ),
            if (backdrop != null) backdrop!,
            Padding(padding: padding, child: child),
          ],
        ),
      ),
    );
  }
}

/// Rounded surface card, optionally tappable.
class AppCard extends StatelessWidget {
  final Widget child;
  final EdgeInsetsGeometry padding;
  final VoidCallback? onTap;
  final Color? color;
  final Color? borderColor;
  final double radius;

  const AppCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(16),
    this.onTap,
    this.color,
    this.borderColor,
    this.radius = 20,
  });

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Material(
      color: color ?? scheme.surfaceContainerLow,
      clipBehavior: Clip.antiAlias,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(radius),
        side: BorderSide(
          color: borderColor ?? scheme.outlineVariant.withValues(alpha: 0.5),
        ),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(padding: padding, child: child),
      ),
    );
  }
}

/// Circular progress ring that animates to [value] (0..1).
class ProgressRing extends StatelessWidget {
  final double value;
  final double size;
  final double stroke;
  final Color color;
  final Color trackColor;
  final Widget? child;

  const ProgressRing({
    super.key,
    required this.value,
    this.size = 96,
    this.stroke = 9,
    this.color = AppColors.gold,
    this.trackColor = const Color(0x33FFFFFF),
    this.child,
  });

  @override
  Widget build(BuildContext context) {
    return TweenAnimationBuilder<double>(
      tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0).toDouble()),
      duration: const Duration(milliseconds: 900),
      curve: Curves.easeOutCubic,
      builder: (context, v, _) {
        return SizedBox(
          width: size,
          height: size,
          child: Stack(
            alignment: Alignment.center,
            children: [
              CustomPaint(
                size: Size.square(size),
                painter: _RingPainter(
                  value: v,
                  stroke: stroke,
                  color: color,
                  trackColor: trackColor,
                ),
              ),
              if (child != null) child!,
            ],
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  final double value;
  final double stroke;
  final Color color;
  final Color trackColor;

  const _RingPainter({
    required this.value,
    required this.stroke,
    required this.color,
    required this.trackColor,
  });

  @override
  void paint(Canvas canvas, Size size) {
    final rect = Rect.fromLTWH(
      stroke / 2,
      stroke / 2,
      size.width - stroke,
      size.height - stroke,
    );
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeCap = StrokeCap.round
      ..strokeWidth = stroke;
    canvas.drawArc(rect, 0, math.pi * 2, false, track);
    if (value > 0) {
      canvas.drawArc(rect, -math.pi / 2, math.pi * 2 * value, false, arc);
    }
  }

  @override
  bool shouldRepaint(covariant _RingPainter oldDelegate) =>
      oldDelegate.value != value ||
      oldDelegate.color != color ||
      oldDelegate.trackColor != trackColor ||
      oldDelegate.stroke != stroke;
}

/// Thin rounded progress bar.
class SlimBar extends StatelessWidget {
  final double value;
  final Color? color;
  final double height;

  const SlimBar({super.key, required this.value, this.color, this.height = 8});

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return ClipRRect(
      borderRadius: BorderRadius.circular(height),
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: 0, end: value.clamp(0.0, 1.0).toDouble()),
        duration: const Duration(milliseconds: 700),
        curve: Curves.easeOutCubic,
        builder: (context, v, _) => LinearProgressIndicator(
          value: v,
          minHeight: height,
          color: color ?? scheme.primary,
          backgroundColor: scheme.surfaceContainerHighest,
        ),
      ),
    );
  }
}

/// Section heading used across screens.
class SectionTitle extends StatelessWidget {
  final String text;
  final Widget? trailing;

  const SectionTitle(this.text, {super.key, this.trailing});

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(4, 8, 4, 10),
      child: Row(
        children: [
          Expanded(
            child: Text(
              text,
              style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.w800,
                  ),
            ),
          ),
          if (trailing != null) trailing!,
        ],
      ),
    );
  }
}

/// Small colored pill, e.g. "🔥 3 day streak".
class InfoPill extends StatelessWidget {
  final IconData icon;
  final String text;
  final Color background;
  final Color foreground;

  const InfoPill({
    super.key,
    required this.icon,
    required this.text,
    this.background = const Color(0x26FFFFFF),
    this.foreground = Colors.white,
  });

  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: background,
        borderRadius: BorderRadius.circular(30),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, size: 16, color: foreground),
          const SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: foreground,
              fontWeight: FontWeight.w700,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }
}

/// Accent color for each of the four stages (parts) of the course.
Color partColor(int part) {
  switch (part) {
    case 1:
      return AppColors.gold;
    case 2:
      return AppColors.jade;
    case 3:
      return const Color(0xFF6FA8DC);
    default:
      return const Color(0xFFC98BB9);
  }
}

/// Banner used on pushed screens: back button, title and optional subtitle.
class SubPageHeader extends StatelessWidget {
  final String title;
  final String? subtitle;
  final Widget? bottom;

  const SubPageHeader({
    super.key,
    required this.title,
    this.subtitle,
    this.bottom,
  });

  @override
  Widget build(BuildContext context) {
    return HeaderBanner(
      bottomRadius: 28,
      padding: const EdgeInsets.fromLTRB(8, 8, 20, 20),
      child: SafeArea(
        bottom: false,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                IconButton(
                  onPressed: () => Navigator.maybePop(context),
                  icon: const Icon(Icons.arrow_back_rounded),
                  color: Colors.white,
                ),
                Expanded(
                  child: Text(
                    title,
                    style: const TextStyle(
                      color: Colors.white,
                      fontSize: 22,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            if (subtitle != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 2, 0, 0),
                child: Text(
                  subtitle!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ),
            if (bottom != null)
              Padding(
                padding: const EdgeInsets.fromLTRB(12, 14, 0, 0),
                child: bottom,
              ),
          ],
        ),
      ),
    );
  }
}

/// Banner used on top-level tabs (no back button).
class TabHeader extends StatelessWidget {
  final String title;
  final String? subtitle;

  const TabHeader({super.key, required this.title, this.subtitle});

  @override
  Widget build(BuildContext context) {
    return HeaderBanner(
      bottomRadius: 28,
      padding: const EdgeInsets.fromLTRB(20, 12, 20, 20),
      child: SafeArea(
        bottom: false,
        child: SizedBox(
          width: double.infinity,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                title,
                style: const TextStyle(
                  color: Colors.white,
                  fontSize: 24,
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (subtitle != null) ...[
                const SizedBox(height: 4),
                Text(
                  subtitle!,
                  style: TextStyle(
                    color: Colors.white.withValues(alpha: 0.88),
                    fontSize: 14,
                    height: 1.4,
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
