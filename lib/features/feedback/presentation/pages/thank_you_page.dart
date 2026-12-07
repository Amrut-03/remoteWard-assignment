import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/config/env.dart';
import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/aurora_background.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/pressable.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/countdown_ring.dart';
import '../widgets/success_burst.dart';

/// Step 5: confirmation, then an automatic return to a blank form for the next
/// reporter. The reference is copyable, so the reporter can quote it later.
class ThankYouPage extends StatelessWidget {
  const ThankYouPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final entry = context.select((FeedbackFlowBloc b) => b.state.lastSubmitted);
    final firstName = entry?.reporter.name.trim().split(' ').first ?? '';
    void reset() => context.read<FeedbackFlowBloc>().add(const FlowReset());

    return PopScope(
      // Back here would reopen a report that is already submitted.
      canPop: false,
      child: Scaffold(
        body: AuroraBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                children: [
                  const Spacer(flex: 3),
                  const SuccessBurst(size: 200),
                  const SizedBox(height: 12),
                  Text(
                    firstName.isEmpty ? 'Thank you!' : 'Thanks, $firstName!',
                    style: context.text.displaySmall,
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 550.ms, duration: 500.ms).slideY(begin: 0.3, curve: AppMotion.emphasized),
                  const SizedBox(height: 10),
                  Text(
                    'Your report is in, and the team can see exactly what you saw.',
                    style: context.text.bodyMedium?.copyWith(fontSize: 15),
                    textAlign: TextAlign.center,
                  ).animate().fadeIn(delay: 650.ms, duration: 500.ms).slideY(begin: 0.3, curve: AppMotion.emphasized),
                  const SizedBox(height: 24),
                  if (entry != null)
                    _ReferencePill(reference: entry.reference, mediaCount: entry.media.length)
                        .animate()
                        .fadeIn(delay: 800.ms)
                        .scale(begin: const Offset(0.9, 0.9), delay: 800.ms, curve: AppMotion.spring),
                  const Spacer(flex: 4),
                  Row(
                    children: [
                      CountdownRing(
                        duration: const Duration(seconds: Env.thankYouRedirectSeconds),
                        onComplete: reset,
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        child: Text(
                          'Starting a fresh report for the next person…',
                          style: context.text.bodyMedium?.copyWith(fontSize: 13, color: p.inkMuted),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 1000.ms),
                  const SizedBox(height: 16),
                  GradientButton(
                    label: 'Next report now',
                    icon: Icons.add_rounded,
                    onPressed: reset,
                  ).animate().fadeIn(delay: 1100.ms).slideY(begin: 0.4, delay: 1100.ms, curve: AppMotion.emphasized),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _ReferencePill extends StatelessWidget {
  const _ReferencePill({required this.reference, required this.mediaCount});

  final String reference;
  final int mediaCount;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      semanticLabel: 'Copy reference $reference',
      onTap: () async {
        await Clipboard.setData(ClipboardData(text: reference));
        if (context.mounted) AppToast.show(context, 'Reference copied', tone: ToastTone.success);
      },
      child: Container(
        padding: const EdgeInsets.fromLTRB(18, 12, 14, 12),
        decoration: BoxDecoration(
          color: p.surfaceRaised.withValues(alpha: 0.8),
          borderRadius: BorderRadius.circular(AppRadius.pill),
          border: Border.all(color: p.stroke),
        ),
        child: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('REF', style: context.text.labelMedium?.copyWith(letterSpacing: 1.4)),
            const SizedBox(width: 10),
            Text(
              reference,
              style: context.text.titleMedium?.copyWith(
                letterSpacing: 1.2,
                fontFeatures: const [FontFeature.tabularFigures()],
              ),
            ),
            if (mediaCount > 0) ...[
              const SizedBox(width: 10),
              Icon(Icons.attach_file_rounded, size: 15, color: p.inkMuted),
              Text('$mediaCount', style: context.text.labelMedium),
            ],
            const SizedBox(width: 10),
            Icon(Icons.copy_rounded, size: 16, color: p.accent),
          ],
        ),
      ),
    );
  }
}
