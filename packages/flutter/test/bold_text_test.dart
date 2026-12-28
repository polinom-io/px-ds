import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

/// The system's bold text setting (#260), with the real fonts: the test font has one weight.

const _calendarStrings = PxDsCalendarStrings(today: 'today', notAvailable: 'not available', previousMonth: 'Previous month', nextMonth: 'Next month');

const _type = PxDsTypography.standard;

/// The roles in the variable font, except display: display is already 700, the weight bold text asks for.
final _roles = <String, TextStyle>{
  'heading-lg': _type.textHeadingLg,
  'heading-md': _type.textHeadingMd,
  'heading-sm': _type.textHeadingSm,
  'title-md': _type.textTitleMd,
  'title-sm': _type.textTitleSm,
  'body-lg': _type.textBodyLg,
  'body-md': _type.textBodyMd,
  'body-sm': _type.textBodySm,
  'label-md': _type.textLabelMd,
  'label-sm': _type.textLabelSm,
  'caption-sm': _type.textCaptionSm,
};

/// Shows [child] on a page of [width], with the system settings the app would get from the phone.
Future<void> _pump(WidgetTester tester, Widget child, {required bool bold, double width = 360, double textScale = 1, bool scrolls = true}) async {
  tester.view.physicalSize = Size(width, 800);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(boldText: bold);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(themed(scrolls ? SingleChildScrollView(child: child) : child));
  await tester.pump(const Duration(seconds: 2)); // the button spinner appears after one second
}

Iterable<RenderParagraph> _paragraphs(WidgetTester tester) => tester.renderObjectList<RenderParagraph>(find.byType(RichText));

RenderParagraph _paragraph(WidgetTester tester, String text) => tester.renderObject<RenderParagraph>(find.descendant(of: find.text(text), matching: find.byType(RichText)));

/// Fails when a text is cut: a line left out, or a text kept on one line that is wider than its box.
void _expectNothingCut(WidgetTester tester, String reason) {
  expect(tester.takeException(), isNull, reason: reason);
  for (final p in _paragraphs(tester)) {
    final text = p.text.toPlainText();
    expect(p.didExceedMaxLines, isFalse, reason: '$reason: "$text"');
    if (p.softWrap) continue;
    // A calendar day number may draw over the inset of its cell, space-1 on each side.
    final room = p.size.width + (p.overflow == TextOverflow.visible ? 2 * PxDsTokens.space1 : 0.5);
    expect(p.getMaxIntrinsicWidth(double.infinity), lessThanOrEqualTo(room), reason: '$reason: "$text"');
  }
}

/// Fails when a word of [text] is split over two lines.
void _expectWordsWhole(WidgetTester tester, String text, String reason) {
  final p = _paragraph(tester, text);
  for (final word in RegExp('[^ ]+').allMatches(text)) {
    final lines = p.getBoxesForSelection(TextSelection(baseOffset: word.start, extentOffset: word.end)).map((b) => b.top).toSet();
    expect(lines, hasLength(1), reason: '$reason: "$text"');
  }
}

