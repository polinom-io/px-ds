import 'package:flutter/gestures.dart' show DragStartBehavior;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'field_message.dart';
import 'icon.dart';
import 'pain_scale.dart';
import 'selection_row.dart' show PxDsFocusFrame, pxDsStateLayer;
import 'text_width.dart';
import 'theme_access.dart';

/// Slider (INP-08, single value): choose a value on a continuous or stepped line.
///
/// * The handle is 24 dp inside a 48 dp hit area. The track is [color-border-control], the filled
///   part and the handle [color-control-fill]; focus draws the 2px ring around the handle.
///   With no [value] there is no handle, nothing is filled and focus rings the whole line.
/// * A tap on the line sets the value there; a drag follows the finger and the value is announced
///   once on release. Values keep 2 decimals; with [divisions] they snap to the steps.
/// * Keys: arrows move by 0.25 (one division with [divisions]), Page Up and Down by 1, Home and
///   End go to the ends. In right-to-left text Left and Right swap. From no value, the first
///   increase sets the minimum and the first decrease the maximum, so both ends are one step away.
/// * Minus and plus buttons of 48 dp sit beside the line ([showStepButtons]); they step like the
///   arrow keys and switch off at the ends.
/// * Screen readers hear a slider with [label], the value from [semanticFormatter] (or
///   [emptyValueLabel] when there is none) and the error, and can raise or lower it. Their activation
///   (double tap) focuses the line and never moves the value. The end words ([minLabel], [maxLabel]) sit under the line and wrap
///   at large text.
/// * With 2 to 10 [divisions], a mark sits on the line at each step (filled up to the value) and
///   the step numbers sit under it: the selected one bold and 20% larger, the others muted. When
///   they don't fit, only the first, middle and last stay, with the selected one where there is
///   room. Screen readers don't hear them; the value already says it (#201).
/// * `onChanged: null` disables the line and the buttons and fades them.
class PxDsSlider extends StatefulWidget {
  const PxDsSlider({
    super.key,
    required this.value,
    required this.onChanged,
    required this.minLabel,
    required this.maxLabel,
    required this.semanticFormatter,
    this.label,
    this.min = 0,
    this.max = 10,
    this.divisions,
    this.errorText,
    this.showStepButtons = true,
    this.decreaseLabel = 'Decrease',
    this.increaseLabel = 'Increase',
    this.emptyValueLabel = 'No value',
    this.stepLabelFormatter,
    this.intensityColors = false,
  })  : assert(max > min, 'max must be greater than min'),
        assert(divisions == null || divisions > 0, 'divisions must be positive');

  /// Null means not set: no handle is shown.
  final double? value;

  /// Null disables the slider.
  final ValueChanged<double>? onChanged;

  /// The words at each end of the line ("No pain", "Worst pain").
  final String minLabel;
  final String maxLabel;

  /// What a screen reader says for a value ("6.25 of 10").
  final String Function(double value) semanticFormatter;

  /// Visible label above the line. Leave out when a parent already labels it.
  final String? label;
  final double min;
  final double max;

  /// Number of steps between [min] and [max]; null is continuous.
  final int? divisions;

  /// Replaces the line's helper with an error and an icon.
  final String? errorText;
  final bool showStepButtons;

  /// Screen reader words for the buttons; translate them.
  final String decreaseLabel;
  final String increaseLabel;

  /// What a screen reader says while there is no value; translate it.
  final String emptyValueLabel;

  /// The text of each step number on a slider of 2 to 10 [divisions]. Null writes the step value
  /// with no trailing zeros ("2", "2.5"); set it for a locale's decimal comma.
  final String Function(double value)? stepLabelFormatter;

  /// For a slider that rates an intensity, beside [PxDsPainScale.intensityColors]: the filled part,
  /// its step marks and the handle take color-scale-control. Nothing is coloured until there is a
  /// value.
  final bool intensityColors;

  @override
  State<PxDsSlider> createState() => _PxDsSliderState();
}

class _PxDsSliderState extends State<PxDsSlider> {
  static const double _handle = 24;
  static const double _hit = PxDsTokens.sizeControlLg;
  static const double _track = 4;
  static const double _keyStep = 0.25;
  /// The end marks are thick, so the ends of the scale read at a glance; the marks between are thin.
  static const Size _endMark = Size(4, 16);
  static const Size _innerMark = Size(2, 12);
  static const double _selectedScale = 1.2;
  static const int _maxStepsShown = 10;

  final FocusNode _focus = FocusNode(debugLabel: 'PxDsSlider');
  double? _lastSet;

  bool get _enabled => widget.onChanged != null;

  /// The step of the arrow keys and the step buttons.
  double get _step => widget.divisions != null ? (widget.max - widget.min) / widget.divisions! : _keyStep;

