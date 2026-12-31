import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.g.dart';
import 'field_message.dart';
import 'selection_row.dart' show PxDsFocusFrame, pxDsStateLayer;
import 'slider.dart';
import 'theme_access.dart';

/// The three ways to answer a [PxDsPainScale]. Every one returns a value from 0 to 10.
enum PxDsPainScaleVariant {
  /// Eleven numbered buttons, 0 to 10. Returns a whole number.
  numeric,

  /// Six faces for 0, 2, 4, 6, 8 and 10. Returns an even number.
  faces,

  /// A line from "no pain" to "worst pain" ([PxDsSlider]). Returns 0 to 10 with 2 decimals.
  visualAnalog,
}

/// The words of a [PxDsPainScale], supplied and translated by the consumer.
@immutable
class PxDsPainScaleStrings {
  const PxDsPainScaleStrings({
    required this.noPain,
    required this.moderate,
    required this.worstPain,
    required this.faces,
    required this.announce,
    this.decreaseLabel = 'Decrease',
    this.increaseLabel = 'Increase',
    this.noValue = 'No value',
  }) : assert(faces.length == 6, 'one word for each of the six faces');

  /// The words at 0, 5 and 10, shown under the options.
  final String noPain;
  final String moderate;
  final String worstPain;

  /// One word per face, for 0, 2, 4, 6, 8 and 10 ("None", "Mild", ...).
  final List<String> faces;

  /// What a screen reader says for a value and its word: "6 of 10, severe".
  final String Function(double value, String word) announce;

  /// Names of the Visual Analog step buttons.
  final String decreaseLabel;
  final String increaseLabel;

  /// What a screen reader says for an unanswered Visual Analog line.
  final String noValue;

  /// The word of the face at or below [value]: 5 reads as the word of 4, 9 as the word of 8.
  String wordFor(double value) => faces[(value / 2).truncate().clamp(0, faces.length - 1)];

  String say(double value) => announce(value, wordFor(value));
}

/// Pain scale (INP-20): rate how strong something is, from 0 to 10.
///
/// * [variant] picks the answer form; the value is always 0 to 10, so ratings stay comparable.
/// * Numeric and Faces are a radio group: Tab enters at the selected option (or 0), the arrow keys
///   move and select (Left and Right swap in right-to-left text), Home and End go to 0 and 10.
///   Visual Analog is a [PxDsSlider] with its own keys and buttons.
/// * Every option reads "number of 10, word" ([PxDsPainScaleStrings.announce]); the faces' drawing
///   is not read. The selected option is filled, not only coloured, and no accent colour carries
///   the score.
/// * [intensityColors] (Faces, and the line of Visual Analog) fills each disc with one step of a single-hue ramp, which only
///   reinforces the number, word and drawing. The selected face and its number then sit in a solid
///   box.
/// * Options are 48 dp and never shrink; Numeric wraps onto more rows when 11 do not fit.
/// * [errorText] shows an icon and message, replaces [helperText], and moves focus to the scale
///   when it appears (Numeric and Faces).
/// * `onChanged: null` disables the scale and fades it.
class PxDsPainScale extends StatefulWidget {
  const PxDsPainScale({
    super.key,
    required this.value,
    required this.onChanged,
    required this.strings,
    this.variant = PxDsPainScaleVariant.numeric,
    this.label,
    this.helperText,
    this.errorText,
    this.intensityColors = false,
  });

  /// Null means not answered yet.
  final double? value;

  /// Null disables the scale.
  final ValueChanged<double>? onChanged;
  final PxDsPainScaleStrings strings;
  final PxDsPainScaleVariant variant;

  /// What is rated, as a question or a noun ("How strong is the pain right now?").
  final String? label;
  final String? helperText;

  /// Replaces the helper; validation is the caller's.
  final String? errorText;

  /// The `color-scale-*` ramp: on the discs of Faces, and on the line of Visual Analog. No effect
  /// on Numeric.
  final bool intensityColors;

  @override
  State<PxDsPainScale> createState() => _PxDsPainScaleState();
}

class _PxDsPainScaleState extends State<PxDsPainScale> {
  static const double _target = PxDsTokens.sizeControlLg;
  static const double _disc = _target - 8; // the focus frame adds 2 + 2 px on each side

  final _nodes = <int, FocusNode>{};

  bool get _enabled => widget.onChanged != null;
  bool get _faces => widget.variant == PxDsPainScaleVariant.faces;
  bool get _coloured => _faces && widget.intensityColors;

  /// A coloured option is a little wider, for the box around the selected one; the six then touch,
  /// so they still fit a 360 wide screen.
  static const double _boxed = _target + PxDsTokens.space1;

  /// The values of the options: 0 to 10, or 0, 2 ... 10 for the faces.
  List<int> get _values => [for (var v = 0; v <= 10; v += _faces ? 2 : 1) v];

