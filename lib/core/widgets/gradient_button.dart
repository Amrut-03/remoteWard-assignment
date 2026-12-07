import 'package:flutter/material.dart';

import '../theme/app_theme.dart';
import '../theme/fieldnote_palette.dart';
import 'pressable.dart';

/// Primary CTA. While loading it shrinks into a circle with a spinner, so the
/// button itself shows that work is happening instead of a separate overlay.
class GradientButton extends StatelessWidget {
  const GradientButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.loading = false,
    this.expand = true,
  });

  final String label;
  final VoidCallback? onPressed;
  final IconData? icon;
  final bool loading;
  final bool expand;

  static const height = 58.0;

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final enabled = onPressed != null && !loading;

    return LayoutBuilder(
      builder: (context, constraints) {
        final fullWidth = expand ? constraints.maxWidth : null;
        return Center(
          child: Pressable(
            onTap: enabled ? onPressed : null,
            semanticLabel: label,
            child: AnimatedContainer(
              duration: AppMotion.medium,
              curve: AppMotion.emphasized,
              height: height,
              width: loading ? height : fullWidth,
              padding: loading ? EdgeInsets.zero : const EdgeInsets.symmetric(horizontal: 28),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(AppRadius.pill),
                gradient: enabled || loading ? palette.brand : null,
                color: enabled || loading ? null : palette.surfaceRaised,
                boxShadow: enabled
                    ? [
                        BoxShadow(
                          color: palette.accent.withValues(alpha: 0.38),
                          blurRadius: 28,
                          spreadRadius: -6,
                          offset: const Offset(0, 12),
                        ),
                      ]
                    : const [],
              ),
              child: AnimatedSwitcher(
                duration: AppMotion.fast,
                child: loading
                    ? const SizedBox.square(
                        key: ValueKey('loading'),
                        dimension: 22,
                        child: CircularProgressIndicator(strokeWidth: 2.4, color: Colors.white),
                      )
                    : Row(
                        key: const ValueKey('label'),
                        mainAxisSize: MainAxisSize.min,
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Flexible(
                            child: Text(
                              label,
                              overflow: TextOverflow.fade,
                              softWrap: false,
                              style: context.text.labelLarge?.copyWith(
                                color: enabled ? Colors.white : palette.inkSubtle,
                              ),
                            ),
                          ),
                          if (icon != null) ...[
                            const SizedBox(width: 10),
                            Icon(icon, size: 20, color: enabled ? Colors.white : palette.inkSubtle),
                          ],
                        ],
                      ),
              ),
            ),
          ),
        );
      },
    );
  }
}
