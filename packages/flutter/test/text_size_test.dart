import 'package:material_ui/material_ui.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

final _painStrings = PxDsPainScaleStrings(
  noPain: 'No pain',
  moderate: 'Moderate',
  worstPain: 'Worst pain',
  faces: const ['No pain', 'Mild', 'Moderate', 'Strong', 'Severe', 'Worst'],
  announce: (v, word) => '$v, $word',
);

/// Every run of text smaller than 16 pt under the root, as "text @ size".
List<String> _small(WidgetTester tester) {
  final found = <String>[];
  void visit(InlineSpan span, double? inherited) {
    final size = span.style?.fontSize ?? inherited;
    if (span is TextSpan) {
      final text = span.text;
      // Icon fonts and the drawn icons carry no words; only words have a reading size.
      if (text != null && text.trim().isNotEmpty && (size ?? 14) < 16) found.add('$text @ $size');
      for (final child in span.children ?? const <InlineSpan>[]) {
        visit(child, size);
      }
    }
  }

  void walk(RenderObject node) {
    if (node is RenderParagraph) {
      visit(node.text, null);
      // The paragraph's own style too, even when only its child spans draw words: size checks and
      // inspection tools read that one (#226).
      final own = node.text.style?.fontSize ?? 14;
      if (node.text.toPlainText(includePlaceholders: false).trim().isNotEmpty && own < 16) found.add('${node.text.toPlainText()} @ $own (paragraph style)');
    }
    if (node is RenderEditable && node.text != null) visit(node.text!, null);
    node.visitChildren(walk);
  }

  walk(tester.binding.rootElement!.renderObject!);
  return found;
}

Future<void> _expectAllAtLeast16(WidgetTester tester, Widget child) async {
  await tester.pumpWidget(themed(SingleChildScrollView(child: child)));
  await tester.pump(const Duration(seconds: 2)); // the button spinner appears after one second
  expect(_small(tester), isEmpty);
}

