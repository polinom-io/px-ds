import 'dart:ui' show Tristate;

import 'package:flutter/foundation.dart';
import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

final _strings = PxDsDateTimePickerStrings(
  calendar: const PxDsCalendarStrings(today: 'today', notAvailable: 'not available, in the future', previousMonth: 'Previous month', nextMonth: 'Next month'),
  done: 'Done',
  cancel: 'Cancel',
  hourLater: 'One hour later',
  hourEarlier: 'One hour earlier',
  minuteLater: 'One minute later',
  minuteEarlier: 'One minute earlier',
  timeAdjusted: (time) => 'That time is in the future. Changed to $time.',
  utcOffset: (offset) => 'UTC ${offset.isNegative ? 'minus' : 'plus'} ${offset.inHours.abs()} hours',
);

const _offset = Duration(hours: -3);

/// The instant of a wall clock time in [_offset].
DateTime _at(int day, int hour, int minute, [int second = 0]) => DateTime.utc(2026, 12, day, hour, minute, second).subtract(_offset);

/// The limit in most tests: Thursday 24 December 2026, 10:15.
final _now = _at(24, 10, 15, 40);

const _open = Key('open');
const _hour = Key('px-picker-hour');
const _minute = Key('px-picker-minute');

/// What the picker returned, and whether it closed.
class _Result {
  bool closed = false;
  DateTime? value;
}

Future<_Result> _show(
  WidgetTester tester, {
  DateTime? initial,
  DateTime? latest,
  bool limited = true,
  Duration offset = _offset,
  bool? use24HourFormat = true,
  Size size = const Size(360, 800),
  double textScale = 1,
  PxDsBrand brand = PxDsBrand.px,
  Brightness brightness = Brightness.light,
}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
  final result = _Result();
  await tester.pumpWidget(themed(
    Builder(
      builder: (context) => TextButton(
        key: _open,
        onPressed: () async {
          result.value = await showPxDsDateTimePicker(
            context: context,
            title: 'When did it start?',
            initial: initial ?? _at(22, 14, 30),
            latest: limited ? latest ?? _now : null,
            utcOffset: offset,
            use24HourFormat: use24HourFormat,
            firstDayOfWeek: DateTime.monday,
            strings: _strings,
          );
          result.closed = true;
        },
        child: const Text('Open'),
      ),
    ),
    brand: brand,
    brightness: brightness,
  ));
  await tester.tap(find.byKey(_open));
  await tester.pumpAndSettle();
  return result;
}

Finder _day(int d) => find.byKey(ValueKey('px-calendar-day-$d'));

Future<void> _tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> _tapLabel(WidgetTester tester, String label) => _tap(tester, find.bySemanticsLabel(label));

Future<void> _type(WidgetTester tester, Key field, String text) async {
  await tester.ensureVisible(find.byKey(field));
  await tester.enterText(find.byKey(field), text);
  await tester.pumpAndSettle();
}

Future<void> _key(WidgetTester tester, LogicalKeyboardKey key) async {
  await tester.sendKeyEvent(key);
  await tester.pumpAndSettle();
}

String _text(WidgetTester tester, Key field) => tester.widget<TextField>(find.byKey(field)).controller!.text;
String _summary(WidgetTester tester) => tester.widget<Text>(find.byKey(const Key('px-picker-summary'))).data!;
SemanticsData _data(WidgetTester tester, String label) => tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();
Finder get _message => find.byKey(const Key('px-picker-message'));

/// Tabs until [found] says the focus is where it should be.
Future<void> _tabTo(WidgetTester tester, bool Function(FocusNode node) found) async {
  for (var i = 0; i < 20; i++) {
    if (found(FocusManager.instance.primaryFocus!)) return;
    await _key(tester, LogicalKeyboardKey.tab);
  }
  fail('Tab never reached it');
}

bool Function(FocusNode) _named(String name) => (n) => n.debugLabel?.startsWith(name) ?? false;

/// The spoken name around what has the focus.
String _nameOf(FocusNode node) {
  var name = '';
  node.context!.visitAncestorElements((e) {
    final w = e.widget;
    if (w is Semantics && w.properties.label != null) name = w.properties.label!;
    return name.isEmpty;
  });
  return name;
}

/// A language that always writes 24 hours, as Spanish does.
class _Always24 extends DefaultMaterialLocalizations {
  const _Always24();
  @override
  TimeOfDayFormat timeOfDayFormat({bool alwaysUse24HourFormat = false}) => TimeOfDayFormat.HH_colon_mm;
}

