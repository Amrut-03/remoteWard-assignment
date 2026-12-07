import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';

import '../../../../core/widgets/aurora_background.dart';
import '../../../../core/widgets/brand_mark.dart';

/// Shown only while the first auth state is resolving, usually a few hundred ms.
/// The brand mark is a Hero, so it glides into the login header after.
class SplashPage extends StatelessWidget {
  const SplashPage({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: AuroraBackground(
        child: Center(
          child: const BrandMark(size: 76)
              .animate(onPlay: (c) => c.repeat(reverse: true))
              .scaleXY(begin: 0.94, end: 1.04, duration: 900.ms, curve: Curves.easeInOut),
        ),
      ),
    );
  }
}
