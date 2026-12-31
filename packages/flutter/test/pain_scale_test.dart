import 'dart:ui' show CheckedState, Tristate;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

Key option(num value) => Key('px-pain-option-$value');

const _words = ['None', 'Mild', 'Moderate', 'Severe', 'Very severe', 'Worst'];

PxDsPainScaleStrings strings() => PxDsPainScaleStrings(
      noPain: 'No pain',
      moderate: 'Moderate pain',
      worstPain: 'Worst pain',
      faces: _words,
      announce: (value, word) => '${value % 1 == 0 ? value.toInt() : value.toStringAsFixed(2)} of 10, $word',
    );

void main() {
  Widget scale({
    PxDsPainScaleVariant variant = PxDsPainScaleVariant.numeric,
    double? value,
    ValueChanged<double>? onChanged,
    bool enabled = true,
    String? errorText,
    String? helperText,
    String? label = 'How strong is the pain right now?',
    TextDirection direction = TextDirection.ltr,
    double textScale = 1,
    double width = 360,
  }) =>
      themed(Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQueryData(size: Size(width, 800), textScaler: TextScaler.linear(textScale)),
          child: SingleChildScrollView(
            child: SizedBox(
            width: width - 32,
            child: PxDsPainScale(
              variant: variant,
              value: value,
              label: label,
              errorText: errorText,
              helperText: helperText,
              strings: strings(),
              onChanged: enabled ? (onChanged ?? (_) {}) : null,
            ),
          ),
          ),
        ),
      ));

  group('Centred', () {
    for (final (variant, last) in [(PxDsPainScaleVariant.faces, 10), (PxDsPainScaleVariant.numeric, 10)]) {
      testWidgets('${variant.name}: options, words and label sit in the middle of the width', (tester) async {
        tester.view.physicalSize = const Size(900, 800);
        tester.view.devicePixelRatio = 1;
        addTearDown(tester.view.reset);
        await tester.pumpWidget(scale(variant: variant, width: 900, helperText: 'Choose one'));
        final middle = tester.getCenter(find.byType(PxDsPainScale)).dx;
        final first = tester.getRect(find.byKey(option(0)));
        final end = tester.getRect(find.byKey(option(last)));
        expect((first.left + end.right) / 2, moreOrLessEquals(middle, epsilon: 1));
        expect(tester.getCenter(find.text('How strong is the pain right now?')).dx, moreOrLessEquals(middle, epsilon: 1));
        expect(tester.getRect(find.text('No pain')).left, moreOrLessEquals(first.left, epsilon: 1));
        expect(tester.getRect(find.text('Worst pain')).right, moreOrLessEquals(end.right, epsilon: 1));
        expect(tester.getCenter(find.text('Choose one')).dx, moreOrLessEquals(middle, epsilon: 1));
      });
    }
  });

  group('Intensity colours', () {
    Widget coloured({double? value = 6, double width = 360}) => themed(SizedBox(
          width: width - 32,
          child: PxDsPainScale(
            variant: PxDsPainScaleVariant.faces,
            intensityColors: true,
            value: value,
            strings: strings(),
            onChanged: (_) {},
          ),
        ));

    BoxDecoration decorationOf(WidgetTester tester, Key key) => tester.widget<Container>(find.byKey(key)).decoration! as BoxDecoration;

    testWidgets('each disc takes its step of the ramp and every drawing one colour', (tester) async {
      await tester.pumpWidget(coloured());
      final c = PxDsThemeData.of(tester.element(find.byType(PxDsPainScale))).colors;
      final steps = [c.colorScale1, c.colorScale2, c.colorScale3, c.colorScale4, c.colorScale5, c.colorScale6];
      for (var i = 0; i < 6; i++) {
        expect(decorationOf(tester, Key('px-pain-disc-${i * 2}')).color, steps[i]);
        final paint = tester.widget<CustomPaint>(find.descendant(of: find.byKey(option(i * 2)), matching: find.byType(CustomPaint)).last);
        expect((paint.painter! as dynamic).color, c.colorScaleFg);
      }
    });

    testWidgets('the selected face and number sit in one solid box, with even edges', (tester) async {
      await tester.pumpWidget(coloured());
      final c = PxDsThemeData.of(tester.element(find.byType(PxDsPainScale))).colors;
      expect(decorationOf(tester, const Key('px-pain-box-6')).color, c.colorActionPrimaryBg);
      expect(decorationOf(tester, const Key('px-pain-box-4')).color, isNull);
      expect(tester.widget<Text>(find.text('6')).style!.color, c.colorActionPrimaryFg);
      final box = tester.getRect(find.byKey(const Key('px-pain-box-6')));
      expect(tester.getRect(find.byKey(const Key('px-pain-disc-6'))).top - box.top, 8);
      expect(box.bottom - tester.getRect(find.text('6')).bottom, 2); // plus the line's own space: 8
    });

    testWidgets('the six stay on one row on a 360 wide screen', (tester) async {
      await tester.pumpWidget(coloured());
      expect(tester.getCenter(find.byKey(option(0))).dy, tester.getCenter(find.byKey(option(10))).dy);
      expect(tester.getSize(find.byKey(option(0))).width, greaterThanOrEqualTo(48));
    });

    testWidgets('the slider variant takes the intensity colour', (tester) async {
      await tester.pumpWidget(themed(PxDsPainScale(variant: PxDsPainScaleVariant.visualAnalog, intensityColors: true, value: 6, strings: strings(), onChanged: (_) {})));
      expect(tester.widget<PxDsSlider>(find.byType(PxDsSlider)).intensityColors, isTrue);
    });

    testWidgets('face 10 has an open mouth, so it does not read like 8', (tester) async {
      await tester.pumpWidget(coloured());
      Finder face(int v) => find.descendant(of: find.byKey(option(v)), matching: find.byType(CustomPaint)).last;
      final oval = paints..something((method, _) => method == #drawOval);
      expect(face(10), oval);
      expect(face(8), isNot(oval));
    });

    testWidgets('the smile of face 0 is an arc of a circle, not a parabola', (tester) async {
      await tester.pumpWidget(coloured());
      Finder face(int v) => find.descendant(of: find.byKey(option(v)), matching: find.byType(CustomPaint)).last;
      final arc = paints..something((method, _) => method == #drawArc);
      expect(face(0), arc);
      expect(face(2), isNot(arc));
    });
  });

  group('Numeric', () {
    testWidgets('shows the numbers 0 to 10 and the three words', (tester) async {
      await tester.pumpWidget(scale());
      for (var i = 0; i <= 10; i++) {
        expect(find.byKey(option(i)), findsOneWidget, reason: 'option $i');
      }
      expect(find.text('No pain'), findsOneWidget);
      expect(find.text('Moderate pain'), findsOneWidget);
      expect(find.text('Worst pain'), findsOneWidget);
    });

    testWidgets('a tap selects that number as a double', (tester) async {
      double? got;
      await tester.pumpWidget(scale(onChanged: (v) => got = v));
      await tester.tap(find.byKey(option(6)));
      expect(got, 6.0);
    });

    testWidgets('every option is a radio that reads number, scale and word', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(scale(value: 6));
      final selected = tester.getSemantics(find.byKey(option(6))).getSemanticsData();
      expect(selected.label, '6 of 10, Severe');
      expect(selected.flagsCollection.isChecked, CheckedState.isTrue);
      expect(selected.flagsCollection.isInMutuallyExclusiveGroup, isTrue);
      final other = tester.getSemantics(find.byKey(option(5))).getSemanticsData();
      expect(other.label, '5 of 10, Moderate');
      expect(other.flagsCollection.isChecked, CheckedState.isFalse);
      handle.dispose();
    });

    testWidgets('the selected option has a fill, so selection does not rely on colour alone', (tester) async {
      await tester.pumpWidget(scale(value: 6));
      expect(find.byKey(const Key('px-pain-mark-6')), findsOneWidget);
      expect(find.byKey(const Key('px-pain-mark-5')), findsNothing);
    });

    testWidgets('arrow keys move and select; Home and End go to the ends', (tester) async {
      final got = <double>[];
      await tester.pumpWidget(scale(value: 4, onChanged: got.add));
      await tester.tap(find.byKey(option(4)));
      got.clear();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      await tester.sendKeyEvent(LogicalKeyboardKey.home);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      // Keys move from the focused option, so Left after Right returns to 4.
      expect(got, [5.0, 4.0, 0.0, 10.0]);
    });

    testWidgets('in right-to-left text Left and Right swap', (tester) async {
      final got = <double>[];
      await tester.pumpWidget(scale(value: 4, direction: TextDirection.rtl, onChanged: got.add));
      await tester.tap(find.byKey(option(4)));
      got.clear();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(got, [3.0]);
    });

    testWidgets('Tab lands on one option only: the selected one', (tester) async {
      await tester.pumpWidget(scale(value: 7));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!;
      expect(focused.debugLabel, contains('PxDsPainScale option 7'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      // The other ten options are not tab stops: Tab never lands on a neighbour.
      expect(FocusManager.instance.primaryFocus!.debugLabel, isNot(contains('option 8')));
      expect(FocusManager.instance.primaryFocus!.debugLabel, isNot(contains('option 6')));
    });

    testWidgets('with no value Tab lands on 0', (tester) async {
      await tester.pumpWidget(scale());
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus!.debugLabel, contains('PxDsPainScale option 0'));
    });

    testWidgets('without a change handler nothing responds', (tester) async {
      var calls = 0;
      await tester.pumpWidget(scale(value: 3, enabled: false, onChanged: (_) => calls++));
      await tester.tap(find.byKey(option(6)), warnIfMissed: false);
      expect(calls, 0);
      final handle = tester.ensureSemantics();
      expect(tester.getSemantics(find.byKey(option(6))).getSemanticsData().flagsCollection.isEnabled, Tristate.isFalse);
      handle.dispose();
    });

    testWidgets('wraps to two rows when 11 targets of 48 dp do not fit, and never shrinks them', (tester) async {
      await tester.pumpWidget(scale(width: 320));
      final first = tester.getRect(find.byKey(option(0)));
      final last = tester.getRect(find.byKey(option(10)));
      expect(last.top, greaterThan(first.top));
      for (var i = 0; i <= 10; i++) {
        final r = tester.getSize(find.byKey(option(i)));
        expect(r.width, greaterThanOrEqualTo(48));
        expect(r.height, greaterThanOrEqualTo(48));
      }
    });

    testWidgets('survives 200% text at 320 dp without overflow', (tester) async {
      await tester.pumpWidget(scale(width: 320, textScale: 2, errorText: 'Choose a number from 0 to 10.', helperText: null));
      expect(tester.takeException(), isNull);
    });
  });

  group('Faces', () {
    testWidgets('shows six faces for 0, 2, 4, 6, 8 and 10', (tester) async {
      await tester.pumpWidget(scale(variant: PxDsPainScaleVariant.faces));
      for (final v in [0, 2, 4, 6, 8, 10]) {
        expect(find.byKey(option(v)), findsOneWidget, reason: 'face $v');
      }
      expect(find.byKey(option(1)), findsNothing);
    });

    testWidgets('a tap returns the even number', (tester) async {
      double? got;
      await tester.pumpWidget(scale(variant: PxDsPainScaleVariant.faces, onChanged: (v) => got = v));
      await tester.tap(find.byKey(option(8)));
      expect(got, 8.0);
    });

    testWidgets('each face is named by number and word, never by the drawing', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(scale(variant: PxDsPainScaleVariant.faces, value: 2));
      expect(tester.getSemantics(find.byKey(option(2))).label, '2 of 10, Mild');
      expect(tester.getSemantics(find.byKey(option(10))).label, '10 of 10, Worst');
      handle.dispose();
    });

    testWidgets('the selected face has its number below and a thick ring', (tester) async {
      await tester.pumpWidget(scale(variant: PxDsPainScaleVariant.faces, value: 4));
      expect(find.byKey(const Key('px-pain-mark-4')), findsOneWidget);
      expect(find.text('4'), findsOneWidget);
    });

    testWidgets('arrow keys step by two', (tester) async {
      final got = <double>[];
      await tester.pumpWidget(scale(variant: PxDsPainScaleVariant.faces, value: 4, onChanged: got.add));
      await tester.tap(find.byKey(option(4)));
      got.clear();
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(got, [6.0]);
    });

    testWidgets('faces keep 48 dp targets and wrap at 200% text', (tester) async {
      await tester.pumpWidget(scale(variant: PxDsPainScaleVariant.faces, width: 320, textScale: 2));
      expect(tester.takeException(), isNull);
      for (final v in [0, 2, 4, 6, 8, 10]) {
        final s = tester.getSize(find.byKey(option(v)));
        expect(s.width, greaterThanOrEqualTo(48));
        expect(s.height, greaterThanOrEqualTo(48));
      }
    });
  });

  group('Visual Analog', () {
    testWidgets('uses the slider and announces number and word', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(scale(variant: PxDsPainScaleVariant.visualAnalog, value: 6.25));
      expect(find.byType(PxDsSlider), findsOneWidget);
      expect(
        tester.getSemantics(find.byKey(const Key('px-slider-line'))),
        isSemantics(isSlider: true, value: '6.25 of 10, Severe', isEnabled: true),
      );
      handle.dispose();
    });

    testWidgets('passes the value through', (tester) async {
      double? got;
      await tester.pumpWidget(scale(variant: PxDsPainScaleVariant.visualAnalog, value: 5, onChanged: (v) => got = v));
      await tester.tap(find.byKey(const Key('px-slider-increase')));
      expect(got, 5.25);
    });
  });

  group('Label, helper and error', () {
    testWidgets('shows the label and the helper', (tester) async {
      await tester.pumpWidget(scale(helperText: 'Pick the closest number.'));
      expect(find.text('How strong is the pain right now?'), findsOneWidget);
      expect(find.text('Pick the closest number.'), findsOneWidget);
    });

    testWidgets('an error shows an icon and the message, and replaces the helper', (tester) async {
      await tester.pumpWidget(scale(errorText: 'Choose a number from 0 to 10.', helperText: 'Pick the closest number.'));
      expect(find.text('Choose a number from 0 to 10.'), findsOneWidget);
      expect(find.text('Pick the closest number.'), findsNothing);
      expect(find.byType(PxDsIcon), findsWidgets);
    });

    testWidgets('the group is a labelled radio group that reads the error', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(scale(errorText: 'Choose a number from 0 to 10.'));
      expect(find.bySemanticsLabel(RegExp('How strong is the pain right now\\?, Choose a number from 0 to 10\\.')), findsOneWidget);
      handle.dispose();
    });

    testWidgets('when an error appears, focus moves to the scale', (tester) async {
      await tester.pumpWidget(scale());
      expect(FocusManager.instance.primaryFocus?.debugLabel ?? '', isNot(contains('PxDsPainScale option')));
      await tester.pumpWidget(scale(errorText: 'Choose a number from 0 to 10.'));
      await tester.pump();
      expect(FocusManager.instance.primaryFocus!.debugLabel, contains('PxDsPainScale option 0'));
    });
  });

  group('Guidelines', () {
    for (final variant in [PxDsPainScaleVariant.numeric, PxDsPainScaleVariant.faces]) {
      testWidgets('${variant.name}: tap targets and labels', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(scale(variant: variant, value: 4));
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
        await expectLater(tester, meetsGuideline(textContrastGuideline));
        handle.dispose();
      });
    }
  });

  for (final variant in PxDsPainScaleVariant.values) {
    testWidgets('${variant.name}: the end words are no stops of their own, and are still said (#366)', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(scale(variant: variant, value: 4));
      expect(find.bySemanticsLabel(RegExp(r'^(No pain|Moderate pain|Worst pain)$')), findsNothing);
      if (variant == PxDsPainScaleVariant.visualAnalog) {
        expect(tester.getSemantics(find.byKey(const Key('px-slider-line'))).hint, 'No pain, Worst pain');
      } else {
        final ends = variant == PxDsPainScaleVariant.numeric ? '0: No pain, 5: Moderate pain, 10: Worst pain' : '0: No pain, 10: Worst pain';
        expect(find.bySemanticsLabel('How strong is the pain right now?, $ends'), findsOneWidget);
      }
      handle.dispose();
    });
  }

  testWidgets('visual analog: an unanswered scale says the given words for no value (#366)', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(PxDsPainScale(
      variant: PxDsPainScaleVariant.visualAnalog,
      value: null,
      onChanged: (_) {},
      strings: PxDsPainScaleStrings(noPain: 'Sin dolor', moderate: 'Moderado', worstPain: 'El peor', faces: _words, announce: (v, w) => w, noValue: 'Sin valor'),
    )));
    expect(tester.getSemantics(find.byKey(const Key('px-slider-line'))).value, 'Sin valor');
    handle.dispose();
  });
}
