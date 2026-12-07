import 'package:flutter/material.dart';

import '../theme/fieldnote_palette.dart';

/// The Fieldnote logo: a gradient tile with a folded corner and a spark.
/// Drawn in code, so it is crisp at any size and needs no asset pipeline.
class BrandMark extends StatelessWidget {
  const BrandMark({super.key, this.size = 56});

  final double size;

  static const heroTag = 'brand-mark';

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Hero(
      tag: heroTag,
      child: Container(
        width: size,
        height: size,
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(size * 0.3),
          gradient: palette.brand,
          boxShadow: [
            BoxShadow(
              color: palette.accent.withValues(alpha: 0.45),
              blurRadius: size * 0.5,
              spreadRadius: -size * 0.12,
              offset: Offset(0, size * 0.18),
            ),
          ],
        ),
        child: CustomPaint(painter: _MarkPainter()),
      ),
    );
  }
}

class _MarkPainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width;
    final white = Paint()..color = Colors.white;
    final soft = Paint()..color = Colors.white.withValues(alpha: 0.55);

    // A note card with its top-right corner folded over.
    final note = Path()
      ..moveTo(s * 0.28, s * 0.24)
      ..lineTo(s * 0.58, s * 0.24)
      ..lineTo(s * 0.72, s * 0.38)
      ..lineTo(s * 0.72, s * 0.76)
      ..quadraticBezierTo(s * 0.72, s * 0.78, s * 0.70, s * 0.78)
      ..lineTo(s * 0.30, s * 0.78)
      ..quadraticBezierTo(s * 0.28, s * 0.78, s * 0.28, s * 0.76)
      ..close();
    canvas.drawPath(note, white);

    final fold = Path()
      ..moveTo(s * 0.58, s * 0.24)
      ..lineTo(s * 0.58, s * 0.38)
      ..lineTo(s * 0.72, s * 0.38)
      ..close();
    canvas.drawPath(fold, soft);

    // Lines of text on the card.
    final line = Paint()
      ..color = const Color(0xFF7C6CFF)
      ..strokeWidth = s * 0.045
      ..strokeCap = StrokeCap.round;
    canvas
      ..drawLine(Offset(s * 0.37, s * 0.50), Offset(s * 0.63, s * 0.50), line)
      ..drawLine(Offset(s * 0.37, s * 0.62), Offset(s * 0.54, s * 0.62), line);
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
