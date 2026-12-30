import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'press_target.dart';
import 'selection_row.dart';
import 'text_width.dart';
import 'theme_access.dart';

/// The words of a [PxDsCalendar], supplied and translated by the consumer. Month names, weekday
/// names and dates come from [MaterialLocalizations] instead.
@immutable
class PxDsCalendarStrings {
  const PxDsCalendarStrings({required this.today, required this.notAvailable, required this.previousMonth, required this.nextMonth});

  /// Said after the date of the current day.
  final String today;

  /// Said after the date of a day outside the limits.
  final String notAvailable;

  /// Names of the month buttons.
  final String previousMonth;
  final String nextMonth;
}

/// Calendar (DSP-12): one month of days, to see and choose a single day.
///
/// * Controlled: the consumer owns [selected]. Only year, month and day are used, and [onChanged]
///   gives a date without a time. Null [onChanged] makes it read-only.
/// * Days before [first] or after [last] are faded, cannot be chosen and are read as not available.
/// * The grid needs 336 dp: seven columns of 48, which grow up to 56. Give the calendar margins of
///   12 dp or less on a 360 dp phone. In less room the grid scrolls sideways.
/// * [dayValue] puts a short text under a day, bold on its own filled block, and the day numbers
///   turn muted, so a value never reads as a second date. Where four characters do not fit a column (large
///   text), every value is drawn as a dot and the selected day's value is written in full below.
/// * The month changes with the buttons or Page Up and Page Down, at once, and the height stays the
///   same in every month, unless [fixedHeight] is false.
/// * One Tab stop for the grid. Arrows move by day and week, Home and End within the week. Moving
///   focus does not select; Enter and Space do.
class PxDsCalendar extends StatefulWidget {
  const PxDsCalendar({
    super.key,
    required this.selected,
    required this.onChanged,
    required this.strings,
    this.first,
    this.last,
    this.today,
    this.initialMonth,
    this.onMonthChanged,
    this.firstDayOfWeek,
    this.dayValue,
    this.dayLabel,
    this.autofocus = false,
    this.fixedHeight = true,
  })  : assert(dayValue == null || dayLabel != null, 'dayValue needs dayLabel, so a screen reader hears the value'),
        assert(firstDayOfWeek == null || (firstDayOfWeek >= DateTime.monday && firstDayOfWeek <= DateTime.sunday), 'firstDayOfWeek is DateTime.monday to DateTime.sunday');

  final DateTime? selected;
  final ValueChanged<DateTime>? onChanged;
  final PxDsCalendarStrings strings;

  /// First and last day that can be chosen, both included.
  final DateTime? first;
  final DateTime? last;

  /// The current day. Defaults to the phone's date; pass it when working in another UTC offset.
  final DateTime? today;

  /// Month to open on. Defaults to the month of [selected], else of [today].
  final DateTime? initialMonth;

  /// Called with the first day of the month a person moves to, for example to load its values.
  final ValueChanged<DateTime>? onMonthChanged;

  /// [DateTime.monday] to [DateTime.sunday]. Defaults to the locale's.
  final int? firstDayOfWeek;

  /// A day's value, already formatted, of up to four characters. Null for a day without one.
  final String? Function(DateTime day)? dayValue;

  /// What a screen reader says for a day, with its date and value. Defaults to the full date.
  final String Function(DateTime day)? dayLabel;

  /// Puts the keyboard and the screen reader on the grid's Tab stop when the calendar appears, for
  /// example as the first control of a dialog.
  final bool autofocus;

  /// Keeps room for six weeks in every month, so nothing below moves when the month changes. False
  /// gives each month only its own weeks.
  final bool fixedHeight;

  @override
  State<PxDsCalendar> createState() => _PxDsCalendarState();
}

const _weeks = 6;
const _minColumn = PxDsTokens.sizeControlLg;
const _maxColumn = 56.0;

/// From the cell's edge to its fill: the selected outline and the gap inside it.
const _inset = PxDsTokens.borderWidthThick * 2;

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);
bool _sameMonth(DateTime a, DateTime b) => a.year == b.year && a.month == b.month;
int _daysIn(DateTime month) => DateTime(month.year, month.month + 1, 0).day;

