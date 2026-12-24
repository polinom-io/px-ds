import 'dart:math' as math;

import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'button.dart';
import 'calendar.dart';
import 'dialog_panel.dart';
import 'field_label.dart';
import 'icon.dart';
import 'press_target.dart';
import 'selection_row.dart';
import 'theme_access.dart';

/// The words of a [PxDsDateTimePicker], supplied and translated by the consumer. "Hour", "Minute",
/// the day periods and dates come from [MaterialLocalizations] instead.
@immutable
class PxDsDateTimePickerStrings {
  const PxDsDateTimePickerStrings({
    required this.calendar,
    required this.done,
    required this.cancel,
    required this.hourLater,
    required this.hourEarlier,
    required this.minuteLater,
    required this.minuteEarlier,
    required this.timeAdjusted,
    required this.utcOffset,
  });

  final PxDsCalendarStrings calendar;
  final String done;
  final String cancel;

  /// Names of the step buttons ("One hour later").
  final String hourLater;
  final String hourEarlier;
  final String minuteLater;
  final String minuteEarlier;

  /// Says that the time was after the limit, and what it is now: "That time is in the future.
  /// Changed to 10:15, the current time."
  final String Function(String time) timeAdjusted;

  /// How a screen reader says an offset ("UTC minus 3 hours").
  final String Function(Duration offset) utcOffset;
}

/// Shows a [PxDsDateTimePicker] and returns the chosen moment in UTC, or null when it was
/// cancelled: with Cancel, the close button, Escape, back or a tap outside.
///
/// The parameters are those of [PxDsDateTimePicker].
Future<DateTime?> showPxDsDateTimePicker({
  required BuildContext context,
  required String title,
  required DateTime initial,
  required Duration utcOffset,
  required PxDsDateTimePickerStrings strings,
  DateTime? latest,
  bool? use24HourFormat,
  int? firstDayOfWeek,
}) =>
    showDialog<DateTime>(
      context: context,
      barrierColor: PxDsThemeData.of(context).colors.colorScrim,
      barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
      useSafeArea: false, // the picker fills a phone and keeps its content inside the safe areas
      builder: (context) => PxDsDateTimePicker(
        title: title,
        initial: initial,
        utcOffset: utcOffset,
        strings: strings,
        latest: latest,
        use24HourFormat: use24HourFormat,
        firstDayOfWeek: firstDayOfWeek,
      ),
    );

/// Date and time picker (INP-09, variant With time): one day and one time, chosen together. Usually
/// shown with [showPxDsDateTimePicker]; the widget pops its route with the result.
///
/// * [initial] and [latest] are instants, in UTC or local time. On screen they are always in
///   [utcOffset], which never changes with the day, so no time is skipped or repeated. The offset
///   shows when it differs from the phone's.
/// * [latest] is included, to the minute. A later time, typed or left over from another day, moves
///   to it and a message says so. Done then keeps the dialog open, so the change is seen first.
/// * It fills windows under 600 dp, with the time under the calendar. On wider ones it is a panel
///   with the time beside the calendar, where that fits.
class PxDsDateTimePicker extends StatefulWidget {
  const PxDsDateTimePicker({
    super.key,
    required this.title,
    required this.initial,
    required this.utcOffset,
    required this.strings,
    this.latest,
    this.use24HourFormat,
    this.firstDayOfWeek,
  });

  /// What the date is for: "When did it start?".
  final String title;
  final DateTime initial;
  final Duration utcOffset;
  final PxDsDateTimePickerStrings strings;

  /// The last moment that can be chosen. Pass the current time to refuse the future.
  final DateTime? latest;

  /// Defaults to the phone's setting, and to 24 hours in languages that always write them.
  final bool? use24HourFormat;

  /// [DateTime.monday] to [DateTime.sunday]. Defaults to the locale's.
  final int? firstDayOfWeek;

  @override
  State<PxDsDateTimePicker> createState() => _PxDsDateTimePickerState();
}

