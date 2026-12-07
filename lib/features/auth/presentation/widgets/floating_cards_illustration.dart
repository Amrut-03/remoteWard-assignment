import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/glass_card.dart';

/// Hero illustration for the login screen: three glass cards that show what the
/// app does (a reporter, a bug, an attachment) and drift slightly out of phase,
/// like objects on water.
///
/// Built from real widgets instead of a Lottie file, so it follows the theme
/// and costs no asset size.
class FloatingCardsIllustration extends StatefulWidget {
  const FloatingCardsIllustration({super.key});

  @override
  State<FloatingCardsIllustration> createState() => _FloatingCardsIllustrationState();
}

class _FloatingCardsIllustrationState extends State<FloatingCardsIllustration> with SingleTickerProviderStateMixin {
  late final AnimationController _float = AnimationController(vsync: this, duration: const Duration(seconds: 6));

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (MediaQuery.disableAnimationsOf(context)) {
      _float.stop();
    } else if (!_float.isAnimating) {
      _float.repeat();
    }
  }

  @override
  void dispose() {
    _float.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return LayoutBuilder(
      builder: (context, c) {
        final w = c.maxWidth;
        final h = c.maxHeight;
        return AnimatedBuilder(
          animation: _float,
          builder: (context, _) {
            final t = _float.value * 2 * math.pi;
            Offset drift(double phase, double amp) =>
                Offset(math.cos(t + phase) * amp * 0.4, math.sin(t + phase) * amp);

            return Stack(
              clipBehavior: Clip.none,
              children: [
                _place(
                  left: w * 0.04,
                  top: h * 0.08,
                  offset: drift(0, 7),
                  angle: -0.07,
                  delay: 150,
                  child: const _ReporterCard(),
                ),
                _place(
                  right: w * 0.02,
                  top: h * 0.30,
                  offset: drift(2.1, 9),
                  angle: 0.06,
                  delay: 300,
                  child: const _IssueCard(),
                ),
                _place(
                  left: w * 0.12,
                  top: h * 0.60,
                  offset: drift(4.2, 6),
                  angle: -0.03,
                  delay: 450,
                  child: const _MediaCard(),
                ),
              ],
            );
          },
        );
      },
    );
  }

  Widget _place({
    double? left,
    double? right,
    required double top,
    required Offset offset,
    required double angle,
    required int delay,
    required Widget child,
  }) {
    return Positioned(
      left: left,
      right: right,
      top: top,
      // The entrance animation wraps the inner child: Positioned has to stay a
      // direct child of the Stack.
      child: Transform.translate(
        offset: offset,
        child: Transform.rotate(
          angle: angle,
          child: child
              .animate()
              .fadeIn(delay: delay.ms, duration: 600.ms)
              .scale(begin: const Offset(0.85, 0.85), delay: delay.ms, duration: 700.ms, curve: AppMotion.spring),
        ),
      ),
    );
  }
}

class _ReporterCard extends StatelessWidget {
  const _ReporterCard();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GlassCard(
      padding: const EdgeInsets.fromLTRB(12, 12, 18, 12),
      radius: AppRadius.md,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            width: 38,
            height: 38,
            alignment: Alignment.center,
            decoration: BoxDecoration(shape: BoxShape.circle, gradient: p.brand),
            child: Text('PS', style: context.text.labelLarge?.copyWith(color: Colors.white, fontSize: 13)),
          ),
          const SizedBox(width: 12),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text('Priya Sharma', style: context.text.titleMedium?.copyWith(fontSize: 14)),
              const SizedBox(height: 2),
              Row(
                children: [
                  Container(
                    width: 6,
                    height: 6,
                    decoration: BoxDecoration(color: p.success, shape: BoxShape.circle),
                  ),
                  const SizedBox(width: 6),
                  Text('Reporting now', style: context.text.labelMedium?.copyWith(letterSpacing: 0)),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _IssueCard extends StatelessWidget {
  const _IssueCard();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    Widget bar(double width, [double opacity = 0.18]) => Container(
      width: width,
      height: 7,
      decoration: BoxDecoration(
        color: p.ink.withValues(alpha: opacity),
        borderRadius: BorderRadius.circular(AppRadius.pill),
      ),
    );

    return SizedBox(
      width: 196,
      child: GlassCard(
        padding: const EdgeInsets.all(16),
        radius: AppRadius.md,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Icon(Icons.bug_report_rounded, size: 18, color: p.danger),
                const SizedBox(width: 6),
                Text('Checkout crash', style: context.text.titleMedium?.copyWith(fontSize: 13)),
              ],
            ),
            const SizedBox(height: 12),
            bar(150),
            const SizedBox(height: 7),
            bar(118),
            const SizedBox(height: 7),
            bar(84, 0.1),
            const SizedBox(height: 14),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
              decoration: BoxDecoration(
                color: p.danger.withValues(alpha: 0.16),
                borderRadius: BorderRadius.circular(AppRadius.pill),
              ),
              child: Text(
                'HIGH',
                style: context.text.labelMedium?.copyWith(color: p.danger, fontSize: 10, letterSpacing: 1.2),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MediaCard extends StatelessWidget {
  const _MediaCard();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GlassCard(
      padding: const EdgeInsets.all(10),
      radius: AppRadius.md,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          for (final (i, icon) in [
            Icons.image_rounded,
            Icons.play_arrow_rounded,
            Icons.screenshot_rounded,
          ].indexed) ...[
            Container(
              width: 54,
              height: 54,
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.sm),
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [
                    p.brandGradient[i % p.brandGradient.length].withValues(alpha: 0.85),
                    p.brandGradient[(i + 1) % p.brandGradient.length].withValues(alpha: 0.55),
                  ],
                ),
              ),
              child: Icon(icon, color: Colors.white, size: 24),
            ),
            if (i < 2) const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }
}