  @override
  void initState() {
    super.initState();
    _focus.addListener(() => setState(() {}));
  }

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  /// Steps get marks and numbers only from 2 to 10 divisions.
  int? get _shownSteps {
    final d = widget.divisions;
    return d != null && d >= 2 && d <= _maxStepsShown ? d : null;
  }

  double _stepValue(int i) => (_snap(widget.min + (widget.max - widget.min) * i / widget.divisions!));

  String _stepLabel(double v) {
    final f = widget.stepLabelFormatter;
    if (f != null) return f(v);
    final text = v.toStringAsFixed(2);
    return text.contains('.') ? text.replaceFirst(RegExp(r'\.?0+$'), '') : text;
  }

  /// The index of the selected step, or null when there is no value.
  int? get _selectedStep {
    final value = widget.value;
    final steps = _shownSteps;
    if (value == null || steps == null) return null;
    return ((value - widget.min) / (widget.max - widget.min) * steps).round();
  }

  double _snap(double v) {
    var x = v.clamp(widget.min, widget.max);
    if (widget.divisions != null) {
      final step = _step;
      x = widget.min + ((x - widget.min) / step).round() * step;
    }
    return (x * 100).roundToDouble() / 100;
  }

  void _set(double v) {
    final next = _snap(v);
    _lastSet = next;
    if (next != widget.value) widget.onChanged?.call(next);
  }

  void _announce() {
    final v = _lastSet ?? widget.value;
    if (v == null) return;
    SemanticsService.sendAnnouncement(View.of(context), widget.semanticFormatter(v), Directionality.of(context));
  }

  /// The value at a position along the line (the handle's centre stays half a handle inside each end).
  double _valueAt(double dx, double width, bool rtl) {
    final travel = width - _handle;
    var f = travel <= 0 ? 0.0 : ((dx - _handle / 2) / travel).clamp(0.0, 1.0);
    if (rtl) f = 1 - f;
    return widget.min + f * (widget.max - widget.min);
  }