/// From this window width the picker is a panel.
const _panelFrom = 600.0;
const _calendarMin = PxDsTokens.sizeControlLg * 7;

class _PxDsDateTimePickerState extends State<PxDsDateTimePicker> {
  // Keep their state when the layout changes, for example when the phone is turned.
  final _calendarKey = GlobalKey();
  final _timeKey = GlobalKey();
  final _messageKey = GlobalKey();

  final _hour = TextEditingController();
  final _minute = TextEditingController();
  late final FocusNode _hourFocus = FocusNode(debugLabel: 'PxDsDateTimePicker hour')..addListener(() => _onFocus(_hourFocus, _hour));
  late final FocusNode _minuteFocus = FocusNode(debugLabel: 'PxDsDateTimePicker minute')..addListener(() => _onFocus(_minuteFocus, _minute));

  /// The chosen date and time as the clock in the given offset shows them. Kept as UTC values, so
  /// the phone's own time zone never moves them.
  late DateTime _wall;
  late final DateTime _today = _toWall(DateTime.now());
  bool _hour24 = true;
  bool _adjusted = false;
  bool _changed = false;

  DateTime _toWall(DateTime instant) {
    final w = instant.toUtc().add(widget.utcOffset);
    return DateTime.utc(w.year, w.month, w.day, w.hour, w.minute);
  }

  DateTime? get _latest => widget.latest == null ? null : _toWall(widget.latest!);
  bool _isLate(DateTime wall) => _latest != null && wall.isAfter(_latest!);

