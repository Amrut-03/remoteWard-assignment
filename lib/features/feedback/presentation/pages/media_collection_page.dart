import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../../core/widgets/pressable.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/flow_scaffold.dart';
import '../widgets/media_source_sheet.dart';
import '../widgets/media_tile.dart';
import '../widgets/severity_colors.dart';
import 'media_preview_page.dart';

/// Step 3: screenshots and recordings. Optional, so submit is always enabled.
class MediaCollectionPage extends StatelessWidget {
  const MediaCollectionPage({super.key});

  Future<void> _add(BuildContext context) async {
    final bloc = context.read<FeedbackFlowBloc>();
    final source = await showMediaSourceSheet(context);
    if (source != null) bloc.add(MediaAddRequested(source));
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<FeedbackFlowBloc>();

    return BlocBuilder<FeedbackFlowBloc, FeedbackFlowState>(
      buildWhen: (a, b) => a.media != b.media || a.isPickingMedia != b.isPickingMedia || a.submission != b.submission,
      builder: (context, state) {
        return PopScope(
          // Don't let a back gesture interrupt a save halfway through.
          canPop: !state.isSubmitting,
          child: FlowScaffold(
            step: 3,
            title: 'Show us the problem',
            subtitle: 'A screenshot or short screen recording is worth a thousand words. Optional, but it helps.',
            canGoBack: !state.isSubmitting,
            cta: GradientButton(
              label: state.media.isEmpty ? 'Submit without media' : 'Submit report',
              icon: Icons.send_rounded,
              loading: state.isSubmitting,
              onPressed: () => bloc.add(const FeedbackSubmitted()),
            ),
            body: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const _SummaryCard(),
                const SizedBox(height: 24),
                SectionLabel(
                  'Attachments',
                  trailing: AnimatedSwitcher(
                    duration: AppMotion.fast,
                    child: Text(
                      state.media.isEmpty
                          ? 'Up to ${FeedbackFlowBloc.maxAttachments}'
                          : '${state.media.length}/${FeedbackFlowBloc.maxAttachments} · ${Formatters.bytes(state.totalMediaBytes)}',
                      key: ValueKey(state.media.length),
                      style: context.text.labelMedium?.copyWith(letterSpacing: 0),
                    ),
                  ),
                ),
                AnimatedSwitcher(
                  duration: AppMotion.medium,
                  switchInCurve: AppMotion.emphasized,
                  child: state.media.isEmpty
                      ? _EmptyDropZone(
                          key: const ValueKey('empty'),
                          busy: state.isPickingMedia,
                          onTap: () => _add(context),
                        )
                      : GridView.count(
                          key: const ValueKey('grid'),
                          crossAxisCount: 3,
                          mainAxisSpacing: 10,
                          crossAxisSpacing: 10,
                          shrinkWrap: true,
                          physics: const NeverScrollableScrollPhysics(),
                          children: [
                            for (final m in state.media)
                              MediaTile(
                                key: ValueKey(m.id),
                                media: m,
                                onRemove: () => bloc.add(MediaRemoved(m.id)),
                                onOpen: () => Navigator.of(context).push(MediaPreviewPage.route(m)),
                              ),
                            if (state.canAddMore) AddMediaTile(busy: state.isPickingMedia, onTap: () => _add(context)),
                          ],
                        ),
                ),
              ].staggered(),
            ),
          ),
        );
      },
    );
  }
}

/// A recap of steps 1 and 2, so the reporter can check before sending.
class _SummaryCard extends StatelessWidget {
  const _SummaryCard();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final s = context.read<FeedbackFlowBloc>().state;
    final sevColor = s.severity.color(p);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: p.surfaceRaised.withValues(alpha: 0.7),
        borderRadius: BorderRadius.circular(AppRadius.lg),
        border: Border.all(color: p.stroke),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              if (s.category != null) ...[
                Icon(s.category!.icon, size: 16, color: p.inkMuted),
                const SizedBox(width: 6),
                Text(s.category!.label, style: context.text.labelMedium?.copyWith(letterSpacing: 0)),
                const SizedBox(width: 10),
              ],
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
                decoration: BoxDecoration(
                  color: sevColor.withValues(alpha: 0.16),
                  borderRadius: BorderRadius.circular(AppRadius.pill),
                ),
                child: Text(
                  s.severity.label.toUpperCase(),
                  style: context.text.labelMedium?.copyWith(color: sevColor, fontSize: 10, letterSpacing: 1),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Text(s.title.trim(), style: context.text.titleMedium, maxLines: 2, overflow: TextOverflow.ellipsis),
          const SizedBox(height: 4),
          Text(
            s.description.trim(),
            style: context.text.bodyMedium?.copyWith(fontSize: 13),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          const SizedBox(height: 12),
          Divider(color: p.stroke),
          const SizedBox(height: 10),
          Row(
            children: [
              Icon(Icons.person_rounded, size: 15, color: p.inkSubtle),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  '${s.name.trim()} · ${s.email.trim()}',
                  style: context.text.labelMedium?.copyWith(letterSpacing: 0),
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _EmptyDropZone extends StatelessWidget {
  const _EmptyDropZone({super.key, required this.onTap, required this.busy});

  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: busy ? null : onTap,
      scale: 0.98,
      semanticLabel: 'Add screenshots or video',
      child: Container(
        width: double.infinity,
        padding: const EdgeInsets.symmetric(vertical: 32, horizontal: 20),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(AppRadius.lg),
          color: p.accentSoft.withValues(alpha: 0.45),
          border: Border.all(color: p.accent.withValues(alpha: 0.35)),
        ),
        child: Column(
          children: [
            SizedBox(
                  height: 64,
                  width: 120,
                  child: Stack(
                    alignment: Alignment.center,
                    children: [
                      for (final (i, (icon, dx, angle)) in [
                        (Icons.image_rounded, -34.0, -0.22),
                        (Icons.videocam_rounded, 34.0, 0.22),
                        (Icons.add_photo_alternate_rounded, 0.0, 0.0),
                      ].indexed)
                        Transform.translate(
                          offset: Offset(dx, i == 2 ? 0 : 6),
                          child: Transform.rotate(
                            angle: angle,
                            child: Container(
                              width: 52,
                              height: 52,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(AppRadius.sm),
                                gradient: i == 2 ? p.brand : null,
                                color: i == 2 ? null : p.surfaceRaised,
                                border: Border.all(color: p.stroke),
                              ),
                              child: Icon(icon, color: i == 2 ? Colors.white : p.inkMuted, size: 24),
                            ),
                          ),
                        ),
                    ],
                  ),
                )
                .animate(onPlay: (c) => c.repeat(reverse: true))
                .moveY(begin: 0, end: -4, duration: 1600.ms, curve: Curves.easeInOut),
            const SizedBox(height: 16),
            if (busy)
              const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.2))
            else ...[
              Text('Add screenshots or video', style: context.text.titleMedium),
              const SizedBox(height: 4),
              Text('Gallery, camera or a quick recording', style: context.text.bodyMedium?.copyWith(fontSize: 13)),
            ],
          ],
        ),
      ),
    );
  }
}