  void _adjust(double delta) {
    final current = widget.value;
    // From no value an increase starts at the minimum and a decrease at the maximum.
    _set(current == null ? (delta > 0 ? widget.min : widget.max) : current + delta);
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (!_enabled || event is KeyUpEvent) return KeyEventResult.ignored;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final key = event.logicalKey;
    final page = _step < 1 ? 1.0 : _step;
    if (key == LogicalKeyboardKey.arrowUp || key == (rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight)) {
      _adjust(_step);
    } else if (key == LogicalKeyboardKey.arrowDown || key == (rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft)) {
      _adjust(-_step);
    } else if (key == LogicalKeyboardKey.pageUp) {
      _adjust(page);
    } else if (key == LogicalKeyboardKey.pageDown) {
      _adjust(-page);
    } else if (key == LogicalKeyboardKey.home) {
      _set(widget.min);
    } else if (key == LogicalKeyboardKey.end) {
      _set(widget.max);
    } else {
      return KeyEventResult.ignored;
    }
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final fill = widget.intensityColors ? c.colorScaleControl : c.colorControlFill;
    final t = ds.type;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final value = widget.value;
    final atMin = value != null && value <= widget.min;
    final atMax = value != null && value >= widget.max;
    final steps = _shownSteps;
    final selected = _selectedStep;

    final line = LayoutBuilder(builder: (context, constraints) {
      final width = constraints.maxWidth;
      final travel = width - _handle;
      final fraction = value == null ? 0.0 : ((value - widget.min) / (widget.max - widget.min)).clamp(0.0, 1.0);
      final x = _handle / 2 + travel * (rtl ? 1 - fraction : fraction);
      const half = _handle / 2;
      return Semantics(
        key: const Key('px-slider-line'),
        container: true,
        slider: true,
        enabled: _enabled,
        focusable: _enabled,
        focused: _focus.hasFocus,
        label: widget.label,
        // The words under the line are not stops of their own, so the line says them.
        hint: [widget.errorText, widget.minLabel, widget.maxLabel].whereType<String>().join(', '),
        value: value == null ? widget.emptyValueLabel : widget.semanticFormatter(value),
        increasedValue: widget.semanticFormatter(value == null ? _snap(widget.min) : _snap(value + _step)),
        decreasedValue: widget.semanticFormatter(value == null ? _snap(widget.max) : _snap(value - _step)),
        onIncrease: _enabled ? () => _adjust(_step) : null,
        onDecrease: _enabled ? () => _adjust(-_step) : null,
        onFocus: _enabled ? _focus.requestFocus : null,
        // A screen reader's activation (double tap) needs an action of its own: without one,
        // VoiceOver and TalkBack send a touch at the node's centre, which set the value to the
        // middle (#199). Activation only focuses the line; the adjust gestures change the value.
        onTap: _enabled ? _focus.requestFocus : null,
        // One node for the line: focus and the gestures add no semantics of their own, so screen
        // readers never land on an unnamed child. Increase and decrease cover assistive input.
        child: Focus(
          focusNode: _focus,
          canRequestFocus: _enabled,
          includeSemantics: false,
          onKeyEvent: _onKey,
          child: GestureDetector(
            excludeFromSemantics: true,
            behavior: HitTestBehavior.opaque,
            dragStartBehavior: DragStartBehavior.down,
            onTapUp: _enabled
                ? (d) {
                    _set(_valueAt(d.localPosition.dx, width, rtl));
                    _announce();
                  }
                : null,
            onHorizontalDragStart: _enabled ? (d) => _set(_valueAt(d.localPosition.dx, width, rtl)) : null,
            onHorizontalDragUpdate: _enabled ? (d) => _set(_valueAt(d.localPosition.dx, width, rtl)) : null,
            onHorizontalDragEnd: _enabled ? (_) => _announce() : null,
            child: SizedBox(
              height: _hit,
              width: width,
              child: ExcludeSemantics(
                child: Stack(clipBehavior: Clip.none, children: [
                  Positioned(
                    left: half,
                    right: half,
                    top: (_hit - _track) / 2,
                    height: _track,
                    child: DecoratedBox(decoration: BoxDecoration(color: c.colorBorderControl, borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusFull)))),
                  ),
                  if (steps != null)
                    for (var i = 0; i <= steps; i++)
                      Positioned(
                        key: Key('px-slider-mark-$i'),
                        left: half + travel * (rtl ? 1 - i / steps : i / steps) - (i == 0 || i == steps ? _endMark : _innerMark).width / 2,
                        top: (_hit - (i == 0 || i == steps ? _endMark : _innerMark).height) / 2,
                        width: (i == 0 || i == steps ? _endMark : _innerMark).width,
                        height: (i == 0 || i == steps ? _endMark : _innerMark).height,
                        child: DecoratedBox(
                          decoration: BoxDecoration(
                            color: selected != null && i <= selected ? fill : c.colorBorderControl,
                            borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusFull)),
                          ),
                        ),
                      ),
                  // With no value there is no handle to ring, so focus rings the whole line.
                  if (value == null && _focus.hasFocus)
                    Positioned.fill(
                      child: DecoratedBox(
                        key: const Key('px-slider-line-focus'),
                        decoration: BoxDecoration(
                          borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusSm)),
                          border: Border.all(color: c.colorFocusRing, width: PxDsTokens.borderWidthFocus),
                        ),
                      ),
                    ),
                  if (value != null) ...[
                    Positioned(
                      left: rtl ? x : half,
                      width: rtl ? width - half - x : x - half,
                      top: (_hit - _track) / 2,
                      height: _track,
                      child: DecoratedBox(decoration: BoxDecoration(color: fill, borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusFull)))),
                    ),
                    Positioned(
                      left: x - half - 2 * PxDsTokens.borderWidthFocus,
                      top: (_hit - _handle) / 2 - 2 * PxDsTokens.borderWidthFocus,
                      child: PxDsFocusFrame(
                        focused: _focus.hasFocus,
                        radius: half,
                        child: Container(key: const Key('px-slider-handle'), width: _handle, height: _handle, decoration: BoxDecoration(color: fill, shape: BoxShape.circle)),
                      ),
                    ),
                  ],
                ]),
              ),
            ),
          ),
        ),
      );
    });

    Widget stepButton({required Key key, required String label, required PxDsIconData icon, required bool disabled, required double delta}) {
      return TextButton(
        key: key,
        onPressed: disabled || !_enabled ? null : () => _adjust(delta),
        style: ButtonStyle(
          minimumSize: const WidgetStatePropertyAll(Size.square(_hit)),
          fixedSize: const WidgetStatePropertyAll(Size.square(_hit)),
          padding: const WidgetStatePropertyAll(EdgeInsets.zero),
          foregroundColor: WidgetStatePropertyAll(c.colorTextDefault),
          shape: const WidgetStatePropertyAll(CircleBorder()),
          side: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.focused) ? BorderSide(color: c.colorFocusRing, width: PxDsTokens.borderWidthFocus) : BorderSide.none),
          overlayColor: WidgetStateProperty.resolveWith((s) => pxDsStateLayer(s, c.colorTextDefault)),
          tapTargetSize: MaterialTapTargetSize.padded,
        ),
        child: Semantics(label: label, child: PxDsIcon(icon, size: PxDsTokens.sizeIconLg, color: disabled || !_enabled ? c.colorTextMuted : c.colorTextDefault)),
      );
    }

    final control = Row(children: [
      if (widget.showStepButtons)
        stepButton(key: const Key('px-slider-decrease'), label: widget.decreaseLabel, icon: PxDsIcons.minus, disabled: atMin, delta: -_step),
      Expanded(child: line),
      if (widget.showStepButtons)
        stepButton(key: const Key('px-slider-increase'), label: widget.increaseLabel, icon: PxDsIcons.plus, disabled: atMax, delta: _step),
    ]);

    final body = Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      mainAxisSize: MainAxisSize.min,
      children: [
        if (widget.label != null) ...[
          ExcludeSemantics(child: Text(widget.label!, style: t.textTitleSm.copyWith(color: c.colorTextDefault))),
          const SizedBox(height: PxDsTokens.space2),
        ],
        control,
        if (steps != null)
          ExcludeSemantics(
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: widget.showStepButtons ? _hit : 0),
              child: _StepNumbers(
                labels: [for (var i = 0; i <= steps; i++) _stepLabel(_stepValue(i))],
                selected: selected,
                inset: _handle / 2,
                rtl: rtl,
                other: t.textBodyMd.copyWith(color: c.colorTextMuted),
                chosen: t.textBodyMd.copyWith(
                  color: c.colorTextDefault,
                  fontSize: t.textBodyMd.fontSize! * _selectedScale,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ),
        ExcludeSemantics(
          child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: Text(widget.minLabel, style: t.textBodyMd.copyWith(color: c.colorTextMuted))),
            const SizedBox(width: PxDsTokens.space3),
            Expanded(child: Text(widget.maxLabel, textAlign: TextAlign.end, style: t.textBodyMd.copyWith(color: c.colorTextMuted))),
          ]),
        ),
        PxDsFieldMessage(error: widget.errorText),
      ],
    );
    return _enabled ? body : Opacity(opacity: PxDsTokens.opacityDisabled, child: body);
  }
}

