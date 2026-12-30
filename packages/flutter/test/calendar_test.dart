import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

const _strings = PxDsCalendarStrings(today: 'today', notAvailable: 'not available', previousMonth: 'Previous month', nextMonth: 'Next month');

Widget _calendar({
  DateTime? selected,
  ValueChanged<DateTime>? onChanged,
  bool readOnly = false,
  DateTime? first,
  DateTime? last,
  DateTime? initialMonth,
  ValueChanged<DateTime>? onMonthChanged,
  int? firstDayOfWeek = DateTime.monday,
  String? Function(DateTime)? dayValue,
  double width = 336,
  double textScale = 1,
  TextDirection direction = TextDirection.ltr,
  PxDsBrand brand = PxDsBrand.px,
  Brightness brightness = Brightness.light,
}) =>
    themed(
      Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: SingleChildScrollView(
            child: Center(
              child: SizedBox(
                width: width,
                child: PxDsCalendar(
                  selected: selected,
                  onChanged: readOnly ? null : onChanged ?? (_) {},
                  first: first,
                  last: last,
                  today: DateTime(2026, 12, 24, 23, 30),
                  initialMonth: initialMonth,
                  onMonthChanged: onMonthChanged,
                  firstDayOfWeek: firstDayOfWeek,
                  dayValue: dayValue,
                  dayLabel: dayValue == null ? null : (d) => 'Day ${d.day}, ${dayValue(d) == null ? 'no entries' : 'highest ${dayValue(d)}'}',
                  strings: _strings,
                ),
              ),
            ),
          ),
        ),
      ),
      brand: brand,
      brightness: brightness,
    );

Finder _day(int d) => find.byKey(ValueKey('px-calendar-day-$d'));
SemanticsData _data(WidgetTester tester, String label) => tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();

/// Keeps the selection, like a screen would.
class _Host extends StatefulWidget {
  const _Host({this.start, this.first, this.last, this.direction = TextDirection.ltr});
  final DateTime? start;
  final DateTime? first;
  final DateTime? last;
  final TextDirection direction;
  @override
  State<_Host> createState() => _HostState();
}

class _HostState extends State<_Host> {
  late DateTime? value = widget.start;
  @override
  Widget build(BuildContext context) =>
      _calendar(selected: value, first: widget.first, last: widget.last, direction: widget.direction, onChanged: (d) => setState(() => value = d));
}

DateTime? _value(WidgetTester tester) => tester.state<_HostState>(find.byType(_Host)).value;

Future<void> _press(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pump();
  await tester.pump();
}

/// Moves with [keys] from the grid's Tab stop, then selects.
Future<DateTime?> _go(WidgetTester tester, List<LogicalKeyboardKey> keys) async {
  await _focusGrid(tester);
  for (final k in keys) {
    await _press(tester, k);
  }
  await _press(tester, LogicalKeyboardKey.enter);
  return _value(tester);
}

/// Tabs until a day has the focus.
Future<void> _focusGrid(WidgetTester tester) async {
  for (var i = 0; i < 4; i++) {
    await _press(tester, LogicalKeyboardKey.tab);
    if (FocusManager.instance.primaryFocus?.debugLabel?.startsWith('PxDsCalendar day') ?? false) return;
  }
  fail('Tab never reached the grid');
}

