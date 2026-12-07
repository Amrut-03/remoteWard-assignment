import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../domain/entities/issue.dart';
import 'severity_colors.dart';

/// Segmented control with a tinted thumb that slides between levels and
/// changes colour from green to red. The hint below explains each level, so
/// people pick consistently.
class SeveritySelector extends StatelessWidget {
  const SeveritySelector({super.key, required this.value, required this.onChanged});

  final Severity value;
  final ValueChanged<Severity> onChanged;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final color = value.color(p);
    const levels = Severity.values;
    final index = levels.indexOf(value);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Container(
          height: 54,
          padding: const EdgeInsets.all(5),
          decoration: BoxDecoration(
            color: p.surfaceRaised.withValues(alpha: 0.75),
            borderRadius: BorderRadius.circular(AppRadius.md),
            border: Border.all(color: p.stroke),
          ),
          child: LayoutBuilder(
            builder: (context, c) {
              final segment = c.maxWidth / levels.length;
              return Stack(
                children: [
                  AnimatedPositioned(
                    duration: AppMotion.medium,
                    curve: AppMotion.emphasized,
                    left: segment * index,
                    top: 0,
                    bottom: 0,
                    width: segment,
                    child: AnimatedContainer(
                      duration: AppMotion.medium,
                      decoration: BoxDecoration(
                        color: color.withValues(alpha: 0.18),
                        borderRadius: BorderRadius.circular(AppRadius.sm),
                        border: Border.all(color: color.withValues(alpha: 0.55)),
                      ),
                    ),
                  ),
                  Row(
                    children: [
                      for (final s in levels)
                        Expanded(
                          child: Semantics(
                            button: true,
                            selected: s == value,
                            label: 'Severity ${s.label}',
                            child: GestureDetector(
                              behavior: HitTestBehavior.opaque,
                              onTap: () {
                                if (s == value) return;
                                // Stronger haptic for more severe levels.
                                (s.index >= Severity.high.index
                                    ? HapticFeedback.mediumImpact
                                    : HapticFeedback.selectionClick)();
                                onChanged(s);
                              },
                              child: Center(
                                child: Row(
                                  mainAxisSize: MainAxisSize.min,
                                  children: [
                                    AnimatedContainer(
                                      duration: AppMotion.medium,
                                      width: s == value ? 8 : 6,
                                      height: s == value ? 8 : 6,
                                      decoration: BoxDecoration(color: s.color(p), shape: BoxShape.circle),
                                    ),
                                    const SizedBox(width: 6),
                                    Flexible(
                                      child: AnimatedDefaultTextStyle(
                                        duration: AppMotion.fast,
                                        style: context.text.labelLarge!.copyWith(
                                          fontSize: 13,
                                          color: s == value ? p.ink : p.inkMuted,
                                        ),
                                        child: Text(s.label, maxLines: 1, overflow: TextOverflow.fade, softWrap: false),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ],
              );
            },
          ),
        ),
        const SizedBox(height: 10),
        AnimatedSwitcher(
          duration: AppMotion.medium,
          transitionBuilder: (child, a) => FadeTransition(
            opacity: a,
            child: SlideTransition(
              position: Tween(begin: const Offset(0, 0.3), end: Offset.zero).animate(a),
              child: child,
            ),
          ),
          child: Row(
            key: ValueKey(value),
            children: [
              Icon(Icons.info_outline_rounded, size: 15, color: color),
              const SizedBox(width: 6),
              Text(value.hint, style: context.text.labelMedium?.copyWith(letterSpacing: 0, color: p.inkMuted)),
            ],
          ),
        ),
      ],
    );
  }
}