/// The row of step numbers under a stepped slider: each number centred under its mark and all of
/// them centred vertically. When two neighbours would touch, only the first, middle and last stay,
/// and the selected one replaces any of them it would overlap.
class _StepNumbers extends StatelessWidget {
  const _StepNumbers({required this.labels, required this.selected, required this.inset, required this.rtl, required this.other, required this.chosen});

  final List<String> labels;
  final int? selected;

  /// Distance from each end of the row to the first and last mark.
  final double inset;
  final bool rtl;
  final TextStyle other;
  final TextStyle chosen;

  static const double _gap = PxDsTokens.space1;

  /// Centring the text boxes leaves the larger number's digits low. It goes up this much per dp of
  /// size difference, so the digits of all of them share one middle (measured on the system font).
  static const double _opticalLift = 0.175;

  @override
  Widget build(BuildContext context) {
    final scaler = MediaQuery.textScalerOf(context);
    final height = scaler.scale(chosen.fontSize!) * (chosen.height ?? 1.5);
    final lift = (scaler.scale(chosen.fontSize!) - scaler.scale(other.fontSize!)) * _opticalLift;
    return LayoutBuilder(builder: (context, constraints) {
      final steps = labels.length - 1;
      final travel = constraints.maxWidth - 2 * inset;
      final pitch = travel / steps;
      final widths = [for (var i = 0; i <= steps; i++) pxDsTextWidth(context, labels[i], i == selected ? chosen : other)];
      double centre(int i) => inset + travel * (rtl ? 1 - i / steps : i / steps);
      bool apart(int a, int b) => (centre(a) - centre(b)).abs() >= widths[a] / 2 + widths[b] / 2 + _gap;

      var shown = <int>[for (var i = 0; i <= steps; i++) i];
      // Every number fits when no two neighbours would touch.
      final fits = [for (var i = 1; i <= steps; i++) (widths[i - 1] + widths[i]) / 2 + _gap <= pitch].every((ok) => ok);
      if (!fits) {
        shown = {0, (steps / 2).round(), steps}.toList();
        final s = selected;
        if (s != null && !shown.contains(s)) {
          final kept = [for (final i in shown) if (apart(i, s)) i];
          // The selected number takes the place of any it would overlap, but never pushes out both ends.
          if (kept.contains(0) || kept.contains(steps)) shown = [...kept, s]..sort();
        }
      }
      return SizedBox(
        height: height,
        child: Stack(clipBehavior: Clip.none, children: [
          for (final i in shown)
            Positioned(
              key: Key('px-slider-step-$i'),
              left: centre(i) - widths[i] / 2 - _gap / 2,
              width: widths[i] + _gap,
              top: i == selected ? -lift : 0,
              height: height,
              child: Center(child: Text(labels[i], maxLines: 1, softWrap: false, textAlign: TextAlign.center, style: i == selected ? chosen : other)),
            ),
        ]),
      );
    });
  }
}
