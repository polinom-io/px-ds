import 'dart:ui' show Tristate;


import 'package:flutter/services.dart';
import 'package:flutter/semantics.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds/src/widgets/selection_row.dart' show PxDsFocusFrame;

import 'support.dart';

const _handle = Key('px-slider-handle');
const _line = Key('px-slider-line');
const _decrease = Key('px-slider-decrease');
const _increase = Key('px-slider-increase');

void main() {
  String say(double v) => '${v.toStringAsFixed(2)} of 10';

  Widget slider({
    double? value,
    ValueChanged<double>? onChanged,
    bool enabled = true,
    int? divisions,
    bool buttons = true,
    String? errorText,
    String? label,
    TextDirection direction = TextDirection.ltr,
    String minLabel = 'No pain',
    String maxLabel = 'Worst pain',
  }) =>
      themed(Directionality(
        textDirection: direction,
        child: PxDsSlider(
          key: const ValueKey('line'),
          value: value,
          label: label,
          divisions: divisions,
          minLabel: minLabel,
          maxLabel: maxLabel,
          semanticFormatter: say,
          showStepButtons: buttons,
          errorText: errorText,
          onChanged: enabled ? (onChanged ?? (_) {}) : null,
        ),
      ));

  /// The x for a fraction of the way along the line: the handle's centre stays 12 dp inside each end.
  double xAt(WidgetTester tester, double fraction) {
    final r = tester.getRect(find.byKey(_line));
    return r.left + 12 + (r.width - 24) * fraction;
  }

  Future<void> focusLine(WidgetTester tester) async {
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    // The first Tab may land on the minus button; move on until the line has focus.
    for (var i = 0; i < 3; i++) {
      final frame = tester.widgetList<PxDsFocusFrame>(find.byType(PxDsFocusFrame));
      if (frame.any((f) => f.focused)) return;
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
    }
  }

  group('PxDsSlider value', () {
    testWidgets('shows no handle until there is a value', (tester) async {
      await tester.pumpWidget(slider());
      expect(find.byKey(_handle), findsNothing);
      await tester.pumpWidget(slider(value: 4));
      expect(find.byKey(_handle), findsOneWidget);
    });

    testWidgets('a tap on the line sets the value there, to 2 decimals', (tester) async {
      double? got;
      await tester.pumpWidget(slider(onChanged: (v) => got = v));
      await tester.tapAt(Offset(xAt(tester, 0.25), tester.getCenter(find.byKey(_line)).dy));
      expect(got, 2.5);
      await tester.tapAt(Offset(xAt(tester, 0.6234), tester.getCenter(find.byKey(_line)).dy));
      expect(got, 6.23);
    });

    testWidgets('with divisions a tap snaps to the nearest step', (tester) async {
      double? got;
      await tester.pumpWidget(slider(divisions: 10, onChanged: (v) => got = v));
      await tester.tapAt(Offset(xAt(tester, 0.33), tester.getCenter(find.byKey(_line)).dy));
      expect(got, 3);
    });

    testWidgets('dragging follows the finger and clamps at the ends', (tester) async {
      final seen = <double>[];
      await tester.pumpWidget(slider(value: 5, onChanged: seen.add));
      final y = tester.getCenter(find.byKey(_line)).dy;
      final g = await tester.startGesture(Offset(xAt(tester, 0.5), y));
      await g.moveTo(Offset(xAt(tester, 0.8), y));
      await g.moveTo(Offset(xAt(tester, 2), y));
      await g.up();
      expect(seen.last, 10);
      expect(seen, contains(8));
    });

    testWidgets('is mirrored in right-to-left text', (tester) async {
      double? got;
      await tester.pumpWidget(slider(direction: TextDirection.rtl, onChanged: (v) => got = v));
      await tester.tapAt(Offset(xAt(tester, 0.25), tester.getCenter(find.byKey(_line)).dy));
      expect(got, 7.5);
    });
  });

  group('PxDsSlider keys', () {
    testWidgets('arrows move by 0.25, Page Up and Down by 1, Home and End to the ends', (tester) async {
      var value = 5.0;
      late StateSetter set;
      await tester.pumpWidget(themed(StatefulBuilder(builder: (context, setState) {
        set = setState;
        return PxDsSlider(value: value, minLabel: 'Low', maxLabel: 'High', semanticFormatter: say, showStepButtons: false, onChanged: (v) => set(() => value = v));
      })));
      await focusLine(tester);
      Future<void> press(LogicalKeyboardKey k) async {
        await tester.sendKeyEvent(k);
        await tester.pump();
      }

      await press(LogicalKeyboardKey.arrowRight);
      expect(value, 5.25);
      await press(LogicalKeyboardKey.arrowUp);
      expect(value, 5.5);
      await press(LogicalKeyboardKey.arrowLeft);
      await press(LogicalKeyboardKey.arrowDown);
      expect(value, 5.0);
      await press(LogicalKeyboardKey.pageUp);
      expect(value, 6.0);
      await press(LogicalKeyboardKey.pageDown);
      await press(LogicalKeyboardKey.pageDown);
      expect(value, 4.0);
      await press(LogicalKeyboardKey.end);
      expect(value, 10);
      await press(LogicalKeyboardKey.arrowRight);
      expect(value, 10);
      await press(LogicalKeyboardKey.home);
      expect(value, 0);
    });

    testWidgets('with divisions the arrows move one step', (tester) async {
      double? got;
      await tester.pumpWidget(slider(value: 4, divisions: 10, buttons: false, onChanged: (v) => got = v));
      await focusLine(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
      expect(got, 5);
    });

    testWidgets('from no value, the first increase sets the minimum and the first decrease the maximum', (tester) async {
      final cases = {
        LogicalKeyboardKey.arrowRight: 0.0,
        LogicalKeyboardKey.arrowUp: 0.0,
        LogicalKeyboardKey.pageUp: 0.0,
        LogicalKeyboardKey.arrowLeft: 10.0,
        LogicalKeyboardKey.arrowDown: 10.0,
        LogicalKeyboardKey.pageDown: 10.0,
      };
      for (final MapEntry(key: key, value: expected) in cases.entries) {
        double? got;
        await tester.pumpWidget(Container());
        await tester.pumpWidget(slider(buttons: false, onChanged: (v) => got = v));
        await focusLine(tester);
        await tester.sendKeyEvent(key);
        expect(got, expected, reason: '$key');
      }
    });

    testWidgets('in right-to-left text, the first Left from no value sets the minimum', (tester) async {
      double? got;
      await tester.pumpWidget(slider(direction: TextDirection.rtl, buttons: false, onChanged: (v) => got = v));
      await focusLine(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      expect(got, 0);
    });

    testWidgets('in right-to-left text the arrows swap', (tester) async {
      double? got;
      await tester.pumpWidget(slider(value: 5, direction: TextDirection.rtl, buttons: false, onChanged: (v) => got = v));
      await focusLine(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
      expect(got, 5.25);
    });

    testWidgets('shows a focus ring on the handle when focused', (tester) async {
      await tester.pumpWidget(slider(value: 5, buttons: false));
      expect(tester.widgetList<PxDsFocusFrame>(find.byType(PxDsFocusFrame)).every((f) => !f.focused), isTrue);
      await focusLine(tester);
      expect(tester.widgetList<PxDsFocusFrame>(find.byType(PxDsFocusFrame)).any((f) => f.focused), isTrue);
    });
  });

  group('PxDsSlider step buttons', () {
    testWidgets('minus and plus change the value by 0.25 and are labelled', (tester) async {
      double? got;
      await tester.pumpWidget(slider(value: 5, onChanged: (v) => got = v));
      await tester.tap(find.byKey(_increase));
      expect(got, 5.25);
      await tester.tap(find.byKey(_decrease));
      expect(got, 4.75);
    });

    testWidgets('each button is at least 48 x 48 and the ends disable them', (tester) async {
      await tester.pumpWidget(slider(value: 10));
      for (final key in [_increase, _decrease]) {
        final size = tester.getSize(find.byKey(key));
        expect(size.width, greaterThanOrEqualTo(48), reason: '$key');
        expect(size.height, greaterThanOrEqualTo(48), reason: '$key');
      }
      var taps = 0;
      await tester.pumpWidget(slider(value: 10, onChanged: (_) => taps++));
      await tester.tap(find.byKey(_increase), warnIfMissed: false);
      expect(taps, 0);
    });

    testWidgets('the buttons are named for screen readers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(slider(value: 5));
      expect(tester.getSemantics(find.byKey(_increase)), isSemantics(label: 'Increase', isButton: true, isEnabled: true));
      expect(tester.getSemantics(find.byKey(_decrease)), isSemantics(label: 'Decrease', isButton: true, isEnabled: true));
      handle.dispose();
    });

    testWidgets('from no value, plus sets the minimum and minus the maximum', (tester) async {
      double? got;
      await tester.pumpWidget(slider(onChanged: (v) => got = v));
      await tester.tap(find.byKey(_increase));
      expect(got, 0);
      await tester.pumpWidget(Container());
      await tester.pumpWidget(slider(onChanged: (v) => got = v));
      await tester.tap(find.byKey(_decrease));
      expect(got, 10);
    });

    testWidgets('can be left out', (tester) async {
      await tester.pumpWidget(slider(value: 5, buttons: false));
      expect(find.byKey(_increase), findsNothing);
    });
  });

  group('PxDsSlider semantics and states', () {
    for (final value in [null, 6.0]) {
      testWidgets('the line is one semantics node, with no unnamed child (value $value)', (tester) async {
        final handle = tester.ensureSemantics();
        double? got;
        await tester.pumpWidget(themed(PxDsSlider(
          key: const ValueKey('line'),
          value: value,
          label: 'Intensity',
          divisions: 10,
          onChanged: (v) => got = v,
          minLabel: 'No pain',
          maxLabel: 'Worst pain',
          semanticFormatter: say,
        )));
        final node = tester.getSemantics(find.byKey(_line));
        expect(node.childrenCount, 0, reason: 'focus and gestures merge into the slider node');
        expect(node, isSemantics(isSlider: true, label: 'Intensity', isFocusable: true));
        expect(node.getSemanticsData().hasAction(SemanticsAction.focus), isTrue, reason: 'screen readers can still move focus to it');
        // Every focusable node on screen has a name.
        final unnamed = <SemanticsNode>[];
        void visit(SemanticsNode n) {
          final d = n.getSemanticsData();
          if (d.flagsCollection.isFocused != Tristate.none && d.label.isEmpty && d.value.isEmpty) unnamed.add(n); // focusable
          n.visitChildren((c) {
            visit(c);
            return true;
          });
        }
        visit(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
        expect(unnamed, isEmpty);
        tester.semantics.performAction(find.semantics.byLabel('Intensity'), SemanticsAction.focus);
        await tester.pump();
        expect(tester.getSemantics(find.byKey(_line)), isSemantics(isFocused: true));
        expect(got, isNull, reason: 'focusing does not change the value');
        handle.dispose();
      });
    }

    testWidgets('with no value it is still adjustable: an empty value and both next values', (tester) async {
      final handle = tester.ensureSemantics();
      double? got;
      await tester.pumpWidget(slider(label: 'Intensity', onChanged: (v) => got = v));
      final node = tester.getSemantics(find.byKey(_line));
      expect(node, isSemantics(isSlider: true, value: 'No value', label: 'Intensity', hasIncreaseAction: true, hasDecreaseAction: true));
      expect(node.getSemanticsData().increasedValue, '0.00 of 10');
      expect(node.getSemanticsData().decreasedValue, '10.00 of 10');
      tester.semantics.performAction(find.semantics.byLabel('Intensity'), SemanticsAction.decrease);
      expect(got, 10);
      handle.dispose();
    });

    testWidgets('the empty value text can be translated', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themed(PxDsSlider(
        key: const ValueKey('line'),
        value: null,
        onChanged: (_) {},
        minLabel: 'Sin dolor',
        maxLabel: 'Peor dolor',
        semanticFormatter: say,
        emptyValueLabel: 'Sin valor',
      )));
      expect(tester.getSemantics(find.byKey(_line)), isSemantics(value: 'Sin valor'));
      handle.dispose();
    });

    testWidgets('is a slider with the formatted value and adjust actions', (tester) async {
      final handle = tester.ensureSemantics();
      double? got;
      await tester.pumpWidget(slider(value: 6.25, label: 'Intensity', onChanged: (v) => got = v));
      final node = tester.getSemantics(find.byKey(_line));
      expect(node, isSemantics(isSlider: true, value: '6.25 of 10', label: 'Intensity', hasIncreaseAction: true, hasDecreaseAction: true, isEnabled: true));
      expect(node.getSemanticsData().increasedValue, '6.50 of 10');
      expect(node.getSemanticsData().decreasedValue, '6.00 of 10');
      tester.semantics.performAction(find.semantics.byLabel('Intensity'), SemanticsAction.increase);
      expect(got, 6.5);
      handle.dispose();
    });

    // A screen reader's double tap on a node with no tap action becomes a touch at the node's
    // centre (iOS VoiceOver, Android TalkBack), which set the value to the middle (#199).
    for (final value in [null, 2.0]) {
      testWidgets('a screen reader double tap leaves the value unchanged (value $value)', (tester) async {
        final handle = tester.ensureSemantics();
        final got = <double>[];
        await tester.pumpWidget(slider(value: value, label: 'Intensity', onChanged: got.add));
        final node = tester.getSemantics(find.byKey(_line));
        expect(node.getSemanticsData().hasAction(SemanticsAction.tap), isTrue, reason: 'activation needs its own action, or it becomes a touch');
        tester.semantics.performAction(find.semantics.byLabel('Intensity'), SemanticsAction.tap);
        await tester.pump();
        expect(got, isEmpty);
        handle.dispose();
      });
    }

    testWidgets('a disabled slider offers no tap action', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(slider(value: 2, label: 'Intensity', enabled: false));
      expect(tester.getSemantics(find.byKey(_line)).getSemanticsData().hasAction(SemanticsAction.tap), isFalse);
      handle.dispose();
    });

    testWidgets('announces the value when a drag ends', (tester) async {
      final announced = <String>[];
      tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, (message) async {
        final map = message as Map<dynamic, dynamic>;
        if (map['type'] == 'announce') announced.add((map['data'] as Map)['message'] as String);
        return null;
      });
      addTearDown(() => tester.binding.defaultBinaryMessenger.setMockDecodedMessageHandler<dynamic>(SystemChannels.accessibility, null));
      await tester.pumpWidget(slider(value: 5, onChanged: (_) {}));
      final y = tester.getCenter(find.byKey(_line)).dy;
      final g = await tester.startGesture(Offset(xAt(tester, 0.5), y));
      await g.moveTo(Offset(xAt(tester, 0.7), y));
      expect(announced, isEmpty);
      await g.up();
      await tester.pump();
      expect(announced.length, 1);
    });

    testWidgets('null onChanged disables the line and the buttons, and fades it', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(slider(value: 5, enabled: false));
      expect(tester.getSemantics(find.byKey(_line)), isSemantics(isSlider: true, isEnabled: false));
      expect(tester.widget<Opacity>(find.ancestor(of: find.byKey(_line), matching: find.byType(Opacity)).first).opacity, PxDsTokens.opacityDisabled);
      handle.dispose();
    });

    testWidgets('shows the end words and an error with an icon', (tester) async {
      await tester.pumpWidget(slider(value: 5, errorText: 'Choose a value.'));
      expect(find.text('No pain'), findsOneWidget);
      expect(find.text('Worst pain'), findsOneWidget);
      expect(find.text('Choose a value.'), findsOneWidget);
      expect(find.byType(PxDsIcon), findsWidgets);
    });

    testWidgets('does not clip long end words at 200% text', (tester) async {
      await tester.pumpWidget(themed(MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2), size: Size(360, 640)),
        child: PxDsSlider(value: 5, minLabel: 'No pain at all, not even a little', maxLabel: 'The worst pain I can imagine', semanticFormatter: say, onChanged: (_) {}),
      )));
      expect(tester.takeException(), isNull);
    });

    testWidgets('with no value, keyboard focus draws a ring on the line without moving it', (tester) async {
      await tester.pumpWidget(slider(buttons: false));
      const ring = Key('px-slider-line-focus');
      expect(find.byKey(ring), findsNothing);
      final before = tester.getRect(find.byKey(_line));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(find.byKey(ring), findsOneWidget);
      final decoration = tester.widget<DecoratedBox>(find.byKey(ring)).decoration as BoxDecoration;
      final border = decoration.border! as Border;
      expect(border.top.width, PxDsTokens.borderWidthFocus);
      expect(border.top.color, PxDsThemeData.of(tester.element(find.byType(PxDsSlider))).colors.colorFocusRing);
      expect(tester.getRect(find.byKey(_line)), before);
    });

    testWidgets('with a value, the ring stays on the handle, not on the line', (tester) async {
      await tester.pumpWidget(slider(value: 5, buttons: false));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(find.byKey(const Key('px-slider-line-focus')), findsNothing);
    });

    testWidgets('meets the tap target and contrast guidelines', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(slider(value: 5, label: 'Intensity'));
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
      await expectLater(tester, meetsGuideline(textContrastGuideline));
      handle.dispose();
    });
  });

  group('PxDsSlider steps (#201)', () {
    // Real fonts: the test font draws every character 1 em wide, which would hide whether the numbers fit.
    setUpAll(loadBundledFonts);
    Key mark(int i) => Key('px-slider-mark-$i');
    Key number(int i) => Key('px-slider-step-$i');
    PxDsColors colorsOf(WidgetTester tester) => PxDsThemeData.of(tester.element(find.byType(PxDsSlider))).colors;
    Color markColor(WidgetTester tester, int i) =>
        (tester.widget<DecoratedBox>(find.descendant(of: find.byKey(mark(i)), matching: find.byType(DecoratedBox))).decoration as BoxDecoration).color!;
    Text numberText(WidgetTester tester, int i) => tester.widget<Text>(find.descendant(of: find.byKey(number(i)), matching: find.byType(Text)));

    testWidgets('with 2 to 10 divisions there is a mark and a number at each step', (tester) async {
      for (final divisions in [2, 5, 10]) {
        await tester.pumpWidget(slider(value: 0, divisions: divisions));
        for (var i = 0; i <= divisions; i++) {
          expect(find.byKey(mark(i)), findsOneWidget, reason: 'mark $i of $divisions');
          expect(find.byKey(number(i)), findsOneWidget, reason: 'number $i of $divisions');
        }
        expect(find.byKey(mark(divisions + 1)), findsNothing);
      }
      expect(numberText(tester, 7).data, '7');
    });

    testWidgets('a continuous slider, 1 step or more than 10 show no marks or numbers', (tester) async {
      for (final divisions in [null, 1, 11]) {
        await tester.pumpWidget(slider(value: 2, divisions: divisions));
        expect(find.byKey(mark(0)), findsNothing, reason: 'divisions $divisions');
        expect(find.byKey(number(0)), findsNothing, reason: 'divisions $divisions');
      }
    });

    testWidgets('marks up to the value take the fill colour, the rest the track colour', (tester) async {
      await tester.pumpWidget(slider(value: 4, divisions: 10));
      final c = colorsOf(tester);
      for (var i = 0; i <= 10; i++) {
        expect(markColor(tester, i), i <= 4 ? c.colorControlFill : c.colorBorderControl, reason: 'mark $i');
      }
    });

    testWidgets('the end marks are thick and the marks between them thin', (tester) async {
      await tester.pumpWidget(slider(value: 4, divisions: 10));
      for (final i in [0, 10]) {
        expect(tester.getSize(find.byKey(mark(i))), const Size(4, 16), reason: 'end mark $i');
      }
      for (var i = 1; i < 10; i++) {
        expect(tester.getSize(find.byKey(mark(i))), const Size(2, 12), reason: 'mark $i');
      }
      // Thin or thick, each mark is centred on the line.
      final lineY = tester.getCenter(find.byKey(_line)).dy;
      expect(tester.getCenter(find.byKey(mark(0))).dy, closeTo(lineY, 0.5));
      expect(tester.getCenter(find.byKey(mark(5))).dy, closeTo(lineY, 0.5));
    });

    testWidgets('with no value every mark takes the track colour', (tester) async {
      await tester.pumpWidget(slider(divisions: 10));
      final c = colorsOf(tester);
      for (var i = 0; i <= 10; i++) {
        expect(markColor(tester, i), c.colorBorderControl);
      }
    });

    testWidgets('the selected number is bold, 20% larger and in the default text colour', (tester) async {
      await tester.pumpWidget(slider(value: 6, divisions: 10));
      final ds = PxDsThemeData.of(tester.element(find.byType(PxDsSlider)));
      final selected = numberText(tester, 6).style!;
      final other = numberText(tester, 5).style!;
      expect(selected.fontWeight, FontWeight.w700);
      expect(selected.fontSize, closeTo(ds.type.textBodyMd.fontSize! * 1.2, 0.01));
      expect(selected.color, ds.colors.colorTextDefault);
      expect(other.fontWeight, FontWeight.w400);
      expect(other.fontSize, ds.type.textBodyMd.fontSize);
      expect(other.color, ds.colors.colorTextMuted);
    });

    testWidgets('each number is centred under its mark and level with the others', (tester) async {
      await tester.pumpWidget(slider(value: 3, divisions: 10));
      final centreY = tester.getCenter(find.byKey(number(0))).dy;
      for (var i = 0; i <= 10; i++) {
        expect(tester.getCenter(find.byKey(number(i))).dx, closeTo(tester.getCenter(find.byKey(mark(i))).dx, 0.5), reason: 'number $i');
        // The selected, larger number sits 0.56 higher, so its digits are level (slider_intensity_test).
        expect(tester.getCenter(find.descendant(of: find.byKey(number(i)), matching: find.byType(Text))).dy, closeTo(i == 3 ? centreY - 0.56 : centreY, 0.1), reason: 'number $i');
      }
      expect(tester.getTopLeft(find.byKey(number(0))).dy, greaterThanOrEqualTo(tester.getBottomLeft(find.byKey(_line)).dy - 0.5));
    });

    testWidgets('in right-to-left text the first number is on the right', (tester) async {
      await tester.pumpWidget(slider(value: 3, divisions: 10, direction: TextDirection.rtl));
      expect(tester.getCenter(find.byKey(number(0))).dx, greaterThan(tester.getCenter(find.byKey(number(10))).dx));
    });

    testWidgets('the numbers use stepLabelFormatter when given', (tester) async {
      await tester.pumpWidget(themed(PxDsSlider(
        value: 1,
        min: 0,
        max: 2,
        divisions: 4,
        minLabel: 'Low',
        maxLabel: 'High',
        semanticFormatter: (v) => '$v',
        stepLabelFormatter: (v) => v.toStringAsFixed(1).replaceAll('.', ','),
        onChanged: (_) {},
      )));
      expect(numberText(tester, 1).data, '0,5');
    });

    testWidgets('by default a fractional step is written with no trailing zeros', (tester) async {
      await tester.pumpWidget(themed(PxDsSlider(value: 1, min: 0, max: 2, divisions: 4, minLabel: 'Low', maxLabel: 'High', semanticFormatter: (v) => '$v', onChanged: (_) {})));
      expect(numberText(tester, 1).data, '0.5');
      expect(numberText(tester, 2).data, '1');
    });

    testWidgets('screen readers do not hear the step numbers', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(slider(value: 3, divisions: 10));
      expect(find.semantics.byLabel('7'), findsNothing);
      handle.dispose();
    });

    testWidgets('the fill and the handle use color-control-fill', (tester) async {
      await tester.pumpWidget(themed(
        PxDsSlider(value: 5, divisions: 10, minLabel: 'None', maxLabel: 'Most', semanticFormatter: say, onChanged: (_) {}),
        brand: PxDsBrand.treatmint,
      ));
      final c = colorsOf(tester);
      expect(c.colorControlFill, isNot(c.colorActionPrimaryBg));
      final handle = tester.widget<Container>(find.byKey(_handle)).decoration! as BoxDecoration;
      expect(handle.color, c.colorControlFill);
      expect(markColor(tester, 5), c.colorControlFill);
    });

    testWidgets('when the numbers do not fit, the first, middle and last stay, and the selected one too', (tester) async {
      await tester.pumpWidget(themed(MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2), size: Size(360, 640)),
        child: SizedBox(width: 328, child: PxDsSlider(value: 3, divisions: 10, minLabel: 'None', maxLabel: 'Most', semanticFormatter: say, onChanged: (_) {})),
      )));
      expect(tester.takeException(), isNull);
      for (final i in [0, 3, 10]) {
        expect(find.byKey(number(i)), findsOneWidget, reason: 'number $i');
      }
      for (final i in [1, 2, 4, 6, 7, 8, 9]) {
        expect(find.byKey(number(i)), findsNothing, reason: 'number $i');
      }
      final shown = [for (var i = 0; i <= 10; i++) if (find.byKey(number(i)).evaluate().isNotEmpty) i];
      final boxes = [for (final i in shown) tester.getRect(find.descendant(of: find.byKey(number(i)), matching: find.byType(Text)))];
      for (var k = 1; k < boxes.length; k++) {
        expect(boxes[k].left, greaterThanOrEqualTo(boxes[k - 1].right), reason: 'numbers ${shown[k - 1]} and ${shown[k]} overlap');
      }
      for (var i = 0; i <= 10; i++) {
        expect(find.byKey(mark(i)), findsOneWidget);
      }
    });

    testWidgets('on a 360 dp phone at normal text, all 11 numbers of 0 to 10 are shown', (tester) async {
      await tester.pumpWidget(themed(MediaQuery(
        data: const MediaQueryData(size: Size(360, 640)),
        child: SizedBox(width: 328, child: PxDsSlider(value: 6, divisions: 10, minLabel: 'None', maxLabel: 'Most', semanticFormatter: say, onChanged: (_) {})),
      )));
      for (var i = 0; i <= 10; i++) {
        expect(find.byKey(number(i)), findsOneWidget, reason: 'number $i');
      }
    });

    testWidgets('with room, every number is shown at 200% text', (tester) async {
      await tester.pumpWidget(themed(MediaQuery(
        data: const MediaQueryData(textScaler: TextScaler.linear(2), size: Size(800, 640)),
        child: PxDsSlider(value: 3, divisions: 5, minLabel: 'None', maxLabel: 'Most', semanticFormatter: say, onChanged: (_) {}),
      )));
      for (var i = 0; i <= 5; i++) {
        expect(find.byKey(number(i)), findsOneWidget);
      }
    });
  });
}
