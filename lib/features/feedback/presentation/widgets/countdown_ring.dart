import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/fieldnote_palette.dart';

/// A ring that drains over [duration] with the seconds left in the middle,
/// then calls [onComplete]. It is the visible cue for the automatic return to
/// the first step.
class CountdownRing extends StatefulWidget {
  const CountdownRing({super.key, required this.duration, required this.onComplete, this.size = 52});

  final Duration duration;
  final VoidCallback onComplete;
  final double size;

  @override
  State<CountdownRing> createState() => _CountdownRingState();
}

class _CountdownRingState extends State<CountdownRing> with SingleTickerProviderStateMixin {
  late final AnimationController _c = AnimationController(vsync: this, duration: widget.duration)
    ..addStatusListener((s) {
      if (s == AnimationStatus.completed) widget.onComplete();
    })
    ..forward();

  @override
  void dispose() {
    _c.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return AnimatedBuilder(
      animation: _c,
      builder: (context, _) {
        final remaining = (widget.duration.inMilliseconds * (1 - _c.value) / 1000).ceil();
        return SizedBox.square(
          dimension: widget.size,
          child: CustomPaint(
            painter: _RingPainter(progress: 1 - _c.value, track: p.stroke, colors: p.brandGradient),
            child: Center(
              child: Text(
                '$remaining',
                style: context.text.titleMedium?.copyWith(fontFeatures: const [FontFeature.tabularFigures()]),
              ),
            ),
          ),
        );
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  _RingPainter({required this.progress, required this.track, required this.colors});

  final double progress;
  final Color track;
  final List<Color> colors;

  @override
  void paint(Canvas canvas, Size size) {
    const stroke = 3.5;
    final rect = (Offset.zero & size).deflate(stroke / 2);
    canvas.drawArc(
      rect,
      0,
      2 * math.pi,
      false,
      Paint()
        ..color = track
        ..style = PaintingStyle.stroke
        ..strokeWidth = stroke,
    );
    canvas.drawArc(
      rect,
      -math.pi / 2,
      2 * math.pi * progress,
      false,
      Paint()
        ..shader = SweepGradient(
          colors: [...colors, colors.first],
          transform: const GradientRotation(-math.pi / 2),
        ).createShader(rect)
        ..style = PaintingStyle.stroke
        ..strokeCap = StrokeCap.round
        ..strokeWidth = stroke,
    );
  }

  @override
  bool shouldRepaint(_RingPainter old) => old.progress != progress;
}
