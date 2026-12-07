import 'package:flutter/material.dart';
import 'package:flutter_animate/flutter_animate.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/app_toast.dart';
import '../../../../core/widgets/aurora_background.dart';
import '../../../../core/widgets/brand_mark.dart';
import '../bloc/auth_bloc.dart';
import '../widgets/floating_cards_illustration.dart';
import '../widgets/google_sign_in_button.dart';

class LoginPage extends StatelessWidget {
  const LoginPage({super.key});

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return BlocListener<AuthBloc, AuthState>(
      listenWhen: (prev, next) => next.failure != null && prev.failure != next.failure,
      listener: (context, state) {
        AppToast.show(context, state.failure!.message, tone: ToastTone.error);
        context.read<AuthBloc>().add(const AuthFailureShown());
      },
      child: Scaffold(
        body: AuroraBackground(
          child: SafeArea(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      const BrandMark(size: 40),
                      const SizedBox(width: 12),
                      Text('Fieldnote', style: context.text.titleLarge),
                    ],
                  ).animate().fadeIn(duration: 500.ms).slideX(begin: -0.1, curve: AppMotion.emphasized),
                  const Expanded(child: FloatingCardsIllustration()),
                  Text('Every bug report,\nbeautifully captured.', style: context.text.displaySmall)
                      .animate()
                      .fadeIn(delay: 500.ms, duration: 600.ms)
                      .slideY(begin: 0.25, curve: AppMotion.emphasized, duration: 700.ms),
                  const SizedBox(height: 12),
                  Text(
                    'Hand the phone to anyone. They describe the issue, attach screenshots or a clip, and you export everything as a clean CSV.',
                    style: context.text.bodyMedium?.copyWith(fontSize: 15),
                  ).animate().fadeIn(delay: 650.ms, duration: 600.ms).slideY(begin: 0.3, curve: AppMotion.emphasized),
                  const SizedBox(height: 32),
                  BlocSelector<AuthBloc, AuthState, bool>(
                    selector: (s) => s.isSigningIn,
                    builder: (context, busy) => GoogleSignInButton(
                      loading: busy,
                      onPressed: () => context.read<AuthBloc>().add(const AuthGoogleSignInPressed()),
                    ),
                  ).animate().fadeIn(delay: 800.ms, duration: 500.ms).slideY(begin: 0.4, curve: AppMotion.emphasized),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.lock_rounded, size: 14, color: p.inkSubtle),
                      const SizedBox(width: 6),
                      Flexible(
                        child: Text(
                          'Owner access only · Stored encrypted on this device',
                          style: context.text.labelMedium?.copyWith(color: p.inkSubtle, letterSpacing: 0),
                        ),
                      ),
                    ],
                  ).animate().fadeIn(delay: 1000.ms),
                  const SizedBox(height: 16),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