  @override
  void initState() {
    super.initState();
    _wall = _toWall(widget.initial);
    _limit();
    if (_adjusted) _showMessage();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    final words = MaterialLocalizations.of(context);
    final before = _hour24;
    _hour24 = widget.use24HourFormat ?? hourFormat(of: words.timeOfDayFormat(alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context))) != HourFormat.h;
    if (_hour.text.isEmpty || before != _hour24) _write();
  }

  @override
  void dispose() {
    _hour.dispose();
    _minute.dispose();
    _hourFocus.dispose();
    _minuteFocus.dispose();
    super.dispose();
  }

  void _onFocus(FocusNode node, TextEditingController text) {
    if (!mounted) return;
    if (node.hasFocus) {
      _selectAll(text);
    } else {
      _check();
    }
  }

  void _selectAll(TextEditingController text) => text.selection = TextSelection(baseOffset: 0, extentOffset: text.text.length);

  /// Moves a time after the limit back to it.
  void _limit() {
    _adjusted = _isLate(_wall);
    if (_adjusted) _wall = _latest!;
  }

  /// Puts the chosen time in the fields.
  void _write() {
    final h = _wall.hour;
    void set(TextEditingController field, String text) {
      if (field.text != text) field.value = TextEditingValue(text: text, selection: TextSelection.collapsed(offset: text.length));
    }

    set(_hour, _hour24 ? h.toString().padLeft(2, '0') : '${_onDial(h)}');
    set(_minute, _wall.minute.toString().padLeft(2, '0'));
  }

  static int _onDial(int hour) => hour % 12 == 0 ? 12 : hour % 12;

  void _set(DateTime wall) => setState(() {
        if (wall != _wall) _changed = true;
        _wall = wall;
        _limit();
        _write();
        if (_adjusted) _showMessage();
      });

  /// On a phone the message can be below the edge, and a time must not change unseen.
  void _showMessage() => WidgetsBinding.instance.addPostFrameCallback((_) {
        final message = _messageKey.currentContext;
        if (message != null) Scrollable.ensureVisible(message, alignmentPolicy: ScrollPositionAlignmentPolicy.keepVisibleAtEnd);
      });

  /// Takes in what was typed. False when a field had no time, or the time had to move.
  bool _check() {
    var hour = int.tryParse(_hour.text);
    final minute = int.tryParse(_minute.text);
    if (hour != null && !_hour24) hour = hour == 0 ? null : hour % 12 + (_wall.hour >= 12 ? 12 : 0);
    final typed = DateTime.utc(_wall.year, _wall.month, _wall.day, hour ?? _wall.hour, minute ?? _wall.minute);
    if (typed == _wall) {
      _write(); // an empty field, or "9" for "09"
      return hour != null && minute != null;
    }
    _set(typed);
    return hour != null && minute != null && !_adjusted;
  }

  void _pickDay(DateTime day) {
    _check();
    _set(DateTime.utc(day.year, day.month, day.day, _wall.hour, _wall.minute));
  }

  /// Whether the time can move by [step] without leaving the day or passing the limit.
  bool _canStep(Duration step) {
    final to = _wall.add(step);
    return to.day == _wall.day && !_isLate(to);
  }

  void _step(Duration step) {
    _check();
    if (_canStep(step)) _set(_wall.add(step));
  }

  void _stepField(Duration step, TextEditingController text) {
    _step(step);
    _selectAll(text);
  }

  DateTime _inPeriod(bool pm) => DateTime.utc(_wall.year, _wall.month, _wall.day, _wall.hour % 12 + (pm ? 12 : 0), _wall.minute);

  void _pickPeriod(bool pm) {
    _check();
    final to = _inPeriod(pm);
    if (!_isLate(to)) _set(to);
  }

  void _done() {
    if (!_check()) return;
    // The same minute as at the start: give back the moment as it came, with its seconds.
    final same = _wall == _toWall(widget.initial);
    Navigator.pop(context, same ? widget.initial.toUtc() : _wall.subtract(widget.utcOffset));
  }

  String _time(MaterialLocalizations words) {
    final time = TimeOfDay(hour: _wall.hour, minute: _wall.minute);
    final minute = _wall.minute.toString().padLeft(2, '0');
    if (_hour24) return '${_wall.hour.toString().padLeft(2, '0')}:$minute';
    // A language that always writes 24 hours has no 12-hour form of its own to use.
    if (hourFormat(of: words.timeOfDayFormat()) == HourFormat.h) return words.formatTimeOfDay(time);
    return '${_onDial(_wall.hour)}:$minute ${_wall.hour < 12 ? words.anteMeridiemAbbreviation : words.postMeridiemAbbreviation}';
  }

  static String _offsetText(Duration offset) {
    final minutes = offset.inMinutes.abs();
    String two(int n) => n.toString().padLeft(2, '0');
    return 'UTC${offset.isNegative ? '\u2212' : '+'}${two(minutes ~/ 60)}:${two(minutes % 60)}';
  }

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final words = MaterialLocalizations.of(context);
    final strings = widget.strings;
    final body = ds.type.textBodyMd.copyWith(color: c.colorTextDefault);
    final fullScreen = MediaQuery.sizeOf(context).width < _panelFrom;
    final day = DateTime(_wall.year, _wall.month, _wall.day);
    final latest = _latest;

    final calendar = PxDsCalendar(
      key: _calendarKey,
      selected: day,
      onChanged: _pickDay,
      strings: strings.calendar,
      last: latest == null ? null : DateTime(latest.year, latest.month, latest.day),
      today: DateTime(_today.year, _today.month, _today.day),
      firstDayOfWeek: widget.firstDayOfWeek,
      autofocus: true,
      // A panel is centred: a new height would move the month buttons under the finger.
      fixedHeight: !fullScreen,
    );

    final columnWidth = _columnWidth(context, [words.timePickerHourLabel, words.timePickerMinuteLabel]);
    const hour = Duration(hours: 1);
    const minute = Duration(minutes: 1);
    final colonWidth = MediaQuery.textScalerOf(context).scale(PxDsTokens.space4);
    final clock = Row(
      key: _timeKey,
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.end,
      textDirection: TextDirection.ltr, // hours come before minutes in every language
      children: [
        _TimeField(
          key: const Key('px-picker-hour-part'),
          fieldKey: const Key('px-picker-hour'),
          width: columnWidth,
          order: 0,
          label: words.timePickerHourLabel,
          controller: _hour,
          focusNode: _hourFocus,
          min: 0,
          max: _hour24 ? 23 : 12,
          laterLabel: strings.hourLater,
          earlierLabel: strings.hourEarlier,
          onLater: _canStep(hour) ? () => _step(hour) : null,
          onEarlier: _canStep(-hour) ? () => _step(-hour) : null,
          onKeyStep: (by) => _stepField(hour * by, _hour),
          onTap: () => _selectAll(_hour),
          onSubmitted: _check,
        ),
        SizedBox(
          width: colonWidth,
          // Level with the fields: above the lower button.
          child: Padding(
            padding: const EdgeInsets.only(bottom: PxDsTokens.sizeControlLg),
            child: ConstrainedBox(
              constraints: BoxConstraints(minHeight: _fieldHeight(context)),
              child: Center(heightFactor: 1, child: ExcludeSemantics(child: Text(':', style: ds.type.textTitleMd.copyWith(color: c.colorTextDefault)))),
            ),
          ),
        ),
        _TimeField(
          key: const Key('px-picker-minute-part'),
          fieldKey: const Key('px-picker-minute'),
          width: columnWidth,
          order: 3,
          label: words.timePickerMinuteLabel,
          controller: _minute,
          focusNode: _minuteFocus,
          min: 0,
          max: 59,
          laterLabel: strings.minuteLater,
          earlierLabel: strings.minuteEarlier,
          onLater: _canStep(minute) ? () => _step(minute) : null,
          onEarlier: _canStep(-minute) ? () => _step(-minute) : null,
          onKeyStep: (by) => _stepField(minute * by, _minute),
          onTap: () => _selectAll(_minute),
          onSubmitted: _check,
        ),
      ],
    );

    final pm = _wall.hour >= 12;
    final time = Column(mainAxisSize: MainAxisSize.min, children: [
      clock,
      if (!_hour24) ...[
        const SizedBox(height: PxDsTokens.space3),
        Wrap(spacing: PxDsTokens.space2, runSpacing: PxDsTokens.space2, alignment: WrapAlignment.center, children: [
          for (final (order, label, isPm) in [(6, words.anteMeridiemAbbreviation, false), (7, words.postMeridiemAbbreviation, true)])
            _ordered(order, _PeriodOption(label: label, selected: pm == isPm, onTap: _isLate(_inPeriod(isPm)) ? null : () => _pickPeriod(isPm))),
        ]),
      ],
    ]);

    // The offset is compared at the chosen moment: the phone's own changes during the year.
    final offsetDiffers = _wall.subtract(widget.utcOffset).toLocal().timeZoneOffset != widget.utcOffset;
    final summary = '${words.formatFullDate(day)}, ${_time(words)}';
    final notes = Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
      Semantics(
        container: true,
        liveRegion: _changed, // not on opening, when the screen reader reads the title
        child: Text(
          offsetDiffers ? '$summary ${_offsetText(widget.utcOffset)}' : summary,
          key: const Key('px-picker-summary'),
          semanticsLabel: offsetDiffers ? '$summary, ${strings.utcOffset(widget.utcOffset)}' : null,
          style: body,
        ),
      ),
      if (_adjusted) ...[
        const SizedBox(height: PxDsTokens.space2),
        Semantics(
          key: _messageKey,
          container: true,
          liveRegion: true,
          child: Row(key: const Key('px-picker-message'), crossAxisAlignment: CrossAxisAlignment.start, children: [
            PxDsIcon(PxDsIcons.info, size: PxDsTokens.sizeIconMd, color: c.colorTextDefault),
            const SizedBox(width: PxDsTokens.space2),
            Expanded(child: Text(strings.timeAdjusted(_time(words)), style: body)),
          ]),
        ),
      ],
    ]);

    return DialogPanel(
      title: widget.title,
      fullScreen: fullScreen,
      actions: [
        PxDsButton(label: strings.cancel, variant: PxDsButtonVariant.ghost, onPressed: () => Navigator.pop(context)),
        PxDsButton(label: strings.done, onPressed: _done),
      ],
      child: LayoutBuilder(builder: (context, constraints) {
        final timeWidth = columnWidth * 2 + colonWidth;
        final beside = constraints.maxWidth >= _calendarMin + PxDsTokens.space6 + timeWidth;
        final Widget parts = beside
            ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
                Expanded(child: calendar),
                const SizedBox(width: PxDsTokens.space6),
                SizedBox(width: timeWidth, child: _timeGroup(time)),
              ])
            : Column(mainAxisSize: MainAxisSize.min, children: [
                calendar,
                const SizedBox(height: PxDsTokens.space4),
                _timeGroup(time),
              ]);
        return Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          parts,
          const SizedBox(height: PxDsTokens.space4),
          notes,
        ]);
      }),
    );
  }

  /// Tab goes field, later, earlier, although "later" is drawn above the field.
  static Widget _timeGroup(Widget time) => FocusTraversalGroup(
        policy: OrderedTraversalPolicy(),
        child: Semantics(container: true, explicitChildNodes: true, child: time),
      );
}

