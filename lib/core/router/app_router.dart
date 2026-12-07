import 'dart:async';

import 'package:flutter/material.dart';
import 'package:go_router/go_router.dart';

import '../../features/auth/presentation/bloc/auth_bloc.dart';
import '../../features/auth/presentation/pages/login_page.dart';
import '../../features/auth/presentation/pages/splash_page.dart';
import '../../features/export/presentation/pages/console_page.dart';
import '../../features/feedback/presentation/pages/issue_details_page.dart';
import '../../features/feedback/presentation/pages/media_collection_page.dart';
import '../../features/feedback/presentation/pages/reporter_details_page.dart';
import '../../features/feedback/presentation/pages/thank_you_page.dart';
import '../theme/app_theme.dart';
import 'routes.dart';

/// Auth decides where the app can go; the router just applies it. Every
/// [AuthBloc] state change re-runs [redirect], so signing out from anywhere
/// lands on login, and a restored session skips it.
GoRouter buildRouter(AuthBloc auth) {
  return GoRouter(
    initialLocation: Routes.splash,
    refreshListenable: _StreamListenable(auth.stream),
    redirect: (context, state) {
      final status = auth.state.status;
      final at = state.matchedLocation;

      return switch (status) {
        AuthStatus.unknown => at == Routes.splash ? null : Routes.splash,
        AuthStatus.unauthenticated => at == Routes.login ? null : Routes.login,
        AuthStatus.authenticated => (at == Routes.splash || at == Routes.login) ? Routes.details : null,
      };
    },
    routes: [
      GoRoute(path: Routes.splash, pageBuilder: (_, s) => _fade(s, const SplashPage())),
      GoRoute(path: Routes.login, pageBuilder: (_, s) => _fade(s, const LoginPage())),
      GoRoute(path: Routes.details, pageBuilder: (_, s) => _fade(s, const ReporterDetailsPage())),
      GoRoute(path: Routes.issue, pageBuilder: (_, s) => _sharedAxis(s, const IssueDetailsPage())),
      GoRoute(path: Routes.media, pageBuilder: (_, s) => _sharedAxis(s, const MediaCollectionPage())),
      GoRoute(path: Routes.done, pageBuilder: (_, s) => _zoom(s, const ThankYouPage())),
      GoRoute(path: Routes.console, pageBuilder: (_, s) => _slideUp(s, const ConsolePage())),
    ],
  );
}

/// Material "shared axis X": the new page slides in a little and fades, the old
/// one slides out the other way. Reads as moving forward through steps.
Page<void> _sharedAxis(GoRouterState s, Widget child) => CustomTransitionPage<void>(
  key: s.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 460),
  reverseTransitionDuration: const Duration(milliseconds: 380),
  transitionsBuilder: (context, animation, secondary, child) {
    final inCurve = CurvedAnimation(parent: animation, curve: AppMotion.emphasized);
    final outCurve = CurvedAnimation(parent: secondary, curve: AppMotion.emphasized);
    return SlideTransition(
      position: Tween(begin: const Offset(0.12, 0), end: Offset.zero).animate(inCurve),
      child: FadeTransition(
        opacity: CurvedAnimation(parent: animation, curve: const Interval(0.2, 1)),
        child: SlideTransition(
          position: Tween(begin: Offset.zero, end: const Offset(-0.08, 0)).animate(outCurve),
          child: FadeTransition(
            opacity: Tween<double>(
              begin: 1,
              end: 0,
            ).animate(CurvedAnimation(parent: secondary, curve: const Interval(0, 0.6))),
            child: child,
          ),
        ),
      ),
    );
  },
);

Page<void> _fade(GoRouterState s, Widget child) => CustomTransitionPage<void>(
  key: s.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 500),
  transitionsBuilder: (_, a, _, child) => FadeTransition(
    opacity: CurvedAnimation(parent: a, curve: Curves.easeOut),
    child: child,
  ),
);

Page<void> _zoom(GoRouterState s, Widget child) => CustomTransitionPage<void>(
  key: s.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 550),
  transitionsBuilder: (_, a, _, child) {
    final curved = CurvedAnimation(parent: a, curve: AppMotion.emphasized);
    return FadeTransition(
      opacity: curved,
      child: ScaleTransition(scale: Tween(begin: 1.08, end: 1.0).animate(curved), child: child),
    );
  },
);

Page<void> _slideUp(GoRouterState s, Widget child) => CustomTransitionPage<void>(
  key: s.pageKey,
  child: child,
  transitionDuration: const Duration(milliseconds: 480),
  reverseTransitionDuration: const Duration(milliseconds: 360),
  transitionsBuilder: (_, a, _, child) {
    final curved = CurvedAnimation(parent: a, curve: AppMotion.emphasized);
    return SlideTransition(
      position: Tween(begin: const Offset(0, 0.08), end: Offset.zero).animate(curved),
      child: FadeTransition(opacity: curved, child: child),
    );
  },
);

/// Adapts a BLoC stream to the Listenable that go_router wants.
class _StreamListenable extends ChangeNotifier {
  _StreamListenable(Stream<dynamic> stream) {
    _sub = stream.asBroadcastStream().listen((_) => notifyListeners());
  }

  late final StreamSubscription<dynamic> _sub;

  @override
  void dispose() {
    _sub.cancel();
    super.dispose();
  }
}