void main() {
  setUpAll(loadBundledFonts);

  group('month', () {
    testWidgets('shows the days of the month under the right weekday', (tester) async {
      await tester.pumpWidget(_calendar());
      expect(find.text('December 2026'), findsOneWidget);
      for (var d = 1; d <= 31; d++) {
        expect(_day(d), findsOneWidget);
      }
      // 1 December 2026 is a Tuesday: the second column when the week starts on Monday.
      final grid = tester.getRect(find.byKey(const Key('px-calendar-grid')));
      expect(tester.getRect(_day(1)).left, closeTo(grid.left + 48, 0.1));
      await tester.pumpWidget(_calendar(firstDayOfWeek: DateTime.sunday));
      expect(tester.getRect(_day(1)).left, closeTo(grid.left + 96, 0.1));
    });

    testWidgets('takes the first day of the week from the locale when none is given', (tester) async {
      await tester.pumpWidget(_calendar(firstDayOfWeek: null));
      final grid = tester.getRect(find.byKey(const Key('px-calendar-grid')));
      expect(tester.getRect(_day(1)).left, closeTo(grid.left + 96, 0.1)); // US English: Sunday
    });

    testWidgets('February has 28 or 29 days', (tester) async {
      await tester.pumpWidget(_calendar(initialMonth: DateTime(2027, 2)));
      expect(_day(28), findsOneWidget);
      expect(_day(29), findsNothing);
      await tester.pumpWidget(const SizedBox());
      await tester.pumpWidget(_calendar(initialMonth: DateTime(2028, 2)));
      expect(_day(29), findsOneWidget);
    });

    testWidgets('opens on the selected day, else today, inside the limits', (tester) async {
      Future<void> opens(String title, Widget w) async {
        await tester.pumpWidget(const SizedBox());
        await tester.pumpWidget(w);
        expect(find.text(title), findsOneWidget);
      }

      await opens('March 2026', _calendar(selected: DateTime(2026, 3, 5)));
      await opens('December 2026', _calendar());
      await opens('October 2026', _calendar(last: DateTime(2026, 10, 9)));
      await opens('January 2027', _calendar(first: DateTime(2027, 1, 9)));
    });

    testWidgets('the buttons change month and tell the consumer', (tester) async {
      final months = <DateTime>[];
      await tester.pumpWidget(_calendar(onMonthChanged: months.add));
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pump();
      expect(find.text('January 2027'), findsOneWidget);
      await tester.tap(find.bySemanticsLabel('Previous month'));
      await tester.pump();
      expect(months, [DateTime(2027), DateTime(2026, 12)]);
    });

    testWidgets('a button that leads only to unavailable days is disabled', (tester) async {
      final handle = tester.ensureSemantics();
      final months = <DateTime>[];
      await tester.pumpWidget(_calendar(first: DateTime(2026, 11, 30), last: DateTime(2026, 12, 24), onMonthChanged: months.add));
      expect(_data(tester, 'Next month').hasAction(SemanticsAction.tap), isFalse);
      expect(_data(tester, 'Previous month').hasAction(SemanticsAction.tap), isTrue);
      await tester.tap(find.bySemanticsLabel('Next month'));
      expect(months, isEmpty);
      handle.dispose();
    });

    testWidgets('keeps its height in every month', (tester) async {
      await tester.pumpWidget(_calendar(initialMonth: DateTime(2027, 2)));
      final height = tester.getSize(find.byType(PxDsCalendar)).height;
      for (var i = 0; i < 12; i++) {
        await tester.tap(find.bySemanticsLabel('Next month'));
        await tester.pump();
        expect(tester.getSize(find.byType(PxDsCalendar)).height, height);
      }
    });

    testWidgets('follows a selection made elsewhere', (tester) async {
      await tester.pumpWidget(_calendar(selected: DateTime(2026, 12, 2)));
      await tester.pumpWidget(_calendar(selected: DateTime(2026, 5, 2)));
      expect(find.text('May 2026'), findsOneWidget);
    });

    testWidgets('changes at once, with nothing animating', (tester) async {
      await tester.pumpWidget(_calendar());
      await tester.tap(find.bySemanticsLabel('Next month'));
      await tester.pump();
      List<Rect> cells() => [for (var d = 1; d <= 31; d++) tester.getRect(_day(d))];
      final atOnce = cells();
      expect(find.text('December 2026'), findsNothing);
      await tester.pumpAndSettle();
      expect(cells(), atOnce);
    });
  });

  group('selecting', () {
    testWidgets('a tap gives the date without a time', (tester) async {
      DateTime? got;
      await tester.pumpWidget(_calendar(onChanged: (d) => got = d));
      await tester.tap(_day(9));
      expect(got, DateTime(2026, 12, 9));
    });

    testWidgets('days outside the limits ignore taps; the limits themselves do not', (tester) async {
      final got = <int>[];
      await tester.pumpWidget(_calendar(first: DateTime(2026, 12, 5, 18), last: DateTime(2026, 12, 24, 1), onChanged: (d) => got.add(d.day)));
      for (final d in [4, 25, 5, 24]) {
        await tester.tap(_day(d));
      }
      expect(got, [5, 24]);
    });

    testWidgets('read-only days are not buttons', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_calendar(readOnly: true));
      final data = _data(tester, 'Wednesday, December 9, 2026');
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(data.flagsCollection.isButton, isFalse);
      handle.dispose();
    });
  });

  group('screen reader', () {
    testWidgets('each day is a button with its full date, selected, today and not available', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_calendar(selected: DateTime(2026, 12, 9), last: DateTime(2026, 12, 24)));
      final selected = _data(tester, 'Wednesday, December 9, 2026');
      expect(selected.flagsCollection.isButton, isTrue);
      expect(selected.flagsCollection.isSelected.toBoolOrNull(), isTrue);
      expect(_data(tester, 'Tuesday, December 8, 2026').flagsCollection.isSelected.toBoolOrNull(), isFalse);
      expect(find.bySemanticsLabel('Thursday, December 24, 2026, today'), findsOneWidget);
      final off = _data(tester, 'Friday, December 25, 2026, not available');
      expect(off.hasAction(SemanticsAction.tap), isFalse);
      expect(off.flagsCollection.isEnabled.toBoolOrNull(), isFalse);
      handle.dispose();
    });

    testWidgets('the month is a heading, live once it changes; weekday letters are hidden', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_calendar());
      final title = _data(tester, 'December 2026');
      expect(title.flagsCollection.isHeader, isTrue);
      expect(title.flagsCollection.isLiveRegion, isFalse);
      expect(find.bySemanticsLabel('M'), findsNothing);
      handle.dispose();
    });

    testWidgets('with values, the consumer names the day', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(_calendar(dayValue: (d) => d.day == 24 ? '0' : null));
      expect(find.bySemanticsLabel('Day 24, highest 0, today'), findsOneWidget);
      expect(find.bySemanticsLabel('Day 9, no entries'), findsOneWidget);
      handle.dispose();
    });
  });

  group('keyboard', () {
    const left = LogicalKeyboardKey.arrowLeft, right = LogicalKeyboardKey.arrowRight, up = LogicalKeyboardKey.arrowUp, down = LogicalKeyboardKey.arrowDown;
    final start = DateTime(2026, 12, 16); // a Wednesday
    for (final (name, keys, want) in [
      ('stays on the selected day', <LogicalKeyboardKey>[], DateTime(2026, 12, 16)),
      ('Right', [right], DateTime(2026, 12, 17)),
      ('Left', [left], DateTime(2026, 12, 15)),
      ('Down', [down], DateTime(2026, 12, 23)),
      ('Up', [up], DateTime(2026, 12, 9)),
      ('Home', [LogicalKeyboardKey.home], DateTime(2026, 12, 14)),
      ('End', [LogicalKeyboardKey.end], DateTime(2026, 12, 20)),
      ('Page Down', [LogicalKeyboardKey.pageDown], DateTime(2027, 1, 16)),
      ('Page Up', [LogicalKeyboardKey.pageUp], DateTime(2026, 11, 16)),
      ('across months', [up, up, up, left], DateTime(2026, 11, 24)),
    ]) {
      testWidgets(name, (tester) async {
        await tester.pumpWidget(_Host(start: start));
        expect(await _go(tester, keys), want);
      });
    }

    testWidgets('Page Down lands on the last day of a shorter month', (tester) async {
      await tester.pumpWidget(_Host(start: DateTime(2027, 1, 31)));
      expect(await _go(tester, [LogicalKeyboardKey.pageDown]), DateTime(2027, 2, 28));
    });

    testWidgets('stops at the limits', (tester) async {
      await tester.pumpWidget(_Host(start: DateTime(2026, 12, 23), first: DateTime(2026, 12, 22), last: DateTime(2026, 12, 24)));
      expect(await _go(tester, [right, right, right]), DateTime(2026, 12, 24));
      expect(await _go(tester, [up]), DateTime(2026, 12, 22));
      expect(await _go(tester, [LogicalKeyboardKey.pageUp]), DateTime(2026, 12, 22));
    });

    testWidgets('Left and Right swap in right-to-left', (tester) async {
      await tester.pumpWidget(_Host(start: start, direction: TextDirection.rtl));
      expect(await _go(tester, [right]), DateTime(2026, 12, 15));
    });

    testWidgets('the grid is one Tab stop, on today when nothing is selected', (tester) async {
      await tester.pumpWidget(const _Host());
      await _focusGrid(tester);
      expect(FocusManager.instance.primaryFocus!.debugLabel, 'PxDsCalendar day 24');
      await _press(tester, LogicalKeyboardKey.tab);
      expect(FocusManager.instance.primaryFocus?.debugLabel ?? '', isNot(startsWith('PxDsCalendar day')));
    });

    testWidgets('a focused day shows the focus ring', (tester) async {
      await tester.pumpWidget(const _Host());
      expect(find.byKey(const Key('px-focus-ring')), findsNothing);
      final handle = tester.ensureSemantics();
      await _focusGrid(tester);
      expect(_data(tester, 'Thursday, December 24, 2026, today').flagsCollection.isFocused.toBoolOrNull(), isTrue);
      await _press(tester, left);
      expect(_data(tester, 'Thursday, December 24, 2026, today').flagsCollection.isFocused.toBoolOrNull(), isFalse);
      await _press(tester, right);
      handle.dispose();
      expect(find.descendant(of: _day(24), matching: find.byKey(const Key('px-focus-ring'))), findsOneWidget);
    });
  });

  group('values', () {
    String? value(DateTime d) => switch (d.day) { 3 => '6.25', 9 => '0', 10 => '10', _ => null };

    testWidgets('show under the day; null shows nothing and 0 shows', (tester) async {
      await tester.pumpWidget(_calendar(dayValue: value));
      for (final (d, v) in [(3, '6.25'), (9, '0')]) {
        expect(find.descendant(of: _day(d), matching: find.text(v)), findsOneWidget);
      }
      final words = tester.widgetList<Text>(find.descendant(of: _day(4), matching: find.byType(Text))).map((t) => t.data).where((t) => t!.isNotEmpty);
      expect(words, ['4']);
      expect(find.byKey(const Key('px-calendar-mark')), findsNothing);
    });

    testWidgets('a value looks like data, not like a second day number', (tester) async {
      await tester.pumpWidget(_calendar(dayValue: value, selected: DateTime(2026, 12, 9)));
      final colors = Theme.of(tester.element(find.byType(PxDsCalendar))).extension<PxDsColors>()!;
      Text text(int d, String data) => tester.widget<Text>(find.descendant(of: _day(d), matching: find.text(data)));
      Color? block(int d) => (tester.widget<Container>(find.descendant(of: _day(d), matching: find.byKey(const Key('px-calendar-value-block')))).decoration! as BoxDecoration).color;
      expect(text(3, '3').style!.color, colors.colorTextMuted);
      expect(text(3, '6.25').style!.color, colors.colorTextDefault);
      expect(text(3, '6.25').style!.fontWeight, FontWeight.w700);
      expect(block(3), colors.colorSurfaceSunken);
      expect(block(9), colors.colorSurfaceDefault);
      expect(find.descendant(of: _day(4), matching: find.byKey(const Key('px-calendar-value-block'))), findsNothing);
    });

    testWidgets('a calendar without values keeps its day numbers in the main text colour', (tester) async {
      await tester.pumpWidget(_calendar());
      final colors = Theme.of(tester.element(find.byType(PxDsCalendar))).extension<PxDsColors>()!;
      expect(tester.widget<Text>(find.descendant(of: _day(3), matching: find.text('3'))).style!.color, colors.colorTextDefault);
    });

    testWidgets('are not shown on days that are not available', (tester) async {
      await tester.pumpWidget(_calendar(dayValue: (_) => '7', last: DateTime(2026, 12, 24)));
      expect(find.descendant(of: _day(25), matching: find.text('7')), findsNothing);
    });

    testWidgets('become marks at 200% text, with the selected value in full below', (tester) async {
      await tester.pumpWidget(_calendar(dayValue: value, textScale: 2, selected: DateTime(2026, 12, 3)));
      expect(find.byKey(const Key('px-calendar-mark')), findsNWidgets(3));
      expect(find.descendant(of: _day(3), matching: find.text('6.25')), findsNothing);
      expect(find.textContaining('6.25'), findsOneWidget);
      expect(tester.takeException(), isNull);
    });

    testWidgets('arriving late does not move the grid, at any text size', (tester) async {
      for (final scale in [1.0, 1.3, 2.0]) {
        await tester.pumpWidget(_calendar(dayValue: (_) => null, textScale: scale, selected: DateTime(2026, 12, 3)));
        final before = (tester.getSize(find.byType(PxDsCalendar)), tester.getRect(_day(31)));
        await tester.pumpWidget(_calendar(dayValue: value, textScale: scale, selected: DateTime(2026, 12, 3)));
        expect((tester.getSize(find.byType(PxDsCalendar)), tester.getRect(_day(31))), before);
      }
    });
  });

  group('size', () {
    testWidgets('columns are 48 to 56 wide and days at least 48 tall', (tester) async {
      for (final (width, column) in [(336.0, 48.0), (364.0, 52.0), (700.0, 56.0)]) {
        await tester.pumpWidget(_calendar(width: width));
        expect(tester.getSize(_day(9)).width, closeTo(column, 0.1));
        expect(tester.getSize(_day(9)).height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('scrolls sideways instead of shrinking or cutting below 336', (tester) async {
      await tester.pumpWidget(_calendar(width: 300));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(_day(9)).width, 48);
    });

    testWidgets('day values fit at text sizes with a fractional line height', (tester) async {
      for (final scale in [1.0, 1.1, 1.15, 1.2, 1.25, 1.3, 1.35, 1.5, 1.75, 2.0]) {
        for (final width in [336.0, 392.0]) {
          await tester.pumpWidget(_calendar(dayValue: (_) => '6', selected: DateTime(2026, 12, 3), textScale: scale, width: width));
          expect(tester.takeException(), isNull, reason: 'text $scale, width $width');
        }
      }
    });

    testWidgets('whole line heights keep the row height', (tester) async {
      for (final (scale, height) in [(1.0, 56.0), (2.0, 68.0)]) {
        await tester.pumpWidget(_calendar(dayValue: (_) => '6', textScale: scale));
        expect(tester.getSize(_day(9)).height, height, reason: 'text $scale');
      }
    });

    testWidgets('no text is cut at 200%', (tester) async {
      await tester.pumpWidget(_calendar(textScale: 2));
      expect(tester.takeException(), isNull);
      for (var d = 1; d <= 31; d++) {
        final cell = tester.getRect(_day(d));
        final text = tester.getRect(find.descendant(of: _day(d), matching: find.text('$d')));
        expect(cell.contains(text.topLeft) && cell.contains(text.bottomRight - const Offset(0.1, 0.1)), isTrue, reason: 'day $d');
      }
    });

    for (final brand in PxDsBrand.values) {
      for (final brightness in Brightness.values) {
        testWidgets('meets the tap target and contrast guidelines: ${brand.name} ${brightness.name}', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_calendar(selected: DateTime(2026, 12, 9), dayValue: (d) => d.day.isEven ? '6.25' : null, brand: brand, brightness: brightness));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  });

  testWidgets('the month title is a live region only after the month changes', (tester) async {
    final handle = tester.ensureSemantics();
    bool live(String label) => tester.getSemantics(find.bySemanticsLabel(label)).flagsCollection.isLiveRegion;
    await tester.pumpWidget(_calendar());
    expect(live('December 2026'), isFalse);

    await tester.tap(find.bySemanticsLabel('Next month'));
    await tester.pumpAndSettle();
    expect(live('January 2027'), isTrue);
    handle.dispose();
  });
}