void main() {
  testWidgets('button, in every size and while loading', (tester) async {
    await _expectAllAtLeast16(
      tester,
      Column(children: [
        for (final size in PxDsButtonSize.values) PxDsButton(label: 'Save ${size.name}', size: size, onPressed: () {}),
        PxDsButton(label: 'Saving entry', loading: true, loadingLabel: 'Saving', onPressed: () {}),
      ]),
    );
  });

  testWidgets('tabs', (tester) async {
    await _expectAllAtLeast16(
      tester,
      const PxDsTabs(label: 'Views', tabs: [PxDsTab(label: 'Log', content: SizedBox()), PxDsTab(label: 'History', content: SizedBox())]),
    );
  });

  testWidgets('slider: label, end words and error', (tester) async {
    await _expectAllAtLeast16(
      tester,
      PxDsSlider(label: 'Intensity', value: 5, minLabel: 'No pain', maxLabel: 'Worst pain', errorText: 'Choose a value.', semanticFormatter: (v) => '$v', onChanged: (_) {}),
    );
  });

  testWidgets('alert', (tester) async {
    await _expectAllAtLeast16(tester, const PxDsAlert(tone: PxDsAlertTone.danger, title: 'Not saved', body: 'Try again in a moment.'));
  });

  testWidgets('text field and select: label, required, helper, counter and error', (tester) async {
    await _expectAllAtLeast16(
      tester,
      Column(children: [
        PxDsTextField(label: 'Note', required: true, helper: 'Short and factual.', maxLength: 150, remainingLabel: (n) => '$n characters left', controller: TextEditingController(text: 'x' * 149)),
        const PxDsTextField(label: 'Company', error: 'Enter your company name.'),
        PxDsSelect<String>(label: 'Area', required: true, placeholder: 'Choose one', onChanged: (_) {}, options: const [PxDsSelectOption(value: 'a', label: 'A')], helper: 'Where it hurts.'),
        PxDsSelect<String>(label: 'Side', onChanged: (_) {}, options: const [], error: 'Choose a side.'),
      ]),
    );
  });

  testWidgets('switch, checkbox and radio group, with descriptions and errors', (tester) async {
    await _expectAllAtLeast16(
      tester,
      Column(children: [
        PxDsSwitch(label: 'Reminders', description: 'Daily at 9:00', value: true, onChanged: (_) {}),
        PxDsCheckbox(label: 'Accept the terms', value: false, error: 'Accept the terms to continue.', onChanged: (_) {}),
        PxDsRadioGroup<String>(
          label: 'How often?',
          required: true,
          value: 'daily',
          onChanged: (_) {},
          options: const [PxDsRadioOption(value: 'daily', label: 'Every day', description: 'In the morning')],
        ),
      ]),
    );
  });

  testWidgets('pain scale, numeric and faces', (tester) async {
    await _expectAllAtLeast16(
      tester,
      Column(children: [
        PxDsPainScale(label: 'How strong is it?', helperText: 'Right now.', value: 6, strings: _painStrings, onChanged: (_) {}),
        PxDsPainScale(variant: PxDsPainScaleVariant.faces, label: 'Faces', value: 4, strings: _painStrings, onChanged: (_) {}),
      ]),
    );
  });

  testWidgets('divider with a label, and body outline with labels', (tester) async {
    await _expectAllAtLeast16(
      tester,
      const Column(children: [
        PxDsDivider(label: 'or'),
        PxDsBodyOutline(
          label: 'Where it hurt',
          size: PxDsBodySize.medium,
          layout: PxDsBodyLayout.sideBySide,
          selected: {PxDsBodyRegion.kneeLeftFront},
          labels: {PxDsBodyRegion.kneeLeftFront: '7/10'},
        ),
      ]),
    );
  });

  testWidgets('date and time picker, on a 12-hour clock with the message', (tester) async {
    await tester.pumpWidget(themed(PxDsDateTimePicker(
      title: 'When did it start?',
      initial: DateTime.utc(2026, 12, 24, 14),
      latest: DateTime.utc(2026, 12, 24, 13),
      utcOffset: Duration.zero,
      use24HourFormat: false,
      strings: PxDsDateTimePickerStrings(
        calendar: const PxDsCalendarStrings(today: 'today', notAvailable: 'not available', previousMonth: 'Previous month', nextMonth: 'Next month'),
        done: 'Done',
        cancel: 'Cancel',
        hourLater: 'One hour later',
        hourEarlier: 'One hour earlier',
        minuteLater: 'One minute later',
        minuteEarlier: 'One minute earlier',
        timeAdjusted: (time) => 'Changed to $time.',
        utcOffset: (offset) => 'UTC',
      ),
    )));
    await tester.pumpAndSettle();
    expect(find.text('Changed to 1:00 PM.'), findsOneWidget);
    expect(_small(tester), isEmpty);
  });

  testWidgets('card with an exponent', (tester) async {
    await _expectAllAtLeast16(tester, const PxDsCard(exponent: 'x³', title: 'Growth', body: 'Volume grows with the cube.'));
  });

  testWidgets('list row, tappable and static', (tester) async {
    await _expectAllAtLeast16(
      tester,
      Column(children: [
        PxDsListRow(title: 'Tuesday 22, 14:30', subtitle: 'Left knee, front', value: '6.25', onTap: () {}),
        const PxDsListRow(title: 'Version', value: '1.0'),
      ]),
    );
  });

  testWidgets('stat group, with and without a frame', (tester) async {
    await _expectAllAtLeast16(
      tester,
      const Column(children: [
        PxDsStatGroup(stats: [PxDsStat(value: '5.42', label: 'Average'), PxDsStat(value: '12', label: 'Entries')]),
        SizedBox(width: 90, child: PxDsStatGroup(framed: false, stats: [PxDsStat(value: '1,284,300', label: 'Steps')])),
      ]),
    );
  });

  testWidgets('stat, at both figure sizes', (tester) async {
    await _expectAllAtLeast16(
      tester,
      const Column(children: [
        PxDsStat(value: '5.42', label: 'Average, 0\u00A0to\u00A010'),
        SizedBox(width: 60, child: PxDsStat(value: '10.00', label: 'Highest')),
      ]),
    );
  });
}
