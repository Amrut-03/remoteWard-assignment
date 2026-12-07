import 'package:flutter/material.dart';

import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/pressable.dart';
import '../../../auth/domain/device_owner.dart';

/// The owner's Google photo inside a gradient ring. Falls back to initials when
/// offline or when there is no photo.
class OwnerAvatar extends StatelessWidget {
  const OwnerAvatar({super.key, required this.owner, this.size = 44, this.onTap});

  final DeviceOwner owner;
  final double size;
  final VoidCallback? onTap;

  static const heroTag = 'owner-avatar';

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final initials = Center(
      child: Text(
        owner.initials,
        style: context.text.labelLarge?.copyWith(color: p.ink, fontSize: size * 0.32),
      ),
    );

    final avatar = Hero(
      tag: heroTag,
      child: Container(
        width: size,
        height: size,
        padding: const EdgeInsets.all(2),
        decoration: BoxDecoration(shape: BoxShape.circle, gradient: p.brand),
        child: Container(
          decoration: BoxDecoration(shape: BoxShape.circle, color: p.surfaceRaised),
          clipBehavior: Clip.antiAlias,
          child: owner.photoUrl == null
              ? initials
              : Image.network(owner.photoUrl!, fit: BoxFit.cover, errorBuilder: (_, _, _) => initials),
        ),
      ),
    );

    if (onTap == null) return avatar;
    return Tooltip(
      message: 'Owner console',
      child: Pressable(onTap: onTap, scale: 0.9, semanticLabel: 'Open owner console', child: avatar),
    );
  }
}
