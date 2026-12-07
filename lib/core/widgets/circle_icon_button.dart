import 'package:flutter/material.dart';

import '../theme/fieldnote_palette.dart';
import 'pressable.dart';

class CircleIconButton extends StatelessWidget {
  const CircleIconButton({
    super.key,
    required this.icon,
    required this.onTap,
    required this.tooltip,
    this.size = 44,
    this.badge,
  });

  final IconData icon;
  final VoidCallback? onTap;
  final String tooltip;
  final double size;
  final Widget? badge;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    return Tooltip(
      message: tooltip,
      child: Pressable(
        onTap: onTap,
        semanticLabel: tooltip,
        scale: 0.9,
        child: Stack(
          clipBehavior: Clip.none,
          children: [
            Container(
              width: size,
              height: size,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: palette.surfaceRaised.withValues(alpha: 0.8),
                border: Border.all(color: palette.stroke),
              ),
              child: Icon(icon, size: size * 0.45, color: palette.ink),
            ),
            if (badge != null) Positioned(right: -2, top: -2, child: badge!),
          ],
        ),
      ),
    );
  }
}
