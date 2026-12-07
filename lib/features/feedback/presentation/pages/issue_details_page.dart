import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';

import '../../../../core/theme/fieldnote_palette.dart';
import '../../../../core/widgets/field_input.dart';
import '../../../../core/widgets/gradient_button.dart';
import '../../domain/validators.dart';
import '../bloc/feedback_flow_bloc.dart';
import '../widgets/category_selector.dart';
import '../widgets/flow_scaffold.dart';
import '../widgets/severity_selector.dart';

/// Step 2: what went wrong. The CSV keeps "Bug/Issue" and "Description"
/// separate, so this step collects a short title, type and severity apart from
/// the long description.
class IssueDetailsPage extends StatelessWidget {
  const IssueDetailsPage({super.key});

  @override
  Widget build(BuildContext context) {
    final bloc = context.read<FeedbackFlowBloc>();
    final p = context.palette;

    return BlocBuilder<FeedbackFlowBloc, FeedbackFlowState>(
      buildWhen: (a, b) =>
          a.category != b.category ||
          a.severity != b.severity ||
          a.titleError != b.titleError ||
          a.descriptionError != b.descriptionError ||
          a.categoryError != b.categoryError,
      builder: (context, state) {
        return FlowScaffold(
          step: 2,
          title: 'What went wrong?',
          subtitle: 'Be specific. A good report gets fixed faster.',
          cta: GradientButton(
            label: 'Continue',
            icon: Icons.arrow_forward_rounded,
            onPressed: () {
              FocusScope.of(context).unfocus();
              bloc.add(const IssueDetailsSubmitted());
            },
          ),
          body: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SectionLabel('Type'),
              // The error lives in the same slot as the chips, so the staggered
              // list keeps a fixed length and doesn't replay entrance animations.
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  CategorySelector(
                    selected: state.category,
                    hasError: state.categoryError != null,
                    onSelected: (c) => bloc.add(IssueCategorySelected(c)),
                  ),
                  AnimatedSize(
                    duration: const Duration(milliseconds: 250),
                    child: state.categoryError == null
                        ? const SizedBox(width: double.infinity)
                        : Padding(
                            padding: const EdgeInsets.only(top: 10, left: 4),
                            child: Text(
                              state.categoryError!,
                              style: context.text.labelMedium?.copyWith(color: p.danger, letterSpacing: 0),
                            ),
                          ),
                  ),
                ],
              ),
              const SizedBox(height: 28),
              FieldInput(
                label: 'Issue title',
                hint: 'e.g. Payment screen freezes after OTP',
                icon: Icons.short_text_rounded,
                initialValue: state.title,
                errorText: state.titleError,
                textCapitalization: TextCapitalization.sentences,
                maxLength: Validators.titleMax,
                onChanged: (v) => bloc.add(IssueTitleChanged(v)),
              ),
              const SizedBox(height: 20),
              const SectionLabel('Severity'),
              SeveritySelector(value: state.severity, onChanged: (s) => bloc.add(IssueSeveritySelected(s))),
              const SizedBox(height: 28),
              FieldInput(
                label: 'Describe what happened',
                hint: 'What you did, what you expected, what happened instead…',
                icon: Icons.notes_rounded,
                initialValue: state.description,
                errorText: state.descriptionError,
                textCapitalization: TextCapitalization.sentences,
                maxLines: 9,
                minLines: 5,
                maxLength: Validators.descriptionMax,
                onChanged: (v) => bloc.add(IssueDescriptionChanged(v)),
              ),
              const SizedBox(height: 12),
              const _ReproTip(),
            ].staggered(),
          ),
        );
      },
    );
  }
}

class _ReproTip extends StatelessWidget {
  const _ReproTip();

  @override
  Widget build(BuildContext context) {
    final p = context.palette;
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(color: p.accentSoft, borderRadius: BorderRadius.circular(14)),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(Icons.tips_and_updates_rounded, size: 18, color: p.accent),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              'Steps to reproduce are gold: “Open cart → apply coupon → tap Pay → spinner never stops.”',
              style: context.text.bodyMedium?.copyWith(fontSize: 13, color: p.ink.withValues(alpha: 0.8)),
            ),
          ),
        ],
      ),
    );
  }
}
