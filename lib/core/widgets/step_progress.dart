import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/fieldnote_palette.dart';

/// Segmented progress for the three-step report flow.
///
/// Each screen builds its own instance, but they share a Hero tag, so the bar flies
/// between routes. The filled segment then grows from the previous step's value,
/// so moving forward feels like one continuous motion.
class StepProgress extends StatelessWidget {
  const StepProgress({super.key, required this.step, required this.total});

  final int step;
  final int total;

  static const heroTag = 'flow-step-progress';

  @override
  Widget build(BuildContext context) {
    return Hero(
      tag: heroTag,
      child: Material(
        type: MaterialType.transparency,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisSize: MainAxisSize.min,
          children: [
            AnimatedSwitcher(
              duration: AppMotion.medium,
              transitionBuilder: (child, anim) => FadeTransition(
                opacity: anim,
                child: SlideTransition(
                  position: Tween(begin: const Offset(0, 0.4), end: Offset.zero).animate(anim),
                  child: child,
                ),
              ),
              child: Text(
                'STEP $step OF $total',
                key: ValueKey(step),
                style: context.text.labelMedium?.copyWith(letterSpacing: 1.4),
              ),
            ),
            const SizedBox(height: 8),
            Row(
              children: [
                for (var i = 1; i <= total; i++) ...[
                  Expanded(
                    child: _Segment(fill: i <= step ? 1 : 0, animateIn: i == step),
                  ),
                  if (i != total) const SizedBox(width: 6),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _Segment extends StatelessWidget {
  const _Segment({required this.fill, required this.animateIn});

  final double fill;
  final bool animateIn;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Container(
      height: 5,
      decoration: BoxDecoration(color: palette.stroke, borderRadius: BorderRadius.circular(AppRadius.pill)),
      alignment: Alignment.centerLeft,
      child: TweenAnimationBuilder<double>(
        tween: Tween(begin: animateIn ? 0 : fill, end: fill),
        duration: AppMotion.slow,
        curve: AppMotion.emphasized,
        builder: (context, value, _) => FractionallySizedBox(
          widthFactor: value,
          // The Container's alignment loosens constraints; without this the fill collapses to 0px tall.
          heightFactor: 1,
          child: DecoratedBox(
            decoration: BoxDecoration(
              gradient: palette.brand,
              borderRadius: BorderRadius.circular(AppRadius.pill),
              boxShadow: [BoxShadow(color: palette.accent.withValues(alpha: 0.5), blurRadius: 10, spreadRadius: -2)],
            ),
          ),
        ),
      ),
    );
  }
}
