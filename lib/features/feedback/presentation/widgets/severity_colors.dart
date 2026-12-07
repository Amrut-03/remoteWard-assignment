import 'package:flutter/material.dart';

import '../../../../core/theme/fieldnote_palette.dart';
import '../../domain/entities/issue.dart';

extension SeverityColor on Severity {
  Color color(FieldnotePalette p) => switch (this) {
    Severity.low => p.success,
    Severity.medium => p.warning,
    Severity.high => const Color(0xFFFB923C),
    Severity.critical => p.danger,
  };
}
