import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../feedback/domain/entities/feedback_entry.dart';
import '../../../feedback/presentation/widgets/severity_colors.dart';

class EntryTile extends StatelessWidget {
  const EntryTile({super.key, required this.entry});

  final FeedbackEntry entry;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final sev = entry.severity.color(p);

    return Pressable(
      scale: 0.98,
      semanticLabel: 'Report ${entry.reference}: ${entry.title}',
      onTap: () => _showDetails(context),
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.surface.withValues(alpha: 0.85),
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: p.stroke),
        ),
        child: Row(
          children: [
            Container(
              width: 42,
              height: 42,
              decoration: BoxDecoration(
                color: sev.withValues(alpha: 0.14),
                borderRadius: BorderRadius.circular(AppRadius.sm),
              ),
              child: Icon(entry.category.icon, color: sev, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    entry.title,
                    style: context.text.titleMedium?.copyWith(fontSize: 14.5),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  const SizedBox(height: 3),
                  Text(
                    '${entry.reporter.name} · ${Formatters.relative(entry.createdAt)}',
                    style: context.text.labelMedium?.copyWith(letterSpacing: 0),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
            if (entry.media.isNotEmpty) ...[
              const SizedBox(width: 8),
              Icon(Icons.attach_file_rounded, size: 15, color: p.inkSubtle),
              Text('${entry.media.length}', style: context.text.labelMedium),
            ],
            const SizedBox(width: 4),
            Icon(Icons.chevron_right_rounded, color: p.inkSubtle),
          ],
        ),
      ),
    );
  }

  void _showDetails(BuildContext context) {
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (context) {
        final p = context.palette;
        Widget row(IconData icon, String label, String value) => Padding(
          padding: const EdgeInsets.only(bottom: 14),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Icon(icon, size: 18, color: p.inkSubtle),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label.toUpperCase(),
                      style: context.text.labelMedium?.copyWith(fontSize: 10.5, letterSpacing: 1.2),
                    ),
                    const SizedBox(height: 3),
                    SelectableText(value, style: context.text.bodyLarge?.copyWith(fontSize: 14.5)),
                  ],
                ),
              ),
            ],
          ),
        );

        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.7,
          maxChildSize: 0.94,
          builder: (context, scroll) => ListView(
            controller: scroll,
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 32),
            children: [
              Row(
                children: [
                  Expanded(child: Text(entry.title, style: context.text.titleLarge)),
                  IconButton(
                    tooltip: 'Copy reference',
                    icon: const Icon(Icons.copy_rounded, size: 18),
                    onPressed: () => Clipboard.setData(ClipboardData(text: entry.reference)),
                  ),
                ],
              ),
              Text(
                '${entry.reference} · ${entry.category.label} · ${entry.severity.label}',
                style: context.text.labelMedium?.copyWith(letterSpacing: 0.3, color: entry.severity.color(p)),
              ),
              const SizedBox(height: 20),
              row(Icons.notes_rounded, 'Description', entry.description),
              row(
                Icons.person_rounded,
                'Reporter',
                '${entry.reporter.name}\n${entry.reporter.email}\n${entry.reporter.phone}',
              ),
              row(Icons.smartphone_rounded, 'Device', entry.deviceSummary),
              row(Icons.schedule_rounded, 'Submitted', Formatters.dateTime(entry.createdAt)),
              if (entry.media.isNotEmpty)
                row(
                  Icons.perm_media_rounded,
                  'Media',
                  entry.media.map((m) => '${m.relativePath}  (${Formatters.bytes(m.sizeBytes)})').join('\n'),
                ),
            ],
          ),
        );
      },
    );
  }
}