  FocusNode _node(int v) => _nodes.putIfAbsent(v, () => FocusNode(debugLabel: 'PxDsPainScale option $v'));

  /// The option Tab lands on: the selected one, else 0.
  int get _tabStop {
    final selected = widget.value;
    if (selected == null) return 0;
    return _values.reduce((a, b) => (a - selected).abs() <= (b - selected).abs() ? a : b);
  }

  void _select(int v) => widget.onChanged?.call(v.toDouble());

  /// Moves to the next or previous option and selects it. At an end it keeps the key and stays.
  bool _move(int from, int step) {
    final values = _values;
    final i = values.indexOf(from) + step;
    if (i < 0 || i >= values.length) return true;
    return _jump(values[i]);
  }

  @override
  void didUpdateWidget(PxDsPainScale old) {
    super.didUpdateWidget(old);
    if (old.errorText == null && widget.errorText != null && _enabled && widget.variant != PxDsPainScaleVariant.visualAnalog) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _node(_tabStop).requestFocus();
      });
    }
  }

  @override
  void dispose() {
    for (final n in _nodes.values) {
      n.dispose();
    }
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final s = widget.strings;
    final hasError = widget.errorText != null;

    final labelText = widget.label == null
        ? null
        : ExcludeSemantics(
            child: Padding(
              padding: const EdgeInsets.only(bottom: PxDsTokens.space2),
              child: Text(widget.label!, textAlign: TextAlign.center, style: ds.type.textTitleSm.copyWith(color: c.colorTextDefault)),
            ),
          );

    if (widget.variant == PxDsPainScaleVariant.visualAnalog) {
      return Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          PxDsSlider(
            intensityColors: widget.intensityColors,
            value: widget.value,
            onChanged: widget.onChanged,
            label: widget.label,
            minLabel: s.noPain,
            maxLabel: s.worstPain,
            semanticFormatter: s.say,
            decreaseLabel: s.decreaseLabel,
            increaseLabel: s.increaseLabel,
            emptyValueLabel: s.noValue,
            errorText: widget.errorText,
          ),
          if (!hasError) PxDsFieldMessage(helper: widget.helperText),
        ],
      );
    }

    final stop = _tabStop;
    final rtl = Directionality.of(context) == TextDirection.rtl;
    for (final v in _values) {
      _node(v).skipTraversal = v != stop;
    }

    Widget option(int v) {
      final selected = widget.value != null && v == stop && widget.value!.round() == v;
      return _PainOption(
        key: Key('px-pain-option-$v'),
        focusNode: _node(v),
        semanticsLabel: s.say(v.toDouble()),
        selected: selected,
        enabled: _enabled,
        onSelect: () => _select(v),
        onKey: (key) {
          final forward = rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight;
          final back = rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft;
          if (key == forward || key == LogicalKeyboardKey.arrowDown) return _move(v, 1);
          if (key == back || key == LogicalKeyboardKey.arrowUp) return _move(v, -1);
          if (key == LogicalKeyboardKey.home) return _jump(0);
          if (key == LogicalKeyboardKey.end) return _jump(10);
          return false;
        },
        builder: (states) {
          final ring = hasError ? c.colorFeedbackDangerFg : (selected ? c.colorActionPrimaryBg : c.colorBorderControl);
          final onFill = selected ? c.colorActionPrimaryFg : c.colorTextDefault;
          if (_coloured) {
            final steps = [c.colorScale1, c.colorScale2, c.colorScale3, c.colorScale4, c.colorScale5, c.colorScale6];
            final edge = selected ? c.colorActionPrimaryFg : (hasError ? c.colorFeedbackDangerFg : c.colorBorderControl);
            final number = ds.type.textBodyMd.copyWith(
              color: selected ? c.colorActionPrimaryFg : c.colorTextMuted,
              fontWeight: selected ? FontWeight.w700 : null,
            );
            // The focus ring goes round the whole box, so it is seen against the surface.
            return SizedBox(
              width: _boxed,
              child: PxDsFocusFrame(
                focused: states.contains(WidgetState.focused),
                radius: PxDsTokens.radiusMd,
                child: Container(
                  key: Key('px-pain-box-$v'),
                  padding: const EdgeInsets.only(top: PxDsTokens.space2, bottom: PxDsTokens.space1 / 2),
                  decoration: BoxDecoration(
                    color: selected ? c.colorActionPrimaryBg : null,
                    borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)),
                  ),
                  child: Column(mainAxisSize: MainAxisSize.min, children: [
                    Container(
                      key: Key('px-pain-disc-$v'),
                      width: _disc,
                      height: _disc,
                      decoration: BoxDecoration(
                        shape: BoxShape.circle,
                        color: steps[v ~/ 2],
                        border: Border.all(color: edge, width: selected || hasError ? PxDsTokens.borderWidthThick : PxDsTokens.borderWidthHairline),
                      ),
                      foregroundDecoration: BoxDecoration(shape: BoxShape.circle, color: pxDsStateLayer(states, c.colorTextDefault)),
                      child: CustomPaint(size: const Size.square(_disc), painter: _FacePainter(color: c.colorScaleFg, level: v ~/ 2, stroke: PxDsTokens.borderWidthThick)),
                    ),
                    Text('$v', style: number),
                  ]),
                ),
              ),
            );
          }
          final disc = PxDsFocusFrame(
            focused: states.contains(WidgetState.focused),
            radius: _disc / 2,
            child: Container(
              key: selected ? Key('px-pain-mark-$v') : null,
              width: _disc,
              height: _disc,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                shape: BoxShape.circle,
                color: selected ? c.colorActionPrimaryBg : c.colorSurfaceDefault,
                border: Border.all(color: ring, width: selected || hasError ? PxDsTokens.borderWidthThick : PxDsTokens.borderWidthHairline),
              ),
              foregroundDecoration: BoxDecoration(shape: BoxShape.circle, color: pxDsStateLayer(states, c.colorTextDefault)),
              child: _faces
                  ? CustomPaint(size: const Size.square(_disc), painter: _FacePainter(color: onFill, level: v ~/ 2, stroke: PxDsTokens.borderWidthThick))
                  : Text('$v', style: ds.type.textTitleSm.copyWith(color: onFill)),
            ),
          );
          if (!_faces) return SizedBox(width: _target, height: _target, child: disc);
          return SizedBox(
            width: _target,
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              disc,
              Text('$v', style: ds.type.textBodyMd.copyWith(color: c.colorTextMuted)),
            ]),
          );
        },
      );
    }

    final wordStyle = ds.type.textBodyMd.copyWith(color: c.colorTextMuted);
    // Said once, in the group's name: as stops of their own they have no value and no action.
    final words = ExcludeSemantics(
      child: Padding(
      padding: const EdgeInsets.only(top: PxDsTokens.space1),
      child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
        Expanded(child: Text(s.noPain, style: wordStyle, textAlign: TextAlign.start)),
        if (!_faces) Expanded(child: Text(s.moderate, style: wordStyle, textAlign: TextAlign.center)),
        Expanded(child: Text(s.worstPain, style: wordStyle, textAlign: TextAlign.end)),
      ]),
    ));

    final ends = ['0: ${s.noPain}', if (!_faces) '5: ${s.moderate}', '10: ${s.worstPain}'];
    final groupLabel = [widget.label, widget.errorText ?? widget.helperText, ...ends].whereType<String>().join(', ');
    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: groupLabel,
      // Centred in the width it is given; the end words span the options, not that width.
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: [
          ?labelText,
          Opacity(
            opacity: _enabled ? 1 : PxDsTokens.opacityDisabled,
            // As wide as the options in one row, or the space there is when that is less.
            child: SizedBox(
              width: _coloured ? _values.length * _boxed : _values.length * _target + (_values.length - 1) * PxDsTokens.space2,
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                Wrap(alignment: WrapAlignment.center, spacing: _coloured ? 0 : PxDsTokens.space2, runSpacing: PxDsTokens.space2, children: [for (final v in _values) option(v)]),
                words,
              ]),
            ),
          ),
          PxDsFieldMessage(helper: widget.helperText, error: widget.errorText, centered: true),
        ],
      ),
    );
  }

  bool _jump(int v) {
    _select(v);
    _node(v).requestFocus();
    return true;
  }
}

