import 'package:flutter/material.dart';

enum IssueCategory {
  crash('Crash', Icons.flash_on_rounded),
  ui('UI glitch', Icons.auto_awesome_mosaic_rounded),
  performance('Slow', Icons.speed_rounded),
  functional('Not working', Icons.block_rounded),
  content('Wrong content', Icons.text_snippet_rounded),
  other('Other', Icons.more_horiz_rounded);

  const IssueCategory(this.label, this.icon);
  final String label;
  final IconData icon;

  static IssueCategory parse(String raw) =>
      IssueCategory.values.firstWhere((c) => c.name == raw, orElse: () => IssueCategory.other);
}

enum Severity {
  low('Low', 'Cosmetic, has a workaround'),
  medium('Medium', 'Annoying, slows people down'),
  high('High', 'Blocks a key task'),
  critical('Critical', 'Crash or data loss');

  const Severity(this.label, this.hint);
  final String label;
  final String hint;

  static Severity parse(String raw) => Severity.values.firstWhere((s) => s.name == raw, orElse: () => Severity.medium);
}
