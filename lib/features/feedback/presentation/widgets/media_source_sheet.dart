import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/pressable.dart';
import '../../data/media_picker.dart';

Future<MediaSource?> showMediaSourceSheet(BuildContext context) {
  return showModalBottomSheet<MediaSource>(context: context, builder: (context) => const _MediaSourceSheet());
}

class _MediaSourceSheet extends StatelessWidget {
  const _MediaSourceSheet();

  @override
  Widget build(BuildContext context) {
    final options = [
      (MediaSource.gallery, Icons.photo_library_rounded, 'Choose from gallery', 'Screenshots, photos or videos'),
      (MediaSource.cameraPhoto, Icons.photo_camera_rounded, 'Take a photo', 'Capture the issue right now'),
      (MediaSource.cameraVideo, Icons.videocam_rounded, 'Record a video', 'Up to 60 seconds'),
    ];
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(20, 0, 20, 16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.only(left: 4, bottom: 16),
              child: Text('Add attachment', style: context.text.titleLarge),
            ),
            for (final (i, (source, icon, title, subtitle)) in options.indexed)
              Padding(
                    padding: const EdgeInsets.only(bottom: 10),
                    child: _Option(
                      icon: icon,
                      title: title,
                      subtitle: subtitle,
                      onTap: () => Navigator.of(context).pop(source),
                    ),
                  )
                  .animate()
                  .fadeIn(delay: (60 * i).ms, duration: 300.ms)
                  .slideY(begin: 0.3, delay: (60 * i).ms, curve: AppMotion.emphasized),
          ],
        ),
      ),
    );
  }
}

class _Option extends StatelessWidget {
  const _Option({required this.icon, required this.title, required this.subtitle, required this.onTap});

  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: onTap,
      scale: 0.98,
      semanticLabel: title,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: p.surfaceRaised,
          borderRadius: BorderRadius.circular(AppRadius.md),
          border: Border.all(color: p.stroke),
        ),
        child: Row(
          children: [
            Container(
              width: 46,
              height: 46,
              decoration: BoxDecoration(borderRadius: BorderRadius.circular(AppRadius.sm), gradient: p.brand),
              child: Icon(icon, color: Colors.white, size: 22),
            ),
            const SizedBox(width: 14),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(title, style: context.text.titleMedium),
                  const SizedBox(height: 2),
                  Text(subtitle, style: context.text.bodyMedium?.copyWith(fontSize: 13)),
                ],
              ),
            ),
            Icon(Icons.chevron_right_rounded, color: p.inkSubtle),
          ],
        ),
      ),
    );
  }
}