/// One radio option: a 48 dp target with focus, hover and press, Space and Enter to select, and
/// the keys the group hands to [onKey] (which returns true when it used the key).
class _PainOption extends StatefulWidget {
  const _PainOption({
    super.key,
    required this.focusNode,
    required this.semanticsLabel,
    required this.selected,
    required this.enabled,
    required this.onSelect,
    required this.onKey,
    required this.builder,
  });

  final FocusNode focusNode;
  final String semanticsLabel;
  final bool selected;
  final bool enabled;
  final VoidCallback onSelect;
  final bool Function(LogicalKeyboardKey key) onKey;
  final Widget Function(Set<WidgetState> states) builder;

  @override
  State<_PainOption> createState() => _PainOptionState();
}

class _PainOptionState extends State<_PainOption> {
  final _states = <WidgetState>{};

  void _set(WidgetState s, bool on) {
    if (on == _states.contains(s)) return;
    setState(() => on ? _states.add(s) : _states.remove(s));
  }

  @override
  void initState() {
    super.initState();
    widget.focusNode.addListener(_onFocus);
  }

  @override
  void didUpdateWidget(_PainOption old) {
    super.didUpdateWidget(old);
    if (old.focusNode != widget.focusNode) {
      old.focusNode.removeListener(_onFocus);
      widget.focusNode.addListener(_onFocus);
    }
  }