/// Places a control in the reading order of the time part, for Tab and for screen readers.
Widget _ordered(int order, Widget child) => FocusTraversalOrder(
      order: NumericFocusOrder(order.toDouble()),
      child: Semantics(sortKey: OrdinalSortKey(order.toDouble()), child: child),
    );

double _textWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(text: TextSpan(text: text, style: style), textDirection: TextDirection.ltr, textScaler: MediaQuery.textScalerOf(context))..layout();
  final width = painter.width;
  painter.dispose();
  return width.ceilToDouble();
}

/// Wide enough for two digits, for the labels on one line, and for a finger.
double _columnWidth(BuildContext context, List<String> labels) {
  final type = PxDsThemeData.of(context).type;
  return [
    PxDsTokens.space16,
    _textWidth(context, '88', type.textTitleMd) + 2 * PxDsTokens.space3,
    for (final l in labels) _textWidth(context, l, type.textTitleSm) + PxDsTokens.space2, // room for inherited letter spacing
  ].reduce(math.max);
}

double _fieldHeight(BuildContext context) {
  final style = PxDsThemeData.of(context).type.textTitleMd;
  return math.max(PxDsTokens.sizeControlLg, MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height! + 2 * PxDsTokens.space2);
}

/// Accepts up to two digits that can still be a time; anything else leaves the field as it was.
class _TimeFormatter extends TextInputFormatter {
  const _TimeFormatter(this.min, this.max);
  final int min;
  final int max;