class _PxDsCalendarState extends State<PxDsCalendar> {
  /// The month first shown, and whether another was shown since: only then is the title a live
  /// region, so it is not announced when the screen opens.
  DateTime? _firstMonth;
  var _monthChanged = false;
  final _nodes = [for (var d = 1; d <= 31; d++) FocusNode(debugLabel: 'PxDsCalendar day $d')];
  late DateTime _month;

  /// The day the keyboard is on, or last was, in the shown month.
  DateTime? _active;

  DateTime get _today => _dateOnly(widget.today ?? DateTime.now());
  DateTime? get _selected => widget.selected == null ? null : _dateOnly(widget.selected!);
  DateTime? get _first => widget.first == null ? null : _dateOnly(widget.first!);
  DateTime? get _last => widget.last == null ? null : _dateOnly(widget.last!);

  @override
  void initState() {
    super.initState();
    final start = _clamp(_dateOnly(widget.initialMonth ?? widget.selected ?? _today));
    _month = DateTime(start.year, start.month);
    if (widget.autofocus) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        final day = _tabStop;
        if (mounted && day != null) _nodes[day - 1].requestFocus();
      });
    }
  }

  @override
  void didUpdateWidget(PxDsCalendar old) {
    super.didUpdateWidget(old);
    final now = _selected;
    final before = old.selected == null ? null : _dateOnly(old.selected!);
    if (now != null && now != before) {
      _active = null;
      _month = DateTime(now.year, now.month);
    }
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  DateTime _clamp(DateTime d) {
    final first = _first, last = _last;
    if (last != null && d.isAfter(last)) return last;
    if (first != null && d.isBefore(first)) return first;
    return d;
  }

  bool _available(DateTime d) => _clamp(d) == d;

  /// Whether the month [by] months away has a day that can be chosen.
  bool _canGo(int by) {
    final month = DateTime(_month.year, _month.month + by);
    final first = _first, last = _last;
    return (last == null || !month.isAfter(last)) && (first == null || !DateTime(month.year, month.month + 1, 0).isBefore(first));
  }

  void _goMonth(int by) {
    setState(() {
      _month = DateTime(_month.year, _month.month + by);
      _active = null;
    });
    widget.onMonthChanged?.call(_month);
  }

  /// The day Tab lands on: where the keyboard was, the selected day, today, or the first available.
  int? get _tabStop {
    for (final d in [_active, _selected, _today]) {
      if (d != null && _sameMonth(d, _month) && _available(d)) return d.day;
    }
    for (var d = 1; d <= _daysIn(_month); d++) {
      if (_available(DateTime(_month.year, _month.month, d))) return d;
    }
    return null;
  }

  void _moveTo(DateTime target) {
    final day = _clamp(target);
    final changed = !_sameMonth(day, _month);
    setState(() {
      _active = day;
      _month = DateTime(day.year, day.month);
    });
    if (changed) widget.onMonthChanged?.call(_month);
    // After the build: a new month may put this day's node on another cell.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _nodes[day.day - 1].requestFocus();
    });
  }

  KeyEventResult _onKey(DateTime from, KeyEvent event, int weekStart) {
    if (event is! KeyDownEvent && event is! KeyRepeatEvent) return KeyEventResult.ignored;
    final forward = Directionality.of(context) == TextDirection.rtl ? -1 : 1;
    DateTime byDays(int n) => DateTime(from.year, from.month, from.day + n);
    DateTime byMonths(int n) {
      final month = DateTime(from.year, from.month + n);
      return DateTime(month.year, month.month, math.min(from.day, _daysIn(month)));
    }

    final column = (from.weekday - weekStart) % 7;
    final target = switch (event.logicalKey) {
      LogicalKeyboardKey.arrowRight => byDays(forward),
      LogicalKeyboardKey.arrowLeft => byDays(-forward),
      LogicalKeyboardKey.arrowDown => byDays(7),
      LogicalKeyboardKey.arrowUp => byDays(-7),
      LogicalKeyboardKey.home => byDays(-column),
      LogicalKeyboardKey.end => byDays(6 - column),
      LogicalKeyboardKey.pageDown => byMonths(1),
      LogicalKeyboardKey.pageUp => byMonths(-1),
      _ => null,
    };
    if (target == null) return KeyEventResult.ignored;
    _moveTo(target);
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final words = MaterialLocalizations.of(context);
    // MaterialLocalizations counts from Sunday = 0, DateTime from Monday = 1.
    final weekStart = widget.firstDayOfWeek ?? (words.firstDayOfWeekIndex == 0 ? DateTime.sunday : words.firstDayOfWeekIndex);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    final text = ds.type.textBodyMd.copyWith(color: c.colorTextDefault);
    final line = pxDsLineHeight(context, text);
    final offset = (_month.weekday - weekStart) % 7;
    final days = _daysIn(_month);
    final weeks = widget.fixedHeight ? _weeks : ((offset + days) / 7).ceil();

    final values = <int, String>{};
    if (widget.dayValue != null) {
      for (var d = 1; d <= days; d++) {
        final day = DateTime(_month.year, _month.month, d);
        final value = _available(day) ? widget.dayValue!(day) : null;
        if (value != null) values[d] = value;
      }
    }

    final stop = _tabStop;
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].skipTraversal = i + 1 != stop;
    }

    _firstMonth ??= _month;
    if (_month != _firstMonth) _monthChanged = true;

    final header = Row(children: [
      SquareIconButton(label: widget.strings.previousMonth, icon: rtl ? PxDsIcons.caretRight : PxDsIcons.caretLeft, onTap: _canGo(-1) ? () => _goMonth(-1) : null),
      Expanded(
        child: Semantics(
          container: true,
          header: true,
          liveRegion: _monthChanged,
          child: Text(words.formatMonthYear(_month), textAlign: TextAlign.center, style: ds.type.textTitleSm.copyWith(color: c.colorTextDefault)),
        ),
      ),
      SquareIconButton(label: widget.strings.nextMonth, icon: rtl ? PxDsIcons.caretLeft : PxDsIcons.caretRight, onTap: _canGo(1) ? () => _goMonth(1) : null),
    ]);

    return LayoutBuilder(builder: (context, constraints) {
      final column = (constraints.maxWidth / 7).clamp(_minColumn, _maxColumn);
      // Decided from the text size, not only from this month's values, so the grid does not move
      // when values load or the month changes.
      final asMarks = widget.dayValue != null && ['8.88', ...values.values].any((v) => pxDsTextWidth(context, v, text.copyWith(fontWeight: FontWeight.w700)) > column - 2 * _inset);
      final rowHeight = math.max(_minColumn, line + (widget.dayValue == null ? 0 : (asMarks ? PxDsTokens.space3 : line)) + 2 * _inset);

      Widget cell(int d) {
        if (d < 1 || d > days) return SizedBox(width: column, height: rowHeight);
        final day = DateTime(_month.year, _month.month, d);
        final available = _available(day);
        final isToday = day == _today;
        return SizedBox(
          width: column,
          height: rowHeight,
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) => _onKey(day, event, weekStart),
            child: _DayCell(
              key: ValueKey('px-calendar-day-$d'),
              day: words.formatDecimal(d),
              label: [
                widget.dayLabel?.call(day) ?? words.formatFullDate(day),
                if (isToday) widget.strings.today,
                if (!available) widget.strings.notAvailable,
              ].join(', '),
              value: values[d],
              hasValues: widget.dayValue != null,
              asMark: asMarks,
              selected: day == _selected,
              today: isToday,
              available: available,
              focusNode: _nodes[d - 1],
              onTap: available && widget.onChanged != null
                  ? () {
                      _active = day;
                      widget.onChanged!(day);
                    }
                  : null,
            ),
          ),
        );
      }

      final grid = Column(
        key: const Key('px-calendar-grid'),
        mainAxisSize: MainAxisSize.min,
        children: [
          ExcludeSemantics(
            child: Row(mainAxisSize: MainAxisSize.min, children: [
              for (var i = 0; i < 7; i++)
                SizedBox(
                  width: column,
                  child: Text(words.narrowWeekdays[(weekStart + i) % 7], textAlign: TextAlign.center, style: text.copyWith(color: c.colorTextMuted)),
                ),
            ]),
          ),
          const SizedBox(height: PxDsTokens.space1),
          for (var w = 0; w < weeks; w++) Row(mainAxisSize: MainAxisSize.min, children: [for (var i = 0; i < 7; i++) cell(w * 7 + i - offset + 1)]),
        ],
      );

      final selected = _selected;
      final selectedValue = selected != null && _sameMonth(selected, _month) ? values[selected.day] : null;
      return Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          SizedBox(width: math.min(constraints.maxWidth, column * 7), child: header),
          const SizedBox(height: PxDsTokens.space2),
          if (column * 7 > constraints.maxWidth + 0.01) SingleChildScrollView(scrollDirection: Axis.horizontal, child: grid) else grid,
          if (asMarks) ...[
            const SizedBox(height: PxDsTokens.space2),
            // The day's own name already says the value.
            ExcludeSemantics(child: Text(selectedValue == null ? '' : '${words.formatMediumDate(selected!)}: $selectedValue', key: const Key('px-calendar-value'), textAlign: TextAlign.center, style: text)),
          ],
        ],
      );
    });
  }
}

