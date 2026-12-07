import 'package:flutter/material.dart';

import '../theme/fieldnote_palette.dart';

enum ToastTone { info, success, error }

abstract final class AppToast {
  static void show(BuildContext context, String message, {ToastTone tone = ToastTone.info}) {
    final palette = context.palette;
    final (icon, color) = switch (tone) {
      ToastTone.success => (Icons.check_circle_rounded, palette.success),
      ToastTone.error => (Icons.error_rounded, palette.danger),
      ToastTone.info => (Icons.info_rounded, palette.accent),
    };
    ScaffoldMessenger.of(context)
      ..hideCurrentSnackBar()
      ..showSnackBar(
        SnackBar(
          margin: const EdgeInsets.fromLTRB(16, 0, 16, 16),
          content: Row(
            children: [
              Icon(icon, color: color, size: 20),
              const SizedBox(width: 12),
              Expanded(child: Text(message)),
            ],
          ),
        ),
      );
  }
}