  @override
  TextEditingValue formatEditUpdate(TextEditingValue oldValue, TextEditingValue newValue) {
    final text = newValue.text;
    if (text.isEmpty) return newValue;
    if (!RegExp(r'^[0-9]{1,2}$').hasMatch(text)) return oldValue;
    final n = int.parse(text);
    return n >= min && n <= max ? newValue : oldValue;
  }
}

/// One part of the time: its label, a "later" button, the field and an "earlier" button.
class _TimeField extends StatelessWidget {
  const _TimeField({
    super.key,
    required this.fieldKey,
    required this.width,
    required this.order,
    required this.label,
    required this.controller,
    required this.focusNode,
    required this.min,
    required this.max,
    required this.laterLabel,
    required this.earlierLabel,
    required this.onLater,
    required this.onEarlier,
    required this.onKeyStep,
    required this.onTap,
    required this.onSubmitted,
  });

  final Key fieldKey;
  final double width;
  final int order;
  final String label;
  final TextEditingController controller;
  final FocusNode focusNode;
  final int min;
  final int max;
  final String laterLabel;
  final String earlierLabel;
  final VoidCallback? onLater;
  final VoidCallback? onEarlier;
  final ValueChanged<int> onKeyStep;
  final VoidCallback onTap;
  final VoidCallback onSubmitted;

