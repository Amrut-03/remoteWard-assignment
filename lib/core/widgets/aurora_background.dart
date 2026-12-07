import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/fieldnote_palette.dart';

/// Slowly drifting colour fields behind glass surfaces: the app's ambient backdrop.
///
/// Painted with plain radial gradients, not ImageFilter.blur, so it stays cheap on
/// low-end phones. The repaint is isolated with a RepaintBoundary, and the
/// animation stops when the OS asks for reduced motion.
class AuroraBackground extends StatefulWidget {
  const AuroraBackground({
    super.key,
    required this.child,
    this.intensity = 1,
    this.period = const Duration(seconds: 18),
  });

  final Widget child;

  /// 0..1, how strong the colour fields are. The flow screens use less so text stays
  /// the focus; the login and thank-you screens go full.
  final double intensity;
  final Duration period;

  @override
  State<AuroraBackground> createState() => _AuroraBackgroundState();
}

class _AuroraBackgroundState extends State<AuroraBackground> with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(vsync: this, duration: widget.period);

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final reduceMotion = MediaQuery.disableAnimationsOf(context);
    if (reduceMotion) {
      _controller.stop();
    } else if (!_controller.isAnimating) {
      _controller.repeat();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return ColoredBox(
      color: palette.background,
      child: Stack(
        fit: StackFit.expand,
        children: [
          RepaintBoundary(
            child: CustomPaint(
              painter: _AuroraPainter(
                animation: _controller,
                colors: palette.auroraColors,
                intensity: widget.intensity,
                isDark: Theme.of(context).brightness == Brightness.dark,
              ),
            ),
          ),
          widget.child,
        ],
      ),
    );
  }
}

class _AuroraPainter extends CustomPainter {
  _AuroraPainter({required this.animation, required this.colors, required this.intensity, required this.isDark})
    : super(repaint: animation);

  final Animation<double> animation;
  final List<Color> colors;
  final double intensity;
  final bool isDark;

  @override
  void paint(Canvas canvas, Size size) {
    final t = animation.value * 2 * math.pi;
    final baseAlpha = (isDark ? 0.42 : 0.55) * intensity;

    // Each blob follows its own Lissajous path. Different frequencies keep the
    // motion from visibly looping.
    final blobs = <(Offset, double, Color)>[
      (
        Offset(size.width * (0.15 + 0.12 * math.sin(t)), size.height * (0.12 + 0.06 * math.cos(t * 2))),
        size.width * 0.95,
        colors[0],
      ),
      (
        Offset(size.width * (0.92 + 0.10 * math.cos(t + 1.3)), size.height * (0.30 + 0.08 * math.sin(t * 1.5))),
        size.width * 0.85,
        colors[1],
      ),
      (
        Offset(size.width * (0.40 + 0.18 * math.sin(t * 0.5 + 2.1)), size.height * (0.88 + 0.05 * math.cos(t))),
        size.width * 1.05,
        colors[2],
      ),
    ];

    for (final (center, radius, color) in blobs) {
      final paint = Paint()
        ..shader = RadialGradient(
          colors: [
            color.withValues(alpha: baseAlpha),
            color.withValues(alpha: baseAlpha * 0.35),
            color.withValues(alpha: 0),
          ],
          stops: const [0, 0.45, 1],
        ).createShader(Rect.fromCircle(center: center, radius: radius));
      canvas.drawCircle(center, radius, paint);
    }
  }

  @override
  bool shouldRepaint(_AuroraPainter old) => old.colors != colors || old.intensity != intensity || old.isDark != isDark;
}
