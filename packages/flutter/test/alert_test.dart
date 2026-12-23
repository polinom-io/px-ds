import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

Widget _alert({
  VoidCallback? onAction,
  String? actionLabel = 'Try again',
  PxDsAlertTone tone = PxDsAlertTone.danger,
  PxDsBrand brand = PxDsBrand.px,
  Brightness brightness = Brightness.light,
}) =>
    themed(
      PxDsAlert(
        tone: tone,
        title: 'Not saved',
        body: 'Check your connection.',
        actionLabel: actionLabel,
        onAction: actionLabel == null ? null : (onAction ?? () {}),
      ),
      brand: brand,
      brightness: brightness,
    );

void main() {
  setUpAll(loadBundledFonts);

  testWidgets('without an action there is no button', (tester) async {
    await tester.pumpWidget(_alert(actionLabel: null));
    expect(find.byType(PxDsButton), findsNothing);
  });

  testWidgets('tapping the action calls it', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_alert(onAction: () => calls++));
    await tester.tap(find.text('Try again'));
    expect(calls, 1);
  });

  testWidgets('the action is reached by Tab, shows the focus ring and runs on Enter and Space', (tester) async {
    var calls = 0;
    await tester.pumpWidget(_alert(onAction: () => calls++));
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(calls, 2);
    final material = tester.widget<Material>(find.descendant(of: find.byType(PxDsButton), matching: find.byType(Material)).first);
    final side = (material.shape! as RoundedRectangleBorder).side;
    expect(side.width, PxDsTokens.borderWidthFocus);
    expect(side.color, PxDsThemeData.of(tester.element(find.byType(PxDsAlert))).colors.colorFocusRing);
  });

  testWidgets('semantics: a live region for the message, and the action as its own button', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_alert());
    final message = tester.getSemantics(find.text('Not saved'));
    expect(message, isSemantics(isLiveRegion: true));
    expect(message.label, isNot(contains('Try again')));
    expect(tester.getSemantics(find.text('Try again')), isSemantics(label: 'Try again', isButton: true, hasTapAction: true));
    handle.dispose();
  });

  group('the tone reaches screen readers (#200)', () {
    const names = {
      PxDsAlertTone.info: 'Info',
      PxDsAlertTone.success: 'Success',
      PxDsAlertTone.warning: 'Warning',
      PxDsAlertTone.danger: 'Error',
    };
    for (final MapEntry(key: tone, value: name) in names.entries) {
      testWidgets('with a title, the ${tone.name} message starts with "$name"', (tester) async {
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(_alert(tone: tone, actionLabel: null));
        final label = tester.getSemantics(find.text('Not saved')).label;
        expect(label, startsWith(name));
        expect(label, contains('Not saved'));
        expect(label, contains('Check your connection.'));
        handle.dispose();
      });
    }

    testWidgets('without a title, the tone is the title and is said once', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themed(const PxDsAlert(tone: PxDsAlertTone.danger, body: 'Check your connection.')));
      final label = tester.getSemantics(find.text('Error')).label;
      expect(RegExp('Error').allMatches(label).length, 1);
      handle.dispose();
    });

    testWidgets('toneLabel translates the tone, read first and shown as the default title', (tester) async {
      final handle = tester.ensureSemantics();
      await tester.pumpWidget(themed(const Column(children: [
        PxDsAlert(tone: PxDsAlertTone.warning, toneLabel: 'Advertencia', title: 'Sin conexión'),
        PxDsAlert(tone: PxDsAlertTone.danger, toneLabel: 'Error de guardado'),
      ])));
      expect(tester.getSemantics(find.text('Sin conexión')).label, startsWith('Advertencia'));
      expect(find.text('Error de guardado'), findsOneWidget);
      expect(find.text('Error'), findsNothing);
      handle.dispose();
    });
  });

  testWidgets('the action is at least 48 by 48 dp', (tester) async {
    await tester.pumpWidget(_alert(actionLabel: 'Go'));
    final size = tester.getSize(find.byType(PxDsButton));
    expect(size.width, greaterThanOrEqualTo(48));
    expect(size.height, greaterThanOrEqualTo(48));
  });

  testWidgets('200% text on a narrow screen: a long action label wraps without overflow', (tester) async {
    await tester.pumpWidget(themed(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(2), size: Size(320, 640)),
      child: SizedBox(
        width: 288,
        child: PxDsAlert(tone: PxDsAlertTone.danger, title: 'Not saved', body: 'Check your connection.', actionLabel: 'Try saving the entry again', onAction: () {}),
      ),
    )));
    expect(tester.takeException(), isNull);
  });

  test('a label and a callback come together', () {
    expect(() => PxDsAlert(actionLabel: 'Try again'), throwsAssertionError);
    expect(() => PxDsAlert(onAction: () {}), throwsAssertionError);
  });

  group('guidelines in all four themes', () {
    for (final brand in PxDsBrand.values) {
      for (final brightness in Brightness.values) {
        testWidgets('${brand.name} ${brightness.name}', (tester) async {
          final handle = tester.ensureSemantics();
          await tester.pumpWidget(_alert(brand: brand, brightness: brightness));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  });
}
