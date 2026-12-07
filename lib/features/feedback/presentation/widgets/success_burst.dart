import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/fieldnote_palette.dart';

/// Success animation in three beats, all in one CustomPainter and one controller:
///   1. a gradient disc pops in with a slight overshoot,
///   2. the checkmark draws itself stroke by stroke,
///   3. confetti bursts outward and fades, with a ripple ring.
///
/// Doing it by hand instead of with Lottie keeps it on-theme in light and dark
/// and adds no asset or package.
class SuccessBurst extends StatefulWidget {
  const SuccessBurst({super.key, this.size = 180});

  final double size;

  @override
  State<SuccessBurst> createState() => _SuccessBurstState();
}

class _SuccessBurstState extends State<SuccessBurst> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: const Duration(milliseconds: 1600));
  late final List<_Particle> _particles = _makeParticles();

  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      // Reduce motion: show the finished check, skip the pop and confetti.
      _c.value = 1;
      HapticFeedback.heavyImpact();
      return;
    }
    _c.forward();
    // Haptic lands as the checkmark finishes drawing.
    Future.delayed(const Duration(milliseconds: 620), HapticFeedback.heavyImpact);
  }

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  List<_Particle> _makeParticles() {
    final r = math.Random(7); // Fixed seed: the same burst every time.
    return List.generate(26, (i) {
      final angle = (i / 26) * 2 * math.pi + r.nextDouble() * 0.3;
      return _Particle(
        angle: angle,
        distance: 0.62 + r.nextDouble() * 0.38,
        size: 3 + r.nextDouble() * 4,
        colorIndex: i % 3,
        isRect: r.nextBool(),
        spin: r.nextDouble() * 4 - 2,
      );
    });
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Semantics(
      label: 'Submitted successfully',
      child: SizedBox.square(
        dimension: widget.size,
        child: CustomPaint(painter: _BurstPainter(_c, p.brandGradient, p.accent, _particles)),
      ),
    );
  }
}

class _Particle {
  const _Particle({
    required this.angle,
    required this.distance,
    required this.size,
    required this.colorIndex,
    required this.isRect,
    required this.spin,
  });

  final double angle;
  final double distance;
  final double size;
  final int colorIndex;
  final bool isRect;
  final double spin;
}

class _BurstPainter extends CustomPainter {
  _BurstPainter(this.anim, this.colors, this.glow, this.particles) : super(repaint: anim);

  final Animation<double> anim;
  final List<Color> colors;
  final Color glow;
  final List<_Particle> particles;

  double _interval(double t, double begin, double end, [Curve curve = Curves.linear]) =>
      curve.transform(((t - begin) / (end - begin)).clamp(0.0, 1.0));

  @override
  void paint(Canvas canvas, Size size) {
    final t = anim.value;
    final center = size.center(Offset.zero);
    final maxR = size.width / 2;
    final discR = maxR * 0.42;

    // Beat 3a: ripple ring.
    final ripple = _interval(t, 0.25, 0.85, Curves.easeOutCubic);
    if (ripple > 0 && ripple < 1) {
      canvas.drawCircle(
        center,
        discR + (maxR - discR) * ripple,
        Paint()
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.5 * (1 - ripple)
          ..color = glow.withValues(alpha: 0.6 * (1 - ripple)),
      );
    }

    // Beat 1: disc with glow.
    final pop = _interval(t, 0, 0.38, Curves.easeOutBack);
    if (pop > 0) {
      final r = discR * pop;
      canvas
        ..drawCircle(
          center,
          r * 1.25,
          Paint()
            ..color = glow.withValues(alpha: 0.35 * pop.clamp(0, 1))
            ..maskFilter = const MaskFilter.blur(BlurStyle.normal, 24),
        )
        ..drawCircle(
          center,
          r,
          Paint()
            ..shader = LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: colors,
            ).createShader(Rect.fromCircle(center: center, radius: discR)),
        );
    }

    // Beat 2: checkmark drawn along its path.
    final draw = _interval(t, 0.22, 0.48, Curves.easeInOutCubic);
    if (draw > 0) {
      final check = Path()
        ..moveTo(center.dx - discR * 0.40, center.dy + discR * 0.02)
        ..lineTo(center.dx - discR * 0.10, center.dy + discR * 0.32)
        ..lineTo(center.dx + discR * 0.44, center.dy - discR * 0.28);
      final metric = check.computeMetrics().first;
      canvas.drawPath(
        metric.extractPath(0, metric.length * draw),
        Paint()
          ..color = Colors.white
          ..style = PaintingStyle.stroke
          ..strokeWidth = discR * 0.16
          ..strokeCap = StrokeCap.round
          ..strokeJoin = StrokeJoin.round,
      );
    }

    // Beat 3b: confetti.
    final burst = _interval(t, 0.3, 1, Curves.easeOutCubic);
    if (burst > 0 && burst < 1) {
      final fade = 1 - _interval(t, 0.65, 1);
      for (final pt in particles) {
        final d = discR + (maxR * pt.distance - discR) * burst;
        final pos = center + Offset(math.cos(pt.angle) * d, math.sin(pt.angle) * d + 18 * burst * burst);
        final paint = Paint()..color = colors[pt.colorIndex].withValues(alpha: fade);
        if (pt.isRect) {
          canvas
            ..save()
            ..translate(pos.dx, pos.dy)
            ..rotate(pt.spin * burst * math.pi)
            ..drawRRect(
              RRect.fromRectAndRadius(
                Rect.fromCenter(center: Offset.zero, width: pt.size * 1.6, height: pt.size * 0.8),
                const Radius.circular(1.5),
              ),
              paint,
            )
            ..restore();
        } else {
          canvas.drawCircle(pos, pt.size / 2, paint);
        }
      }
    }
  }

  @override
  bool shouldRepaint(covariant _BurstPainter old) => false;
}