void main() {
  setUpAll(loadBundledFonts);

  group('text roles', () {
    _roles.forEach((name, style) {
      testWidgets('$name is bolder, so wider, with bold text on', (tester) async {
        Future<double> width({required bool bold}) async {
          await _pump(tester, Align(alignment: Alignment.topLeft, child: Text('Entry 128', style: style)), bold: bold);
          return tester.getSize(find.text('Entry 128')).width;
        }

        final normal = await width(bold: false);
        expect(await width(bold: true), greaterThan(normal));
      });
    });

    testWidgets('typed text is bolder too', (tester) async {
      Future<double> width({required bool bold}) async {
        await _pump(tester, PxDsTextField(label: 'Note', controller: TextEditingController(text: 'Left knee')), bold: bold);
        return tester.state<EditableTextState>(find.byType(EditableText)).renderEditable.getMaxIntrinsicWidth(double.infinity);
      }

      final normal = await width(bold: false);
      expect(await width(bold: true), greaterThan(normal));
    });
  });

  testWidgets('the label of the selected destination is drawn bold, with the setting off', (tester) async {
    Widget bar(int selected) => PxDsBottomNavigation(
          label: 'Main',
          selectedIndex: selected,
          onSelected: (_) {},
          destinations: const [PxDsDestination(label: 'History', icon: PxDsIcons.gear), PxDsDestination(label: 'Settings', icon: PxDsIcons.gear)],
        );
    await _pump(tester, bar(1), bold: false);
    final normal = _paragraph(tester, 'History').getMaxIntrinsicWidth(double.infinity);
    await _pump(tester, bar(0), bold: false);
    expect(_paragraph(tester, 'History').getMaxIntrinsicWidth(double.infinity), greaterThan(normal));
  });

  group('components that measure text count bold text', () {
    testWidgets('bottom navigation: no label is split at any width', (tester) async {
      const labels = ['Log', 'History', 'Body', 'Settings'];
      for (final textScale in [1.0, 1.5, 2.0]) {
        for (var width = 240.0; width <= 640; width += 2) {
          await _pump(
            tester,
            PxDsBottomNavigation(label: 'Main', selectedIndex: 0, onSelected: (_) {}, destinations: [for (final l in labels) PxDsDestination(label: l, icon: PxDsIcons.gear)]),
            bold: true,
            width: width,
            textScale: textScale,
          );
          for (final l in labels) {
            _expectWordsWhole(tester, l, 'width $width, text $textScale');
          }
        }
      }
    });

    testWidgets('slider: every step number fits its place', (tester) async {
      for (final textScale in [1.0, 2.0]) {
        for (var width = 280.0; width <= 640; width += 8) {
          await _pump(
            tester,
            PxDsSlider(label: 'Intensity', value: 100000, max: 100000, divisions: 10, minLabel: 'None', maxLabel: 'Most', semanticFormatter: (v) => '$v', onChanged: (_) {}),
            bold: true,
            width: width,
            textScale: textScale,
          );
          _expectNothingCut(tester, 'width $width, text $textScale');
        }
      }
    });

    testWidgets('calendar: every day value fits its column', (tester) async {
      for (final textScale in [1.0, 1.2, 1.25, 1.5, 2.0]) {
        for (var width = 368.0; width <= 480; width += 1) {
          await _pump(
            tester,
            PxDsCalendar(selected: null, onChanged: (_) {}, today: DateTime(2026, 12, 24), dayValue: (_) => '8.88', dayLabel: (d) => '$d', strings: _calendarStrings),
            bold: true,
            width: width,
            textScale: textScale,
          );
          _expectNothingCut(tester, 'width $width, text $textScale');
        }
      }
    });

    testWidgets('list row: the value moves below the title when its bold form needs more than half the row', (tester) async {
      const value = '1,284 mg daily';
      var moved = 0;
      for (var width = 200.0; width <= 320; width++) {
        Future<bool> below({required bool bold}) async {
          await _pump(tester, const PxDsListRow(title: 'Dose', value: value), bold: bold, width: width);
          expect(_paragraph(tester, value).getBoxesForSelection(const TextSelection(baseOffset: 0, extentOffset: value.length)).map((b) => b.top).toSet(), hasLength(1), reason: 'width $width');
          return tester.getRect(find.text(value)).top >= tester.getRect(find.text('Dose')).bottom;
        }

        final normal = await below(bold: false);
        if (await below(bold: true) && !normal) moved++;
      }
      expect(moved, greaterThan(0), reason: 'the bold form is wider, so it moves at some width where the normal one does not');
    });
  });

  group('nothing is cut or overflows at 200% with bold text on', () {
    final painStrings = PxDsPainScaleStrings(
      noPain: 'No pain',
      moderate: 'Moderate',
      worstPain: 'Worst pain',
      faces: const ['None', 'Mild', 'Moderate', 'Severe', 'Very severe', 'Worst'],
      announce: (v, word) => '$v, $word',
    );
    final components = <String, Widget Function()>{
      'buttons': () => Column(children: [
            for (final size in PxDsButtonSize.values) PxDsButton(label: 'Save entry', size: size, onPressed: () {}),
            PxDsButton(label: 'Save entry', loading: true, loadingLabel: 'Saving', onPressed: () {}),
          ]),
      'text field and select': () => Column(children: [
            PxDsTextField(label: 'Work email', required: true, helper: 'We reply within one business day.', maxLength: 150, remainingLabel: (n) => '$n characters left', controller: TextEditingController(text: 'x' * 142)),
            const PxDsTextField(label: 'Company', error: 'Enter your company name.'),
            PxDsSelect<String>(label: 'Intensity', value: 'mid', onChanged: (_) {}, options: const [PxDsSelectOption(value: 'mid', label: 'Medium')], helper: 'How strong it is right now.'),
          ]),
      'switch, checkbox and radio group': () => Column(children: [
            PxDsSwitch(label: 'Reminders', description: 'Daily at 9:00', value: true, onChanged: (_) {}),
            PxDsCheckbox(label: 'I agree to the privacy policy', value: false, error: 'Accept the terms to continue.', onChanged: (_) {}),
            PxDsRadioGroup<String>(label: 'How often?', value: 'weekly', onChanged: (_) {}, options: const [PxDsRadioOption(value: 'weekly', label: 'Every week', description: 'On Mondays')]),
          ]),
      'slider and pain scales': () => Column(children: [
            PxDsSlider(label: 'Intensity', value: 6.25, minLabel: 'No pain', maxLabel: 'Worst pain', semanticFormatter: (v) => '$v', onChanged: (_) {}),
            PxDsPainScale(label: 'How strong is the pain right now?', value: 6, strings: painStrings, onChanged: (_) {}),
            PxDsPainScale(variant: PxDsPainScaleVariant.faces, label: 'Faces', value: 4, strings: painStrings, onChanged: (_) {}),
          ]),
      'alert, card and divider': () => Column(children: [
            PxDsAlert(tone: PxDsAlertTone.danger, title: 'Payment failed', body: 'Check your connection.', actionLabel: 'Try again', onAction: () {}),
            const PxDsCard(exponent: 'x³', title: 'Strategy', body: 'The highest-degree term.'),
            const PxDsDivider(label: 'or'),
          ]),
      'dialog': () => PxDsDialog(
            title: 'Delete this entry?',
            message: "This removes the pain entry from your history. You can't undo this.",
            alert: true,
            actions: [PxDsButton(label: 'Keep entry', onPressed: () {}), PxDsButton(label: 'Delete entry', variant: PxDsButtonVariant.danger, onPressed: () {})],
          ),
      'tabs': () => const PxDsTabs(label: 'Views', tabs: [PxDsTab(label: 'List', content: Text('Entries, newest first.')), PxDsTab(label: 'Chart', content: Text('Intensity over time.'))]),
      'list rows and stats': () => Column(children: [
            PxDsListRow(title: 'Tuesday 22, 14:30', subtitle: 'Left knee, front', value: '6.25', onTap: () {}),
            const PxDsStatGroup(stats: [PxDsStat(value: '5.42', label: 'Average, 0\u00A0to\u00A010'), PxDsStat(value: '10.00', label: 'Highest'), PxDsStat(value: '12', label: 'Medications')]),
          ]),
      'data table': () => PxDsTable(caption: 'Entries this week', columns: const [PxDsTableColumn('Day'), PxDsTableColumn('Area'), PxDsTableColumn('Highest', numeric: true)], rows: const [['Monday', 'Left knee, front', '6.25']]),
      'side navigation': () => SizedBox(
            height: 500,
            child: PxDsSideNavigation(label: 'Main', selectedIndex: 0, onSelected: (_) {}, destinations: const [PxDsDestination(label: 'Log', icon: PxDsIcons.bell), PxDsDestination(label: 'Settings', icon: PxDsIcons.gear)]),
          ),
      'date and time picker': () => PxDsDateTimePicker(
            title: 'When did it start?',
            initial: DateTime.utc(2026, 12, 24, 14),
            latest: DateTime.utc(2026, 12, 24, 13),
            utcOffset: Duration.zero,
            use24HourFormat: false,
            strings: PxDsDateTimePickerStrings(
              calendar: _calendarStrings,
              done: 'Done',
              cancel: 'Cancel',
              hourLater: 'One hour later',
              hourEarlier: 'One hour earlier',
              minuteLater: 'One minute later',
              minuteEarlier: 'One minute earlier',
              timeAdjusted: (time) => 'Changed to $time.',
              utcOffset: (offset) => 'UTC',
            ),
          ),
    };
    components.forEach((name, build) {
      testWidgets(name, (tester) async {
        await _pump(tester, build(), bold: true, textScale: 2, scrolls: name != 'date and time picker'); // the picker scrolls by itself
        _expectNothingCut(tester, name);
      });
    });
  });
}
