import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import 'core/di/injector.dart';
import 'core/router/app_router.dart';
import 'core/router/routes.dart';
import 'core/theme/app_theme.dart';
import 'core/widgets/app_toast.dart';
import 'features/auth/presentation/bloc/auth_bloc.dart';
import 'features/feedback/presentation/bloc/feedback_flow_bloc.dart';

class FieldnoteApp extends StatefulWidget {
  const FieldnoteApp({super.key});

  @override
  State<FieldnoteApp> createState() => _FieldnoteAppState();
}

class _FieldnoteAppState extends State<FieldnoteApp> {
  late final AuthBloc _auth = sl<AuthBloc>()..add(const AuthSubscriptionRequested());

  // App-scoped rather than route-scoped: the draft has to outlive each step's
  // route, so going back and forth never loses what was typed.
  late final FeedbackFlowBloc _flow = sl<FeedbackFlowBloc>();
  late final GoRouter _router = buildRouter(_auth);

  @override
  void dispose() {
    _router.dispose();
    _flow.close();
    _auth.close();
    super.dispose();
  }

  void _onFlowNavigation(BuildContext context, FeedbackFlowState state) {
    switch (state.navigation) {
      case FlowStep.issue:
        _router.push(Routes.issue);
      case FlowStep.media:
        _router.push(Routes.media);
      case FlowStep.done:
        _router.go(Routes.done); // Replaces the stack, so back can't reopen a submitted report.
      case FlowStep.details:
        _router.go(Routes.details);
      case null:
        break;
    }
  }

  @override
  Widget build(BuildContext context) {
    return MultiBlocProvider(
      providers: [
        BlocProvider.value(value: _auth),
        BlocProvider.value(value: _flow),
      ],
      child: MaterialApp.router(
        title: 'Fieldnote',
        debugShowCheckedModeBanner: false,
        theme: AppTheme.light,
        darkTheme: AppTheme.dark,
        routerConfig: _router,
        // Status/nav bar icons follow the theme on every screen, not only ones with an AppBar.
        builder: (context, child) => AnnotatedRegion<SystemUiOverlayStyle>(
          value: Theme.of(context).brightness == Brightness.dark
              ? SystemUiOverlayStyle.light.copyWith(statusBarColor: Colors.transparent)
              : SystemUiOverlayStyle.dark.copyWith(statusBarColor: Colors.transparent),
          child: MultiBlocListener(
            listeners: [
              BlocListener<FeedbackFlowBloc, FeedbackFlowState>(
                listenWhen: (a, b) => a.navigationId != b.navigationId,
                listener: _onFlowNavigation,
              ),
              BlocListener<FeedbackFlowBloc, FeedbackFlowState>(
                listenWhen: (a, b) => b.notice != null && a.notice != b.notice,
                listener: (context, state) {
                  final messengerContext = _router.routerDelegate.navigatorKey.currentContext;
                  if (messengerContext != null) {
                    AppToast.show(
                      messengerContext,
                      state.notice!.message,
                      tone: state.notice!.isError ? ToastTone.error : ToastTone.info,
                    );
                  }
                  _flow.add(const FlowNoticeConsumed());
                },
              ),
              BlocListener<AuthBloc, AuthState>(
                // A half-filled report must not survive a sign-out.
                listenWhen: (a, b) => a.status == AuthStatus.authenticated && b.status == AuthStatus.unauthenticated,
                listener: (_, _) => _flow.add(const FlowReset()),
              ),
            ],
            child: child!,
          ),
        ),
      ),
    );
  }
}