  KeyEventResult _onKey(FocusNode _, KeyEvent event) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final by = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowUp => 1,
      LogicalKeyboardKey.arrowDown => -1,
      _ => 0,
    };
    if (by == 0) return KeyEventResult.ignored;
    onKeyStep(by);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    OutlineInputBorder border(Color color, double width) => OutlineInputBorder(
          borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)),
          borderSide: BorderSide(color: color, width: width),
        );
    final rest = border(c.colorBorderControl, PxDsTokens.borderWidthHairline);
    return SizedBox(
      width: width,
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        FieldLabel(label),
        _ordered(order + 1, SquareIconButton(label: laterLabel, icon: PxDsIcons.caretUp, onTap: onLater)),
        _ordered(
          order,
          Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _onKey,
            child: MergeSemantics(
              child: Semantics(
                label: label,
                child: SizedBox(
                  height: _fieldHeight(context),
                  child: TextField(
                    key: fieldKey,
                    controller: controller,
                    focusNode: focusNode,
                    keyboardType: TextInputType.number,
                    textInputAction: TextInputAction.done,
                    inputFormatters: [_TimeFormatter(min, max)],
                    textAlign: TextAlign.center,
                    textAlignVertical: TextAlignVertical.center,
                    expands: true,
                    maxLines: null,
                    onTap: onTap,
                    // A press on Done must not check the field first: Done does it, and stays open
                    // if the time has to move.
                    onTapOutside: (_) {},
                    // Keeps the focus, for the keyboard; only the on-screen keyboard goes away.
                    onEditingComplete: () {
                      onSubmitted();
                      SystemChannels.textInput.invokeMethod<void>('TextInput.hide');
                    },
                    style: ds.type.textTitleMd.copyWith(color: c.colorTextDefault),
                    cursorColor: c.colorTextDefault,
                    decoration: InputDecoration(
                      isDense: true,
                      filled: true,
                      fillColor: c.colorSurfaceDefault,
                      contentPadding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space1),
                      enabledBorder: rest,
                      border: rest,
                      focusedBorder: border(c.colorFocusRing, PxDsTokens.borderWidthFocus),
                    ),
                  ),
                ),
              ),
            ),
          ),
        ),
        _ordered(order + 2, SquareIconButton(label: earlierLabel, icon: PxDsIcons.caretDown, onTap: onEarlier)),
      ]),
    );
  }
}

/// AM or PM. The chosen one differs by fill, outline and weight.
class _PeriodOption extends StatelessWidget {
  const _PeriodOption({required this.label, required this.selected, required this.onTap});
  final String label;
  final bool selected;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final color = selected ? c.colorActionPrimaryFg : c.colorTextDefault;
    final option = PressTarget(
      onTap: onTap,
      builder: (states) => PxDsFocusFrame(
        focused: states.contains(WidgetState.focused),
        radius: PxDsTokens.radiusMd,
        child: Container(
          constraints: const BoxConstraints(minWidth: PxDsTokens.sizeControlLg, minHeight: PxDsTokens.sizeControlLg),
          padding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space2),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)),
            color: selected ? c.colorActionPrimaryBg : null,
            border: Border.all(
              color: selected ? c.colorActionPrimaryBg : c.colorBorderControl,
              width: selected ? PxDsTokens.borderWidthThick : PxDsTokens.borderWidthHairline,
            ),
          ),
          foregroundDecoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)),
            color: pxDsStateLayer(states, color),
          ),
          child: Center(
            widthFactor: 1,
            heightFactor: 1,
            child: Text(label, style: (selected ? ds.type.textTitleSm : ds.type.textBodyMd).copyWith(color: color)),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      enabled: onTap != null,
      selected: selected,
      inMutuallyExclusiveGroup: true,
      label: label,
      onTap: onTap,
      child: onTap == null ? Opacity(opacity: PxDsTokens.opacityDisabled, child: option) : option,
    );
  }
}
