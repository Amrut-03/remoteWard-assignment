import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/aurora_background.dart';
import '../../../../core/widgets/circle_icon_button.dart';
import '../../../../core/widgets/step_progress.dart';

/// Shared layout for the three report steps: a header with the step bar, a
/// scrolling body, and a CTA pinned above the keyboard.
class FlowScaffold extends StatelessWidget {
  const FlowScaffold({
    super.key,
    required this.step,
    required this.title,
    required this.subtitle,
    required this.body,
    required this.cta,
    this.leading,
    this.canGoBack = true,
  });

  final int step;
  final String title;
  final String subtitle;
  final Widget body;
  final Widget cta;
  final Widget? leading;
  final bool canGoBack;

  static const totalSteps = 3;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return GestureDetector(
      onTap: () => FocusScope.of(context).unfocus(),
      child: Scaffold(
        body: AuroraBackground(
          intensity: 0.45,
          child: SafeArea(
            child: Column(
              children: [
                Padding(
                  padding: const EdgeInsets.fromLTRB(20, 8, 20, 0),
                  child: Row(
                    children: [
                      leading ??
                          (canGoBack
                              ? CircleIconButton(
                                  icon: Icons.arrow_back_rounded,
                                  tooltip: 'Back',
                                  onTap: () => Navigator.of(context).maybePop(),
                                )
                              : const SizedBox(width: 44)),
                      const SizedBox(width: 18),
                      Expanded(
                        child: StepProgress(step: step, total: totalSteps),
                      ),
                      const SizedBox(width: 62),
                    ],
                  ),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
                    padding: const EdgeInsets.fromLTRB(24, 32, 24, 24),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(title, style: context.text.headlineMedium)
                            .animate()
                            .fadeIn(duration: 450.ms)
                            .slideY(begin: 0.2, curve: AppMotion.emphasized, duration: 550.ms),
                        const SizedBox(height: 8),
                        Text(subtitle, style: context.text.bodyMedium?.copyWith(fontSize: 15))
                            .animate()
                            .fadeIn(delay: 80.ms, duration: 450.ms)
                            .slideY(begin: 0.25, curve: AppMotion.emphasized, duration: 550.ms),
                        const SizedBox(height: 28),
                        body,
                      ],
                    ),
                  ),
                ),
                DecoratedBox(
                  decoration: BoxDecoration(
                    gradient: LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [p.background.withValues(alpha: 0), p.background.withValues(alpha: 0.9)],
                    ),
                  ),
                  child: Padding(padding: const EdgeInsets.fromLTRB(24, 12, 24, 16), child: cta),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// Staggers a column of form children in, 60 ms apart.
extension StaggerX on List<Widget> {
  List<Widget> staggered({int startMs = 140}) => [
    for (final (i, w) in indexed)
      w
          .animate()
          .fadeIn(delay: (startMs + i * 60).ms, duration: 420.ms)
          .slideY(begin: 0.18, delay: (startMs + i * 60).ms, duration: 520.ms, curve: AppMotion.emphasized),
  ];
}

class SectionLabel extends StatelessWidget {
  const SectionLabel(this.text, {super.key, this.trailing});
  final String text;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12, left: 2),
      child: Row(
        children: [
          Text(text.toUpperCase(), style: context.text.labelMedium?.copyWith(letterSpacing: 1.4)),
          const Spacer(),
          ?trailing,
        ],
      ),
    );
  }
}