  @override
  void dispose() {
    widget.focusNode.removeListener(_onFocus);
    super.dispose();
  }

  void _onFocus() => _set(WidgetState.focused, widget.focusNode.hasFocus);

  @override
  Widget build(BuildContext context) {
    final states = {..._states, if (!widget.enabled) WidgetState.disabled};
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: widget.semanticsLabel,
      checked: widget.selected,
      inMutuallyExclusiveGroup: true,
      enabled: widget.enabled,
      focusable: widget.enabled,
      focused: states.contains(WidgetState.focused),
      onTap: widget.enabled ? widget.onSelect : null,
      child: Focus(
        focusNode: widget.focusNode,
        canRequestFocus: widget.enabled,
        onKeyEvent: (node, event) {
          if (!widget.enabled) return KeyEventResult.ignored;
          if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
          final key = event.logicalKey;
          if (key == LogicalKeyboardKey.space || key == LogicalKeyboardKey.enter) {
            widget.onSelect();
            return KeyEventResult.handled;
          }
          return widget.onKey(key) ? KeyEventResult.handled : KeyEventResult.ignored;
        },
        child: MouseRegion(
          cursor: widget.enabled ? SystemMouseCursors.click : MouseCursor.defer,
          onEnter: (_) => _set(WidgetState.hovered, true),
          onExit: (_) => _set(WidgetState.hovered, false),
          child: GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTapDown: widget.enabled ? (_) => _set(WidgetState.pressed, true) : null,
            onTapUp: (_) => _set(WidgetState.pressed, false),
            onTapCancel: () => _set(WidgetState.pressed, false),
            onTap: widget.enabled
                ? () {
                    widget.focusNode.requestFocus();
                    widget.onSelect();
                  }
                : null,
            child: widget.builder(states),
          ),
        ),
      ),
    );
  }
}

/// One of the six faces, drawn from a smile (level 0) to a distressed face (level 5), in one stroke
/// weight and one colour. The drawing carries no meaning of its own: the number and the word do.
class _FacePainter extends CustomPainter {
  const _FacePainter({required this.color, required this.level, required this.stroke});
  final Color color;
  final int level;
  final double stroke;

  static const _mouthCurve = [0.20, 0.09, 0.0, -0.07, -0.14, -0.21];

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final line = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke
      ..strokeCap = StrokeCap.round;
    final dot = Paint()..color = color;
    final cx = w / 2;
    final eyeY = w * 0.40;
    final eyeDx = w * 0.17;

    // Eyes: dots, then slanted strokes for the strongest levels.
    for (final side in [-1.0, 1.0]) {
      final x = cx + side * eyeDx;
      if (level < 4) {
        canvas.drawCircle(Offset(x, eyeY), stroke * 0.9, dot);
      } else if (level == 4) {
        canvas.drawLine(Offset(x - side * w * 0.05, eyeY - w * 0.03), Offset(x + side * w * 0.05, eyeY + w * 0.03), line);
      } else {
        final squeezed = Path()
          ..moveTo(x + side * w * 0.06, eyeY - w * 0.06)
          ..lineTo(x - side * w * 0.05, eyeY)
          ..lineTo(x + side * w * 0.06, eyeY + w * 0.06);
        canvas.drawPath(squeezed, line);
      }
      // Brows: from level 3, tilting inward and down as the level rises.
      if (level >= 3) {
        final tilt = w * 0.025 * (level - 2);
        canvas.drawLine(
          Offset(x + side * w * 0.07, eyeY - w * 0.13 - tilt),
          Offset(x - side * w * 0.07, eyeY - w * 0.13 + tilt),
          line,
        );
      }
    }

    // Mouth: a curve from a smile to a frown; open at the worst, so 10 does not read like 8.
    if (level == 5) {
      canvas.drawOval(Rect.fromCenter(center: Offset(cx, w * 0.69), width: w * 0.28, height: w * 0.26), dot);
      return;
    }
    final mouthY = w * (0.64 + (level >= 3 ? 0.03 : 0));
    // The widest smile is half a circle; the other mouths are flatter curves.
    if (level == 0) {
      canvas.drawArc(Rect.fromCircle(center: Offset(cx, mouthY), radius: w * 0.2), 0, math.pi, false, line);
      return;
    }
    final path = Path()
      ..moveTo(cx - w * 0.2, mouthY)
      ..quadraticBezierTo(cx, mouthY + w * _mouthCurve[level] * 2, cx + w * 0.2, mouthY);
    canvas.drawPath(path, line);
  }

  @override
  bool shouldRepaint(_FacePainter old) => old.color != color || old.level != level || old.stroke != stroke;
}
