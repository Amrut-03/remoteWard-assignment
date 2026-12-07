import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/pressable.dart';

/// White pill in the style of Google's branding guidelines. The "G" is painted,
/// so it needs no asset.
class GoogleSignInButton extends StatelessWidget {
  const GoogleSignInButton({super.key, required this.onPressed, this.loading = false});

  final VoidCallback onPressed;
  final bool loading;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: loading ? null : onPressed,
      semanticLabel: 'Continue with Google',
      child: AnimatedContainer(
        duration: AppMotion.medium,
        height: 58,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(AppRadius.pill),
          boxShadow: [
            BoxShadow(
              color: p.accent.withValues(alpha: 0.30),
              blurRadius: 32,
              spreadRadius: -8,
              offset: const Offset(0, 14),
            ),
          ],
        ),
        child: AnimatedSwitcher(
          duration: AppMotion.fast,
          child: loading
              ? const Center(
                  key: ValueKey('busy'),
                  child: SizedBox.square(
                    dimension: 22,
                    child: CircularProgressIndicator(strokeWidth: 2.4, color: Color(0xFF4285F4)),
                  ),
                )
              : Row(
                  key: const ValueKey('idle'),
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    const SizedBox.square(dimension: 22, child: CustomPaint(painter: _GoogleGPainter())),
                    const SizedBox(width: 12),
                    Text(
                      'Continue with Google',
                      style: context.text.labelLarge?.copyWith(color: const Color(0xFF1F1F1F)),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _GoogleGPainter extends CustomPainter {
  const _GoogleGPainter();

  @override
  void paint(Canvas canvas, Size size) {
    final stroke = size.width * 0.2;
    final rect = Offset.zero & size;
    final arcRect = rect.deflate(stroke / 2);
    Paint seg(Color c) => Paint()
      ..color = c
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke;

    const deg = math.pi / 180;
    canvas
      ..drawArc(arcRect, -40 * deg, -100 * deg, false, seg(const Color(0xFFEA4335))) // red, top
      ..drawArc(arcRect, -140 * deg, -90 * deg, false, seg(const Color(0xFFFBBC05))) // yellow, left
      ..drawArc(arcRect, 130 * deg, -95 * deg, false, seg(const Color(0xFF34A853))) // green, bottom
      ..drawArc(arcRect, 35 * deg, -35 * deg, false, seg(const Color(0xFF4285F4))); // blue, right

    // The crossbar of the G.
    canvas.drawRect(
      Rect.fromLTWH(size.width / 2, size.height / 2 - stroke / 2, size.width / 2 - stroke * 0.1, stroke),
      Paint()..color = const Color(0xFF4285F4),
    );
  }

  @override
  bool shouldRepaint(covariant CustomPainter oldDelegate) => false;
}
