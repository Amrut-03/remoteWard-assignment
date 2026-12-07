import 'dart:io';

import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/utils/formatters.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/entities/media.dart';

class MediaTile extends StatelessWidget {
  const MediaTile({super.key, required this.media, required this.onRemove, required this.onOpen});

  final StagedMedia media;
  final VoidCallback onRemove;
  final VoidCallback onOpen;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final isVideo = media.kind == MediaKind.video;

    return Pressable(
          onTap: onOpen,
          semanticLabel: isVideo ? 'Preview video' : 'Preview image',
          child: Stack(
            fit: StackFit.expand,
            children: [
              Hero(
                tag: 'media-${media.id}',
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(AppRadius.md),
                  child: isVideo
                      ? _VideoPlaceholder(media: media)
                      : Image.file(
                          File(media.path),
                          fit: BoxFit.cover,
                          // Decode at tile size, not full resolution: a grid of six 12 MP
                          // photos would otherwise use hundreds of MB.
                          cacheWidth: 360,
                          errorBuilder: (_, _, _) => ColoredBox(
                            color: p.surfaceRaised,
                            child: Icon(Icons.broken_image_rounded, color: p.inkSubtle),
                          ),
                        ),
                ),
              ),
              // Bottom shade so the size label stays readable on bright photos.
              Positioned.fill(
                child: IgnorePointer(
                  child: DecoratedBox(
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      gradient: LinearGradient(
                        begin: Alignment.center,
                        end: Alignment.bottomCenter,
                        colors: [Colors.transparent, Colors.black.withValues(alpha: 0.55)],
                      ),
                    ),
                  ),
                ),
              ),
              Positioned(
                left: 8,
                bottom: 7,
                child: Row(
                  children: [
                    Icon(isVideo ? Icons.videocam_rounded : Icons.image_rounded, size: 13, color: Colors.white),
                    const SizedBox(width: 4),
                    Text(
                      Formatters.bytes(media.sizeBytes),
                      style: context.text.labelMedium?.copyWith(color: Colors.white, fontSize: 10.5, letterSpacing: 0),
                    ),
                  ],
                ),
              ),
              Positioned(
                top: 6,
                right: 6,
                child: Pressable(
                  onTap: onRemove,
                  scale: 0.85,
                  semanticLabel: 'Remove attachment',
                  child: Container(
                    width: 26,
                    height: 26,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.black.withValues(alpha: 0.55),
                      border: Border.all(color: Colors.white24),
                    ),
                    child: const Icon(Icons.close_rounded, size: 15, color: Colors.white),
                  ),
                ),
              ),
            ],
          ),
        )
        .animate()
        .scale(begin: const Offset(0.6, 0.6), duration: 420.ms, curve: AppMotion.spring)
        .fadeIn(duration: 250.ms);
  }
}

class _VideoPlaceholder extends StatelessWidget {
  const _VideoPlaceholder({required this.media});
  final StagedMedia media;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [p.brandGradient.first.withValues(alpha: 0.85), p.brandGradient.last.withValues(alpha: 0.6)],
        ),
      ),
      child: Center(
        child: Container(
          width: 40,
          height: 40,
          decoration: BoxDecoration(shape: BoxShape.circle, color: Colors.white.withValues(alpha: 0.22)),
          child: const Icon(Icons.play_arrow_rounded, color: Colors.white, size: 26),
        ),
      ),
    );
  }
}

/// The "+" tile at the end of the grid.
class AddMediaTile extends StatelessWidget {
  const AddMediaTile({super.key, required this.onTap, required this.busy});

  final VoidCallback onTap;
  final bool busy;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Pressable(
      onTap: busy ? null : onTap,
      semanticLabel: 'Add attachment',
      child: CustomPaint(
        painter: _DashedBorderPainter(color: p.accent.withValues(alpha: 0.6), radius: AppRadius.md),
        child: Container(
          decoration: BoxDecoration(
            color: p.accentSoft.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(AppRadius.md),
          ),
          child: Center(
            child: busy
                ? const SizedBox.square(dimension: 22, child: CircularProgressIndicator(strokeWidth: 2.2))
                : Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(Icons.add_rounded, color: p.accent, size: 28),
                      const SizedBox(height: 2),
                      Text('Add', style: context.text.labelMedium?.copyWith(color: p.accent)),
                    ],
                  ),
          ),
        ),
      ),
    );
  }
}

class _DashedBorderPainter extends CustomPainter {
  _DashedBorderPainter({required this.color, required this.radius});

  final Color color;
  final double radius;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.4;
    final path = Path()..addRRect(RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(radius)));
    const dash = 6.0;
    const gap = 5.0;
    for (final metric in path.computeMetrics()) {
      for (var d = 0.0; d < metric.length; d += dash + gap) {
        canvas.drawPath(metric.extractPath(d, d + dash), paint);
      }
    }
  }

  @override
  bool shouldRepaint(_DashedBorderPainter old) => old.color != color;
}
