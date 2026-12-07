import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';

import '../../../../core/router/routes.dart';
import '../../../../core/widgets/field_input.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../../auth/presentation/bloc/auth_bloc.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/flow_scaffold.dart';
import '../widgets/owner_avatar.dart';

/// Step 1: who is reporting. The person filling this in is usually not the
/// device owner.
class ReporterDetailsPage extends StatefulWidget {
  const ReporterDetailsPage({super.key});

  @override
  State<ReporterDetailsPage> createState() => _ReporterDetailsPageState();
}

class _ReporterDetailsPageState extends State<ReporterDetailsPage> {
  final _emailFocus = FocusNode();
  final _phoneFocus = FocusNode();

  @override
  void dispose() {
    _emailFocus.dispose();
    _phoneFocus.dispose();
    super.dispose();
  }

  void _continue() {
    FocusScope.of(context).unfocus();
    context.read<FeedbackFlowBloc>().add(const ReporterDetailsSubmitted());
  }

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<FeedbackFlowBloc>();
    final owner = context.select((AuthBloc b) => b.state.owner);

    return BlocBuilder<FeedbackFlowBloc, FeedbackFlowState>(
      buildWhen: (a, b) => a.nameError != b.nameError || a.emailError != b.emailError || a.phoneError != b.phoneError,
      builder: (context, state) {
        return FlowScaffold(
          step: 1,
          title: 'Who’s reporting?',
          subtitle: 'So whoever fixes this can reach you with follow-up questions.',
          canGoBack: false,
          leading: owner == null ? null : OwnerAvatar(owner: owner, onTap: () => context.push(Routes.console)),
          cta: GradientButton(label: 'Continue', icon: Icons.arrow_forward_rounded, onPressed: _continue),
          body: AutofillGroup(
            child: Column(
              children: [
                FieldInput(
                  label: 'Full name',
                  icon: Icons.person_rounded,
                  initialValue: state.name,
                  errorText: state.nameError,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  onChanged: (v) => bloc.add(ReporterNameChanged(v)),
                  onSubmitted: (_) => _emailFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                FieldInput(
                  label: 'Email',
                  icon: Icons.alternate_email_rounded,
                  focusNode: _emailFocus,
                  initialValue: state.email,
                  errorText: state.emailError,
                  keyboardType: TextInputType.emailAddress,
                  autofillHints: const [AutofillHints.email],
                  onChanged: (v) => bloc.add(ReporterEmailChanged(v)),
                  onSubmitted: (_) => _phoneFocus.requestFocus(),
                ),
                const SizedBox(height: 16),
                FieldInput(
                  label: 'Phone',
                  hint: '+91 98765 43210',
                  icon: Icons.phone_rounded,
                  focusNode: _phoneFocus,
                  initialValue: state.phone,
                  errorText: state.phoneError,
                  keyboardType: TextInputType.phone,
                  textInputAction: TextInputAction.done,
                  autofillHints: const [AutofillHints.telephoneNumber],
                  inputFormatters: [
                    FilteringTextInputFormatter.allow(RegExp(r'[0-9+ ()\-]')),
                    LengthLimitingTextInputFormatter(20),
                  ],
                  onChanged: (v) => bloc.add(ReporterPhoneChanged(v)),
                  onSubmitted: (_) => _continue(),
                ),
              ].staggered(),
            ),
          ),
        );
      },
    );
  }
}
