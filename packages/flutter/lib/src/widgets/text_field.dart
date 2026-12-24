import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'icon.dart';
import 'theme_access.dart';

/// Field (INP-16 with INP-01/02 controls, INP-14 Label, INP-15 Helper/error text). Built on
/// Material's [TextField].
///
/// * The label is always visible above the field, never only a placeholder.
/// * [helper] sits below; [error] replaces it with an icon and words (never a red border alone)
///   and the border turns color-feedback-danger-fg at 2px.
/// * Screen readers get the label, "required", and the helper or error with the field.
/// * With [maxLength] the field stops at the limit and shows a counter of the characters left, but
///   only in the last 10% of the limit (at least one character) and at the limit, so it does not
///   nag while there is plenty of room. The counter sits under the helper or error and is kept
///   when there is an error; the field reads its label, the helper or error, then the counter.
///   It is announced politely when it first appears and when the limit is reached, not on every
///   key. [remainingLabel] gives the words, translated by the caller ("12 characters left").
class PxDsTextField extends StatefulWidget {
  const PxDsTextField({
    super.key,
    required this.label,
    this.controller,
    this.helper,
    this.error,
    this.placeholder,
    this.required = false,
    this.enabled = true,
    this.obscureText = false,
    this.enableIMEPersonalizedLearning = true,
    this.keyboardType,
    this.textInputAction,
    this.autofillHints,
    this.maxLines = 1,
    this.maxLength,
    this.remainingLabel,
    this.onChanged,
    this.onSubmitted,
  }) : assert(maxLength == null || remainingLabel != null, 'maxLength needs remainingLabel, the words for the counter');

  final String label;
  final TextEditingController? controller;
  final String? helper;

  /// Message to show; validation is the caller's. Non-null marks the field invalid.
  final String? error;
  final String? placeholder;
  final bool required;
  final bool enabled;
  final bool obscureText;

  /// False asks the keyboard not to learn from what is typed, for private text. Android only, and
  /// a request: a keyboard may ignore it.
  final bool enableIMEPersonalizedLearning;
  final TextInputType? keyboardType;
  final TextInputAction? textInputAction;
  final Iterable<String>? autofillHints;

  /// More than 1 for a text area.
  final int? maxLines;

  /// Most characters accepted. Shows the counter near and at the limit; needs [remainingLabel].
  final int? maxLength;

  /// The counter's words for how many characters are left, such as "12 characters left". Used on
  /// screen and for the announcement.
  final String Function(int remaining)? remainingLabel;
  final ValueChanged<String>? onChanged;
  final ValueChanged<String>? onSubmitted;

  @override
  State<PxDsTextField> createState() => _PxDsTextFieldState();
}

class _PxDsTextFieldState extends State<PxDsTextField> {
  TextEditingController? _own;
  bool _counterShown = false;
  int _remaining = -1;

  TextEditingController get _controller => widget.controller ?? (_own ??= TextEditingController());

