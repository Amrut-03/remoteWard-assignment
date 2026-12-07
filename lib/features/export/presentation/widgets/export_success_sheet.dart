import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../domain/export_repository.dart';

Future<void> showExportSuccessSheet(BuildContext context, ExportResult result, {required VoidCallback onOpen}) {
  return showModalBottomSheet<void>(
    context: context,
    builder: (context) {
      final p = context.palette;
      return SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(24, 0, 24, 20),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 64,
                height: 64,
                decoration: BoxDecoration(shape: BoxShape.circle, color: p.success.withValues(alpha: 0.15)),
                child: Icon(Icons.download_done_rounded, color: p.success, size: 32),
              ).animate().scale(duration: 500.ms, curve: AppMotion.spring),
              const SizedBox(height: 16),
              Text('Export ready', style: context.text.titleLarge),
              const SizedBox(height: 6),
              Text(
                '${result.entryCount} report${result.entryCount == 1 ? '' : 's'} written to your Downloads.',
                style: context.text.bodyMedium,
                textAlign: TextAlign.center,
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(14),
                decoration: BoxDecoration(
                  color: p.surfaceRaised,
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  border: Border.all(color: p.stroke),
                ),
                child: Row(
                  children: [
                    Icon(Icons.description_rounded, color: p.accent),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(result.fileName, style: context.text.titleMedium?.copyWith(fontSize: 14)),
                          const SizedBox(height: 2),
                          Text(
                            result.relativePath,
                            style: context.text.labelMedium?.copyWith(letterSpacing: 0),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 20),
              GradientButton(
                label: 'Open file',
                icon: Icons.open_in_new_rounded,
                onPressed: () {
                  Navigator.of(context).pop();
                  onOpen();
                },
              ),
              const SizedBox(height: 8),
              TextButton(onPressed: () => Navigator.of(context).pop(), child: const Text('Done')),
            ],
          ),
        ),
      );
    },
  );
}
