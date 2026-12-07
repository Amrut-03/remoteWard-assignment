import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/pressable.dart';
import '../../domain/entities/issue.dart';

class CategorySelector extends StatelessWidget {
  const CategorySelector({super.key, required this.selected, required this.onSelected, this.hasError = false});

  final IssueCategory? selected;
  final ValueChanged<IssueCategory> onSelected;
  final bool hasError;

  @override
  Widget build(BuildContext context) {
    return Wrap(
      spacing: 10,
      runSpacing: 10,
      children: [
        for (final c in IssueCategory.values)
          _CategoryChip(category: c, selected: c == selected, hasError: hasError, onTap: () => onSelected(c)),
      ],
    );
  }
}

class _CategoryChip extends StatelessWidget {
  const _CategoryChip({required this.category, required this.selected, required this.hasError, required this.onTap});

  final IssueCategory category;
  final bool selected;
  final bool hasError;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    final fg = selected ? Colors.white : p.ink;
    return Semantics(
      selected: selected,
      child: Pressable(
        onTap: onTap,
        semanticLabel: category.label,
        child: AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.emphasized,
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 11),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.pill),
            gradient: selected ? p.brand : null,
            color: selected ? null : p.surfaceRaised.withValues(alpha: 0.75),
            border: Border.all(
              color: selected
                  ? Colors.transparent
                  : hasError
                  ? p.danger.withValues(alpha: 0.6)
                  : p.stroke,
            ),
            boxShadow: selected
                ? [
                    BoxShadow(
                      color: p.accent.withValues(alpha: 0.35),
                      blurRadius: 18,
                      spreadRadius: -6,
                      offset: const Offset(0, 6),
                    ),
                  ]
                : const [],
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              AnimatedSwitcher(
                duration: AppMotion.fast,
                transitionBuilder: (child, a) => ScaleTransition(scale: a, child: child),
                child: Icon(
                  selected ? Icons.check_rounded : category.icon,
                  key: ValueKey(selected),
                  size: 17,
                  color: selected ? fg : p.inkMuted,
                ),
              ),
              const SizedBox(width: 8),
              Text(category.label, style: context.text.labelLarge?.copyWith(color: fg, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