class _Always24Delegate extends LocalizationsDelegate<MaterialLocalizations> {
  const _Always24Delegate();
  @override
  bool isSupported(Locale locale) => true;
  @override
  Future<MaterialLocalizations> load(Locale locale) => SynchronousFuture(const _Always24());
  @override
  bool shouldReload(_) => false;
}

void main() {
  setUpAll(loadBundledFonts);

  group('result', () {
    testWidgets('opens on the initial day and time', (tester) async {
      await _show(tester);
      expect(find.text('When did it start?'), findsOneWidget);
      expect(_data(tester, 'Tuesday, December 22, 2026').flagsCollection.isSelected, Tristate.isTrue);
      expect((_text(tester, _hour), _text(tester, _minute)), ('14', '30'));
      expect(_summary(tester), startsWith('Tuesday, December 22, 2026, 14:30'));
      expect(_message, findsNothing);
    });

    testWidgets('Done returns the chosen moment in UTC', (tester) async {
      final result = await _show(tester);
      await _tap(tester, _day(21));
      await _type(tester, _hour, '9');
      await _type(tester, _minute, '05');
      await _tap(tester, find.text('Done'));
      expect(result.value, _at(21, 9, 5));
      expect(result.value!.isUtc, isTrue);
    });

    testWidgets('returns the initial moment untouched when nothing changed', (tester) async {
      final initial = _at(22, 14, 30, 17);
      final result = await _show(tester, initial: initial);
      await _tap(tester, find.text('Done'));
      expect(result.value, initial);
    });

    testWidgets('accepts an initial moment in local time', (tester) async {
      final result = await _show(tester, initial: _at(22, 14, 30).toLocal());
      expect(_summary(tester), contains('14:30'));
      await _tap(tester, find.text('Done'));
      expect(result.value, _at(22, 14, 30));
    });

    for (final (name, close) in <(String, Future<void> Function(WidgetTester))>[
      ('Cancel', (t) => _tap(t, find.text('Cancel'))),
      ('the close button', (t) => _tap(t, find.byTooltip('Close'))),
      ('Escape', (t) => _key(t, LogicalKeyboardKey.escape)),
      (
        'Escape from a field',
        (t) async {
          await t.tap(find.byKey(_hour));
          await _key(t, LogicalKeyboardKey.escape);
        }
      ),
      (
        'back',
        (t) async {
          await t.binding.handlePopRoute();
          await t.pumpAndSettle();
        }
      ),
    ]) {
      testWidgets('$name returns nothing', (tester) async {
        final result = await _show(tester);
        await _tap(tester, _day(21));
        await close(tester);
        expect(result.closed, isTrue);
        expect(result.value, isNull);
      });
    }

    testWidgets('a tap outside the panel returns nothing', (tester) async {
      final result = await _show(tester, size: const Size(900, 900));
      await tester.tapAt(const Offset(4, 4));
      await tester.pumpAndSettle();
      expect((result.closed, result.value), (true, null));
    });
  });

  group('limit', () {
    testWidgets('days after it cannot be chosen; without one they can', (tester) async {
      await _show(tester);
      // The picker marks the real current day, so the label also says "today" when the test runs on it.
      final afterLimit = find.bySemanticsLabel(RegExp(r'^Friday, December 25, 2026(, today)?, not available, in the future$'));
      expect(tester.getSemantics(afterLimit).getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      await _tap(tester, _day(25));
      expect(_summary(tester), startsWith('Tuesday, December 22'));
      await _tap(tester, find.text('Cancel'));

      final result = await _show(tester, limited: false);
      await _tap(tester, _day(25));
      await _tap(tester, find.text('Done'));
      expect(result.value, _at(25, 14, 30));
    });

    testWidgets('is included, to the minute', (tester) async {
      final result = await _show(tester, initial: _at(24, 10, 14));
      await _tapLabel(tester, 'One minute later');
      expect(_message, findsNothing);
      expect(_data(tester, 'One minute later').hasAction(SemanticsAction.tap), isFalse);
      await _tap(tester, find.text('Done'));
      expect(result.value, _at(24, 10, 15));
    });

    testWidgets('choosing its day with a later time moves the time and says so', (tester) async {
      final result = await _show(tester);
      await _tap(tester, _day(24));
      expect((_text(tester, _hour), _text(tester, _minute)), ('10', '15'));
      expect(find.text('That time is in the future. Changed to 10:15.'), findsOneWidget);
      expect(tester.getSemantics(_message).getSemanticsData().flagsCollection.isLiveRegion, isTrue);
      await _tap(tester, find.text('Done'));
      expect(result.value, _at(24, 10, 15));
    });

    testWidgets('a later time typed before Done keeps the dialog open once', (tester) async {
      final result = await _show(tester, initial: _at(24, 9, 0));
      await _type(tester, _hour, '11');
      expect(_message, findsNothing, reason: 'not while typing');
      await _tap(tester, find.text('Done'));
      expect(result.closed, isFalse);
      expect(_message, findsOneWidget);
      expect(_text(tester, _hour), '10');
      await _tap(tester, find.text('Done'));
      expect(result.value, _at(24, 10, 15));
    });

    testWidgets('the message scrolls into view on a phone', (tester) async {
      await _show(tester, use24HourFormat: false);
      await tester.tap(_day(24));
      await tester.pumpAndSettle();
      final message = tester.getRect(_message);
      expect(message.bottom, lessThanOrEqualTo(tester.getRect(find.byType(SingleChildScrollView).first).bottom));
      expect(_message.hitTestable(), findsOneWidget);
    });

    testWidgets('a mouse click on Done shows the moved time first too', (tester) async {
      debugDefaultTargetPlatformOverride = TargetPlatform.macOS;
      final result = await _show(tester, initial: _at(24, 9, 0));
      await tester.tap(find.byKey(_hour), kind: PointerDeviceKind.mouse);
      await _type(tester, _hour, '11');
      await tester.tap(find.text('Done'), kind: PointerDeviceKind.mouse);
      await tester.pumpAndSettle();
      debugDefaultTargetPlatformOverride = null;
      expect(result.closed, isFalse);
      expect(_message, findsOneWidget);
    });

    testWidgets('the message goes away with the next change', (tester) async {
      await _show(tester);
      await _tap(tester, _day(24));
      expect(_message, findsOneWidget);
      await _tapLabel(tester, 'One hour earlier');
      expect(_message, findsNothing);
      expect(_summary(tester), contains('09:15'));
    });

    testWidgets('an initial moment after it opens at the limit, with the message', (tester) async {
      await _show(tester, initial: _at(26, 8, 0));
      expect(_summary(tester), startsWith('Thursday, December 24, 2026, 10:15'));
      expect(_message, findsOneWidget);
    });
  });

  group('time', () {
    testWidgets('the buttons move by an hour or a minute, across the hour', (tester) async {
      await _show(tester, initial: _at(22, 14, 59));
      await _tapLabel(tester, 'One minute later');
      expect(_summary(tester), contains('15:00'));
      await _tapLabel(tester, 'One minute earlier');
      expect(_summary(tester), contains('14:59'));
      await _tapLabel(tester, 'One hour later');
      expect(_summary(tester), contains('15:59'));
      await _tapLabel(tester, 'One hour earlier');
      expect(_summary(tester), contains('14:59'));
    });

    testWidgets('the buttons never change the day', (tester) async {
      await _show(tester, initial: _at(22, 23, 59));
      for (final (label, on) in [('One hour later', false), ('One minute later', false), ('One hour earlier', true), ('One minute earlier', true)]) {
        expect(_data(tester, label).hasAction(SemanticsAction.tap), on, reason: label);
      }
      await _type(tester, _hour, '0');
      await _type(tester, _minute, '0');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      for (final (label, on) in [('One hour later', true), ('One minute later', true), ('One hour earlier', false), ('One minute earlier', false)]) {
        expect(_data(tester, label).hasAction(SemanticsAction.tap), on, reason: label);
      }
    });

    testWidgets('impossible digits are not accepted', (tester) async {
      await _show(tester);
      await _type(tester, _hour, '2');
      await _type(tester, _hour, '24');
      expect(_text(tester, _hour), '2');
      await _type(tester, _minute, '5');
      await _type(tester, _minute, '60');
      expect(_text(tester, _minute), '5');
      await _type(tester, _minute, '5a');
      expect(_text(tester, _minute), '5');
    });

    testWidgets('an empty field goes back to its value, and Done waits for a second tap', (tester) async {
      final result = await _show(tester);
      await _type(tester, _hour, '');
      await _tap(tester, find.text('Done'));
      expect(result.closed, isFalse);
      expect(_text(tester, _hour), '14');
      await _tap(tester, find.text('Done'));
      expect(result.value, _at(22, 14, 30));
    });

    testWidgets('a typed time survives choosing a day', (tester) async {
      final result = await _show(tester);
      await _type(tester, _hour, '8');
      await _tap(tester, _day(20));
      await _tap(tester, find.text('Done'));
      expect(result.value, _at(20, 8, 30));
    });

    testWidgets('a tap selects the digits, so typing replaces them', (tester) async {
      await _show(tester);
      await tester.tap(find.byKey(_hour));
      await tester.pumpAndSettle();
      final controller = tester.widget<TextField>(find.byKey(_hour)).controller!;
      expect(controller.selection, const TextSelection(baseOffset: 0, extentOffset: 2));
    });
  });

  group('12-hour clock', () {
    testWidgets('shows the day period, and the buttons cross noon', (tester) async {
      await _show(tester, use24HourFormat: false, initial: _at(22, 11, 30));
      expect(_text(tester, _hour), '11');
      expect(_data(tester, 'AM').flagsCollection.isSelected, Tristate.isTrue);
      await _tapLabel(tester, 'One hour later');
      expect(_text(tester, _hour), '12');
      expect(_data(tester, 'PM').flagsCollection.isSelected, Tristate.isTrue);
      expect(_summary(tester), contains('12:30 PM'));
    });

    testWidgets('typing keeps the period, and the options change it', (tester) async {
      final result = await _show(tester, use24HourFormat: false);
      expect(_text(tester, _hour), '2');
      await _type(tester, _hour, '12');
      await _tapLabel(tester, 'AM');
      expect(_summary(tester), contains('12:30 AM'));
      await _type(tester, _hour, '13');
      expect(_text(tester, _hour), '12');
      await _tap(tester, find.text('Done'));
      expect(result.value, _at(22, 0, 30));
    });

    testWidgets('PM is not available when it is after the limit', (tester) async {
      await _show(tester, use24HourFormat: false, initial: _at(24, 9, 0));
      expect(_data(tester, 'PM').hasAction(SemanticsAction.tap), isFalse);
      expect(_data(tester, 'PM').flagsCollection.isEnabled, Tristate.isFalse);
    });

    testWidgets('follows the phone by default', (tester) async {
      await _show(tester, use24HourFormat: null);
      expect(find.text('AM'), findsOneWidget);
      await _tap(tester, find.text('Cancel'));
      tester.platformDispatcher.alwaysUse24HourFormatTestValue = true;
      addTearDown(tester.platformDispatcher.clearAlwaysUse24HourTestValue);
      await _show(tester, use24HourFormat: null);
      expect(find.text('AM'), findsNothing);
    });
  });

  testWidgets('a language that always writes 24 hours keeps them, unless the consumer asks for 12', (tester) async {
    for (final (use24, period) in [(null, findsNothing), (false, findsOneWidget)]) {
      await tester.pumpWidget(themed(Builder(
        builder: (context) => Localizations.override(
          context: context,
          delegates: const [_Always24Delegate()],
          child: PxDsDateTimePicker(key: ValueKey(use24), title: 'When?', initial: _at(22, 14, 30), utcOffset: _offset, use24HourFormat: use24, strings: _strings),
        ),
      )));
      await tester.pumpAndSettle();
      expect(find.text('PM'), period);
      expect(_summary(tester), contains(use24 == null ? '14:30' : '2:30 PM'));
    }
  });

  group('offset', () {
    testWidgets('hidden when it is the phone\'s, shown and read when it is not', (tester) async {
      final instant = _at(22, 14, 30);
      final phone = instant.toLocal().timeZoneOffset;
      await _show(tester, offset: phone);
      expect(_summary(tester), isNot(contains('UTC')));
      await _tap(tester, find.text('Cancel'));

      final other = phone == const Duration(hours: -3) ? const Duration(hours: 2) : const Duration(hours: -3);
      final sign = other.isNegative ? '−' : '+';
      await _show(tester, offset: other, latest: _at(30, 0, 0));
      expect(_summary(tester), endsWith('UTC${sign}0${other.inHours.abs()}:00'));
      expect(find.bySemanticsLabel(RegExp('UTC ${other.isNegative ? 'minus' : 'plus'} ${other.inHours.abs()} hours\$')), findsOneWidget);
    });

    testWidgets('today and the days are those of the offset', (tester) async {
      // 23:30 on the 24th in UTC-3 is already the 25th in UTC.
      final late = _at(24, 23, 30);
      final result = await _show(tester, initial: late, latest: late);
      expect(_summary(tester), startsWith('Thursday, December 24, 2026, 23:30'));
      await _tap(tester, _day(23));
      await _tap(tester, find.text('Done'));
      expect(result.value, _at(23, 23, 30));
    });
  });

  group('keyboard', () {
    testWidgets('starts on the chosen day', (tester) async {
      await _show(tester);
      expect(FocusManager.instance.primaryFocus!.debugLabel, 'PxDsCalendar day 22');
    });

    testWidgets('gives the focus back to the control that opened it', (tester) async {
      await _show(tester);
      await _key(tester, LogicalKeyboardKey.escape);
      final node = Focus.of(tester.element(find.text('Open')));
      node.requestFocus();
      await tester.pumpAndSettle();
      await _key(tester, LogicalKeyboardKey.enter);
      expect(find.byType(PxDsDateTimePicker), findsOneWidget);
      await _key(tester, LogicalKeyboardKey.escape);
      expect(node.hasPrimaryFocus, isTrue);
    });

    testWidgets('Enter on a day selects it and keeps the dialog open', (tester) async {
      final result = await _show(tester);
      await _key(tester, LogicalKeyboardKey.arrowLeft);
      await _key(tester, LogicalKeyboardKey.enter);
      expect(result.closed, isFalse);
      expect(_summary(tester), startsWith('Monday, December 21'));
    });

    testWidgets('Up and Down step a field, and Enter checks it without closing', (tester) async {
      final result = await _show(tester);
      await _tabTo(tester, _named('PxDsDateTimePicker hour'));
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_summary(tester), contains('15:30'));
      await _key(tester, LogicalKeyboardKey.arrowDown);
      await _key(tester, LogicalKeyboardKey.arrowDown);
      expect(_summary(tester), contains('13:30'));
      await _tabTo(tester, _named('PxDsDateTimePicker minute'));
      await _key(tester, LogicalKeyboardKey.arrowUp);
      expect(_summary(tester), contains('13:31'));
      await tester.enterText(find.byKey(_minute), '07');
      await tester.testTextInput.receiveAction(TextInputAction.done);
      await tester.pumpAndSettle();
      expect(result.closed, isFalse);
      expect(_summary(tester), contains('13:07'));
      expect(FocusManager.instance.primaryFocus!.debugLabel, 'PxDsDateTimePicker minute');
    });

    testWidgets('leaving a field checks it', (tester) async {
      await _show(tester, initial: _at(24, 9, 0));
      await tester.tap(find.byKey(_hour));
      await tester.enterText(find.byKey(_hour), '20');
      await _key(tester, LogicalKeyboardKey.tab);
      expect(_message, findsOneWidget);
      expect(_text(tester, _hour), '10');
    });

    testWidgets('goes field, later, earlier, then the actions', (tester) async {
      await _show(tester);
      await _tabTo(tester, _named('PxDsDateTimePicker hour'));
      final order = <String>[];
      for (var i = 0; i < 8; i++) {
        final focus = FocusManager.instance.primaryFocus!;
        order.add(_nameOf(focus));
        await _key(tester, LogicalKeyboardKey.tab);
      }
      expect(order, [
        'Hour',
        'One hour later',
        'One hour earlier',
        'Minute',
        'One minute later',
        'One minute earlier',
        'Cancel',
        'Done',
      ]);
    });
  });

  group('screen reader', () {
    testWidgets('names the dialog and reads each field with its value', (tester) async {
      await _show(tester);
      expect(find.byWidgetPredicate((w) => w is Semantics && w.properties.role == SemanticsRole.dialog && w.properties.label == 'When did it start?'), findsOneWidget);
      expect(_data(tester, 'Hour').value, '14');
      expect(_data(tester, 'Hour').flagsCollection.isTextField, isTrue);
      expect(_data(tester, 'Minute').value, '30');
    });

    testWidgets('reads field, later, earlier, although later is drawn first', (tester) async {
      await _show(tester);
      final names = [for (final n in tester.semantics.simulatedAccessibilityTraversal()) n.label];
      final from = names.indexOf('Hour');
      expect(names.sublist(from, from + 6), ['Hour', 'One hour later', 'One hour earlier', 'Minute', 'One minute later', 'One minute earlier']);
    });

    testWidgets('says the summary only after a change, not on opening nor on each digit', (tester) async {
      await _show(tester);
      SemanticsData summary() => tester.getSemantics(find.byKey(const Key('px-picker-summary'))).getSemanticsData();
      expect(summary().flagsCollection.isLiveRegion, isFalse);
      await _type(tester, _hour, '1');
      expect(_summary(tester), contains('14:30'));
      await _tap(tester, _day(21));
      expect(summary().flagsCollection.isLiveRegion, isTrue);
    });
  });

  group('layout', () {
    double top(WidgetTester t, Finder f) => t.getTopLeft(f).dy;

    testWidgets('fills a phone, with the time under the calendar', (tester) async {
      await _show(tester);
      expect(top(tester, find.byKey(_hour)), greaterThan(top(tester, _day(31))));
      expect(tester.getSize(find.byKey(const Key('px-calendar-grid'))).width, 336);
      expect(tester.getRect(find.byType(PxDsDateTimePicker)), const Rect.fromLTWH(0, 0, 360, 800));
      expect(tester.takeException(), isNull);
    });

    testWidgets('leaves no empty week between the calendar and the time on a phone', (tester) async {
      await _show(tester);
      double gap(int lastDay) => top(tester, find.text('Hour')) - tester.getRect(_day(lastDay)).bottom;
      expect(gap(31), PxDsTokens.space4);
      await _tapLabel(tester, 'Previous month'); // November 2026 has six weeks from Monday
      expect(gap(30), PxDsTokens.space4);
    });

    testWidgets('keeps the panel, and so its month buttons, still when the month changes', (tester) async {
      await _show(tester, size: const Size(700, 900));
      final before = tester.getRect(find.bySemanticsLabel('Previous month'));
      await _tapLabel(tester, 'Previous month');
      expect(tester.getRect(find.bySemanticsLabel('Previous month')), before);
    });

    testWidgets('puts the time beside the calendar from 600 dp', (tester) async {
      await _show(tester, size: const Size(600, 900));
      final grid = tester.getRect(find.byKey(const Key('px-calendar-grid')));
      expect(grid.width, greaterThanOrEqualTo(336));
      expect(tester.getTopLeft(find.byKey(_hour)).dx, greaterThan(grid.right));
      expect(tester.takeException(), isNull);
    });

    testWidgets('puts it below at 200% text even on a wide window', (tester) async {
      await _show(tester, size: const Size(900, 1400), textScale: 2, use24HourFormat: false);
      expect(top(tester, find.byKey(_hour)), greaterThan(top(tester, _day(31))));
      expect(tester.takeException(), isNull);
    });

    testWidgets('keeps the labels on one line at 200% text', (tester) async {
      await _show(tester, textScale: 2);
      expect(tester.getSize(find.text('Minute')).height, tester.getSize(find.text('December 2026')).height);
    });

    for (final size in const [Size(320, 480), Size(360, 640), Size(740, 360)]) {
      testWidgets('scrolls between a fixed header and footer on ${size.width.round()} by ${size.height.round()}, at 200% too', (tester) async {
        for (final scale in [1.0, 2.0]) {
          await _show(tester, size: size, textScale: scale, use24HourFormat: false);
          expect(tester.takeException(), isNull);
          expect(find.text('Done').hitTestable(), findsOneWidget);
          await _tap(tester, find.text('Cancel'));
        }
      });
    }

    testWidgets('the footer stays above the keyboard', (tester) async {
      await _show(tester);
      tester.view.viewInsets = const FakeViewPadding(bottom: 300);
      await tester.pumpAndSettle();
      expect(tester.getBottomLeft(find.text('Done')).dy, lessThan(500));
      expect(tester.takeException(), isNull);
    });

    testWidgets('turning the phone keeps the date, the time and the month', (tester) async {
      await _show(tester);
      await _tap(tester, _day(20));
      await _tapLabel(tester, 'Previous month');
      await _type(tester, _hour, '7');
      tester.view.physicalSize = const Size(800, 360);
      await tester.pumpAndSettle();
      expect(find.text('November 2026'), findsOneWidget);
      expect(_text(tester, _hour), '7');
      expect(_summary(tester), startsWith('Sunday, December 20'));
      expect(tester.takeException(), isNull);
    });

    for (final brand in PxDsBrand.values) {
      for (final brightness in Brightness.values) {
        testWidgets('meets the tap target and contrast guidelines: ${brand.name} ${brightness.name}', (tester) async {
          await _show(tester, size: const Size(360, 1100), use24HourFormat: false, brand: brand, brightness: brightness);
          await _tap(tester, _day(24));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        });
      }
    }
  });
}
