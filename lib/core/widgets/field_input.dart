import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../theme/app_theme.dart';
import '../theme/fieldnote_palette.dart';

/// Text field with an icon that lights up on focus and an error line that
/// animates in and out instead of jumping the layout.
///
/// The value lives in a BLoC. [initialValue] seeds it, and [onChanged] pushes
/// each keystroke back as an event.
class FieldInput extends StatefulWidget {
  const FieldInput({
    super.key,
    required this.label,
    required this.icon,
    required this.onChanged,
    this.initialValue = '',
    this.hint,
    this.errorText,
    this.keyboardType,
    this.textInputAction = TextInputAction.next,
    this.textCapitalization = TextCapitalization.none,
    this.inputFormatters,
    this.autofillHints,
    this.maxLines = 1,
    this.minLines,
    this.maxLength,
    this.onSubmitted,
    this.focusNode,
    this.autofocus = false,
  });

  final String label;
  final IconData icon;
  final ValueChanged<String> onChanged;
  final String initialValue;
  final String? hint;
  final String? errorText;
  final TextInputType? keyboardType;
  final TextInputAction textInputAction;
  final TextCapitalization textCapitalization;
  final List<TextInputFormatter>? inputFormatters;
  final Iterable<String>? autofillHints;
  final int maxLines;
  final int? minLines;
  final int? maxLength;
  final ValueChanged<String>? onSubmitted;
  final FocusNode? focusNode;
  final bool autofocus;

  @override
  State<FieldInput> createState() => _FieldInputState();
}

class _FieldInputState extends State<FieldInput> {
  late final TextEditingController _controller = TextEditingController(text: widget.initialValue);
  late final FocusNode _focus = widget.focusNode ?? FocusNode();
  bool _focused = false;

  @override
  void initState() {
    super.initState();
    _focus.addListener(_onFocus);
  }

  void _onFocus() => setState(() => _focused = _focus.hasFocus);

  @override
  void dispose() {
    _focus.removeListener(_onFocus);
    if (widget.focusNode == null) _focus.dispose();
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final palette = context.palette;
    final hasError = widget.errorText != null;
    final iconColor = hasError
        ? palette.danger
        : _focused
        ? palette.accent
        : palette.inkSubtle;
    final multiline = widget.maxLines > 1;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        AnimatedContainer(
          duration: AppMotion.medium,
          curve: AppMotion.emphasized,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(AppRadius.md),
            boxShadow: _focused
                ? [
                    BoxShadow(
                      color: (hasError ? palette.danger : palette.accent).withValues(alpha: 0.22),
                      blurRadius: 24,
                      spreadRadius: -4,
                    ),
                  ]
                : const [],
          ),
          child: TextField(
            controller: _controller,
            focusNode: _focus,
            autofocus: widget.autofocus,
            onChanged: widget.onChanged,
            onSubmitted: widget.onSubmitted,
            keyboardType: multiline ? TextInputType.multiline : widget.keyboardType,
            textInputAction: multiline ? TextInputAction.newline : widget.textInputAction,
            textCapitalization: widget.textCapitalization,
            inputFormatters: widget.inputFormatters,
            autofillHints: widget.autofillHints,
            maxLines: widget.maxLines,
            minLines: widget.minLines,
            maxLength: widget.maxLength,
            style: context.text.bodyLarge,
            decoration: InputDecoration(
              labelText: widget.label,
              hintText: widget.hint,
              alignLabelWithHint: multiline,
              counterStyle: context.text.labelMedium?.copyWith(color: palette.inkSubtle),
              prefixIcon: Padding(
                padding: EdgeInsets.only(left: 6, bottom: multiline ? (widget.minLines ?? 1) * 18.0 : 0),
                child: AnimatedSwitcher(
                  duration: AppMotion.fast,
                  child: Icon(widget.icon, key: ValueKey(iconColor), color: iconColor, size: 22),
                ),
              ),
              enabledBorder: hasError
                  ? OutlineInputBorder(
                      borderRadius: BorderRadius.circular(AppRadius.md),
                      borderSide: BorderSide(color: palette.danger.withValues(alpha: 0.7)),
                    )
                  : null,
            ),
          ),
        ),
        AnimatedSize(
          duration: AppMotion.medium,
          curve: AppMotion.emphasized,
          alignment: Alignment.topLeft,
          child: hasError
              ? Padding(
                  padding: const EdgeInsets.only(left: 6, top: 8),
                  child: Row(
                    children: [
                      Icon(Icons.error_outline_rounded, size: 15, color: palette.danger),
                      const SizedBox(width: 6),
                      Expanded(
                        child: Text(
                          widget.errorText!,
                          style: context.text.labelMedium?.copyWith(color: palette.danger, letterSpacing: 0),
                        ),
                      ),
                    ],
                  ),
                )
              : const SizedBox(width: double.infinity),
        ),
      ],
    );
  }
}