  /// Characters left from which the counter shows: the last 10% of the limit, at least one.
  int get _zone => ((widget.maxLength ?? 0) / 10).ceil().clamp(1, 1 << 30);

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onText);
    _syncCounter(announce: false);
  }

  @override
  void didUpdateWidget(PxDsTextField old) {
    super.didUpdateWidget(old);
    if (old.controller != widget.controller) {
      (old.controller ?? _own)?.removeListener(_onText);
      _controller.addListener(_onText);
    }
    _syncCounter(announce: false);
  }

  @override
  void dispose() {
    (widget.controller ?? _own)?.removeListener(_onText);
    _own?.dispose();
    super.dispose();
  }

  void _onText() => setState(() => _syncCounter(announce: true));

  void _syncCounter({required bool announce}) {
    final max = widget.maxLength;
    final length = _controller.text.characters.length;
    final remaining = max == null ? 0 : (max - length).clamp(0, max);
    final shown = max != null && remaining <= _zone;
    final cameIn = shown && !_counterShown;
    final reachedLimit = shown && remaining == 0 && _remaining != 0;
    _counterShown = shown;
    _remaining = remaining;
    if (announce && (cameIn || reachedLimit) && mounted) {
      SemanticsService.sendAnnouncement(View.of(context), widget.remainingLabel!(remaining), Directionality.of(context));
    }
  }

  @override
  Widget build(BuildContext context) {
    final label = widget.label;
    final controller = _controller;
    final helper = widget.helper;
    final error = widget.error;
    final placeholder = widget.placeholder;
    final required = widget.required;
    final enabled = widget.enabled;
    final obscureText = widget.obscureText;
    final keyboardType = widget.keyboardType;
    final textInputAction = widget.textInputAction;
    final autofillHints = widget.autofillHints;
    final maxLines = widget.maxLines;
    final onChanged = widget.onChanged;
    final onSubmitted = widget.onSubmitted;
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final t = ds.type;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)),
          borderSide: BorderSide(color: color, width: width),
        );
    final hasError = error != null;
    final rest = hasError ? border(c.colorFeedbackDangerFg, PxDsTokens.borderWidthThick) : border(c.colorBorderControl, PxDsTokens.borderWidthHairline);
    final messageStyle = t.textBodyMd.copyWith(color: hasError ? c.colorFeedbackDangerFg : c.colorTextMuted);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        ExcludeSemantics(
          child: Text.rich(TextSpan(children: [
            TextSpan(text: label, style: t.textTitleSm.copyWith(color: c.colorTextDefault)),
            if (required) TextSpan(text: ' *', style: t.textTitleSm.copyWith(color: c.colorFeedbackDangerFg)),
          ])),
        ),
        const SizedBox(height: PxDsTokens.space2),
        // One node for screen readers: label, "required", value, helper or error, and an
        // "invalid" state when there is an error. Helper and error are drawn here rather than by
        // InputDecoration, so they line up with the label instead of being indented.
        MergeSemantics(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            mainAxisSize: MainAxisSize.min,
            children: [
              Semantics(
                label: required ? '$label, required' : label,
                validationResult: hasError ? SemanticsValidationResult.invalid : SemanticsValidationResult.none,
                child: TextField(
                  controller: controller,
                  enabled: enabled,
                  obscureText: obscureText,
                  enableIMEPersonalizedLearning: widget.enableIMEPersonalizedLearning,
                  keyboardType: keyboardType,
                  textInputAction: textInputAction,
                  autofillHints: autofillHints,
                  maxLines: obscureText ? 1 : maxLines,
                  maxLength: widget.maxLength,
                  buildCounter: widget.maxLength == null ? null : (context, {required currentLength, required isFocused, required maxLength}) => null,
                  onChanged: onChanged,
                  onSubmitted: onSubmitted,
                  style: t.textBodyMd.copyWith(color: c.colorTextDefault),
                  cursorColor: c.colorTextDefault,
                  decoration: InputDecoration(
                    isDense: true,
                    filled: true,
                    fillColor: c.colorSurfaceDefault,
                    hintText: placeholder,
                    hintStyle: t.textBodyMd.copyWith(color: c.colorTextMuted),
                    contentPadding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space3, vertical: PxDsTokens.space3),
                    constraints: const BoxConstraints(minHeight: PxDsTokens.sizeControlLg),
                    enabledBorder: rest,
                    disabledBorder: border(c.colorBorderSubtle, PxDsTokens.borderWidthHairline),
                    focusedBorder: hasError ? rest : border(c.colorFocusRing, PxDsTokens.borderWidthFocus),
                    border: rest,
                  ),
                ),
              ),
              if (hasError)
                Padding(
                  padding: const EdgeInsets.only(top: PxDsTokens.space2),
                  child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                    Padding(
                      padding: const EdgeInsets.only(top: 1, right: PxDsTokens.space1),
                      child: PxDsIcon(PxDsIcons.xCircle, size: PxDsTokens.sizeIconSm, color: c.colorFeedbackDangerFg),
                    ),
                    Expanded(child: Text(error, style: messageStyle)),
                  ]),
                )
              else if (helper != null)
                Padding(
                  padding: const EdgeInsets.only(top: PxDsTokens.space2),
                  child: Text(helper, style: messageStyle),
                ),
              if (_counterShown)
                Padding(
                  padding: const EdgeInsets.only(top: PxDsTokens.space1),
                  child: Align(
                    alignment: AlignmentDirectional.centerEnd,
                    child: Text(
                      widget.remainingLabel!(_remaining),
                      style: messageStyle.copyWith(color: _remaining == 0 ? c.colorTextDefault : c.colorTextMuted),
                    ),
                  ),
                ),
            ],
          ),
        ),
      ],
    );
  }
}
