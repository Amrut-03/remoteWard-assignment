import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../bloc/console_bloc.dart';

class ExportCard extends StatelessWidget {
  const ExportCard({super.key, required this.count, required this.status, required this.onExport});

  final int count;
  final ExportStatus status;
  final VoidCallback onExport;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final busy = status == ExportStatus.verifying || status == ExportStatus.exporting;

    final label = switch (status) {
      ExportStatus.verifying => 'Waiting for verification…',
      ExportStatus.exporting => 'Writing CSV…',
      _ => count == 0 ? 'Nothing to export yet' : 'Export $count report${count == 1 ? '' : 's'}',
    };

    // Gradient hairline border: a gradient container with the card on top, inset 1px.
    return Container(
      padding: const EdgeInsets.all(1.2),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(AppRadius.lg),
        gradient: LinearGradient(colors: [for (final c in p.brandGradient) c.withValues(alpha: 0.7)]),
      ),
      child: Container(
        padding: const EdgeInsets.all(20),
        decoration: BoxDecoration(
          color: p.surface.withValues(alpha: 0.92),
          borderRadius: BorderRadius.circular(AppRadius.lg - 1),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  width: 44,
                  height: 44,
                  decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.sm), color: p.accentSoft),
                  child: Icon(Icons.table_view_rounded, color: p.accent),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Export to CSV', style: context.text.titleMedium),
                      const SizedBox(height: 2),
                      Text(
                        'Saved to Download/Fieldnote/Exports',
                        style: context.text.bodyMedium?.copyWith(fontSize: 13),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Icon(Icons.fingerprint_rounded, size: 16, color: p.inkSubtle),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    'Needs your fingerprint or screen lock every time',
                    style: context.text.labelMedium?.copyWith(letterSpacing: 0, color: p.inkSubtle),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            GradientButton(
              label: label,
              icon: busy ? null : Icons.fingerprint_rounded,
              loading: status == ExportStatus.exporting,
              onPressed: count == 0 || busy ? null : onExport,
            ),
          ],
        ),
      ),
    );
  }
}