class _DayCell extends StatelessWidget {
  const _DayCell({
    super.key,
    required this.day,
    required this.label,
    required this.value,
    required this.hasValues,
    required this.asMark,
    required this.selected,
    required this.today,
    required this.available,
    required this.focusNode,
    required this.onTap,
  });

  final String day;
  final String label;
  final String? value;
  final bool hasValues;
  final bool asMark;
  final bool selected;
  final bool today;
  final bool available;
  final FocusNode focusNode;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final color = selected ? c.colorActionPrimaryFg : c.colorTextDefault;
    // With values, the number is the quiet part: the value is what the person came to read.
    final number = (selected || today ? ds.type.textTitleSm : ds.type.textBodyMd).copyWith(color: hasValues && !selected ? c.colorTextMuted : color);
    final target = PressTarget(
      onTap: onTap,
      focusNode: focusNode,
      builder: (states) => OutsideFocusRing(
        focused: states.contains(WidgetState.focused),
        child: Container(
          // The selected outline, then a gap the colour of the surface, then the fill.
          padding: const EdgeInsets.all(_inset - PxDsTokens.borderWidthThick),
          decoration: BoxDecoration(
            borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)),
            border: Border.all(color: selected ? c.colorActionPrimaryBg : const Color(0x00000000), width: PxDsTokens.borderWidthThick),
          ),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusSm)),
              color: selected ? c.colorActionPrimaryBg : null,
            ),
            foregroundDecoration: BoxDecoration(
              borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusSm)),
              color: pxDsStateLayer(states, color),
              border: today ? Border.all(color: selected ? c.colorActionPrimaryFg : c.colorBorderControl, width: PxDsTokens.borderWidthHairline) : null,
            ),
            child: Column(mainAxisSize: MainAxisSize.min, children: [
              Text(day, maxLines: 1, softWrap: false, overflow: TextOverflow.visible, style: number),
              if (hasValues && !asMark && value == null) Text('', style: ds.type.textBodyMd),
              if (hasValues && !asMark && value != null)
                Container(
                  key: const Key('px-calendar-value-block'),
                  width: double.infinity,
                  alignment: Alignment.center,
                  // On the selected fill the block takes the plain surface, so the same pair of colours applies.
                  decoration: BoxDecoration(color: selected ? c.colorSurfaceDefault : c.colorSurfaceSunken, borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusSm))),
                  child: Text(value!, maxLines: 1, softWrap: false, style: ds.type.textBodyMd.copyWith(color: c.colorTextDefault, fontWeight: FontWeight.w700)),
                ),
              if (hasValues && asMark)
                SizedBox(
                  height: PxDsTokens.space3,
                  child: value == null
                      ? null
                      : Align(
                          alignment: Alignment.topCenter,
                          child: Container(
                            key: const Key('px-calendar-mark'),
                            width: PxDsTokens.space2,
                            height: PxDsTokens.space2,
                            decoration: BoxDecoration(shape: BoxShape.circle, color: color),
                          ),
                        ),
                ),
            ]),
          ),
        ),
      ),
    );
    final interactive = onTap != null;
    return ListenableBuilder(
      listenable: focusNode,
      builder: (context, child) => Semantics(
        container: true,
        excludeSemantics: true,
        button: interactive || !available ? true : null,
        enabled: interactive || !available ? available : null,
        selected: selected,
        focusable: interactive,
        focused: interactive ? focusNode.hasFocus : null,
        label: label,
        onTap: onTap,
        child: child,
      ),
      child: available ? target : Opacity(opacity: PxDsTokens.opacityDisabled, child: target),
    );
  }
}
