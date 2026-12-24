import 'dart:ui' show Tristate;

import 'package:flutter/gestures.dart' show PointerDeviceKind;
import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

Widget _row({
  Key? key,
  String title = 'Tuesday 22, 14:30',
  String? subtitle = 'Left knee, front',
  String? value = '6.25',
  Widget? leading,
  VoidCallback? onTap,
  bool enabled = true,
  bool showCaret = true,
  String? semanticLabel,
}) =>
    PxDsListRow(key: key, title: title, subtitle: subtitle, value: value, leading: leading, onTap: onTap, enabled: enabled, showCaret: showCaret, semanticLabel: semanticLabel);

Widget _page(Widget child, {double width = 328, double textScale = 1, TextDirection direction = TextDirection.ltr, PxDsBrand brand = PxDsBrand.px, Brightness brightness = Brightness.light}) => themed(
      Directionality(
        textDirection: direction,
        child: MediaQuery(
          data: MediaQueryData(textScaler: TextScaler.linear(textScale)),
          child: Align(alignment: Alignment.topLeft, child: SizedBox(width: width, child: SingleChildScrollView(child: child))),
        ),
      ),
      brand: brand,
      brightness: brightness,
    );

const _name = 'Tuesday 22, 14:30, Left knee, front, 6.25';
Finder get _caret => find.byKey(const Key('px-list-row-caret'));
Finder get _ring => find.byKey(const Key('px-list-row-focus'));
SemanticsData _data(WidgetTester tester, String label) => tester.getSemantics(find.bySemanticsLabel(label)).getSemanticsData();

void main() {
  setUpAll(loadBundledFonts);

  group('action', () {
    testWidgets('a tap anywhere on the row calls the handler once', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_page(_row(onTap: () => taps++, leading: const PxDsIcon(PxDsIcons.bell))));
      final r = tester.getRect(find.byType(PxDsListRow));
      for (final (i, at) in [r.topLeft + const Offset(1, 1), r.center, r.bottomRight - const Offset(1, 1)].indexed) {
        await tester.tapAt(at);
        await tester.pump();
        expect(taps, i + 1);
      }
    });

    testWidgets('Enter and Space call it, and each row is a Tab stop in order', (tester) async {
      final log = <String>[];
      await tester.pumpWidget(_page(Column(children: [
        _row(title: 'A', onTap: () => log.add('A')),
        _row(title: 'Static'),
        _row(title: 'Off', onTap: () => log.add('Off'), enabled: false),
        _row(title: 'B', onTap: () => log.add('B')),
      ])));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.space);
      expect(log, ['A', 'B']);
    });

    testWidgets('a disabled row ignores touch', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_page(_row(onTap: () => taps++, enabled: false)));
      await tester.tap(find.byType(PxDsListRow));
      expect(taps, 0);
    });
  });

  group('screen reader', () {
    testWidgets('one button named by title, subtitle and value', (tester) async {
      var taps = 0;
      await tester.pumpWidget(_page(_row(onTap: () => taps++, leading: const PxDsIcon(PxDsIcons.bell, semanticLabel: 'Bell'))));
      final data = _data(tester, _name);
      expect(data.flagsCollection.isButton, isTrue);
      expect(data.flagsCollection.isEnabled, Tristate.isTrue);
      expect(find.bySemanticsLabel(RegExp('Bell')), findsNothing);
      tester.semantics.tap(find.semantics.byLabel(_name));
      expect(taps, 1);
    });

    testWidgets('leaves out what is not there, and semanticLabel replaces the name', (tester) async {
      await tester.pumpWidget(_page(Column(children: [
        _row(title: 'Only a title', subtitle: null, value: null, onTap: () {}),
        _row(onTap: () {}, semanticLabel: 'Tuesday 22, highest 6.25 of 10'),
      ])));
      expect(find.bySemanticsLabel('Only a title'), findsOneWidget);
      expect(find.bySemanticsLabel('Tuesday 22, highest 6.25 of 10'), findsOneWidget);
      expect(find.bySemanticsLabel(_name), findsNothing);
    });

    testWidgets('a static row is text and a disabled one is a disabled button', (tester) async {
      await tester.pumpWidget(_page(_row()));
      expect(_data(tester, _name).flagsCollection.isButton, isFalse);
      expect(_data(tester, _name).flagsCollection.isEnabled, Tristate.none);
      expect(_data(tester, _name).hasAction(SemanticsAction.tap), isFalse);

      await tester.pumpWidget(_page(_row(onTap: () {}, enabled: false)));
      expect(_data(tester, _name).flagsCollection.isButton, isTrue);
      expect(_data(tester, _name).flagsCollection.isEnabled, Tristate.isFalse);
      expect(_data(tester, _name).hasAction(SemanticsAction.tap), isFalse);
    });

    testWidgets('reports the keyboard focus', (tester) async {
      await tester.pumpWidget(_page(_row(onTap: () {})));
      expect(_data(tester, _name).flagsCollection.isFocused, Tristate.isFalse);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_data(tester, _name).flagsCollection.isFocused, Tristate.isTrue);
    });
  });

  group('look', () {
    testWidgets('the caret shows on rows with a handler, unless hidden', (tester) async {
      await tester.pumpWidget(_page(_row(onTap: () {})));
      expect(_caret, findsOneWidget);
      await tester.pumpWidget(_page(_row(onTap: () {}, showCaret: false)));
      expect(_caret, findsNothing);
      await tester.pumpWidget(_page(_row()));
      expect(_caret, findsNothing);
    });

    testWidgets('the focus ring is inside the row', (tester) async {
      await tester.pumpWidget(_page(_row(onTap: () {})));
      expect(_ring, findsNothing);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(tester.getRect(_ring), tester.getRect(find.byType(PxDsListRow)));
    });

    testWidgets('a leading icon takes the main text colour', (tester) async {
      await tester.pumpWidget(_page(_row(leading: const PxDsIcon(PxDsIcons.bell))));
      final theme = IconTheme.of(tester.element(find.byType(PxDsIcon)));
      expect(theme.color, PxDsColors.pxLight.colorTextDefault);
    });

    testWidgets('subtitle and caret take the main text colour under a state layer, where muted is below 7:1', (tester) async {
      const c = PxDsColors.pxLight;
      Color? subtitle() => tester.widget<Text>(find.text('Left knee, front')).style!.color;
      Color? caret() => tester.widget<PxDsIcon>(_caret).color;
      await tester.pumpWidget(_page(_row(onTap: () {})));
      expect((subtitle(), caret()), (c.colorTextMuted, c.colorTextMuted));

      final press = await tester.startGesture(tester.getCenter(find.byType(PxDsListRow)));
      await tester.pump(const Duration(milliseconds: 200));
      expect((subtitle(), caret()), (c.colorTextDefault, c.colorTextDefault));
      await press.up();
      await tester.pump();
      expect(subtitle(), c.colorTextMuted);

      // Hover shows only while the last input was not a touch.
      FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
      addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
      final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
      await mouse.addPointer(location: tester.getCenter(find.byType(PxDsListRow)));
      addTearDown(mouse.removePointer);
      await tester.pumpAndSettle();
      expect((subtitle(), caret()), (c.colorTextDefault, c.colorTextDefault));
    });

    test('the main text colour keeps 7:1 under the hover and pressed layers, on every surface', () {
      double ratio(Color a, Color b) {
        final (x, y) = (a.computeLuminance(), b.computeLuminance());
        return x > y ? (x + .05) / (y + .05) : (y + .05) / (x + .05);
      }

      for (final (name, c) in [('px light', PxDsColors.pxLight), ('px dark', PxDsColors.pxDark), ('tm light', PxDsColors.treatmintLight), ('tm dark', PxDsColors.treatmintDark)]) {
        for (final surface in [c.colorSurfacePage, c.colorSurfaceSunken, c.colorSurfaceDefault, c.colorSurfaceRaised, c.colorSurfaceOverlay]) {
          for (final opacity in [PxDsTokens.opacityStateHover, PxDsTokens.opacityStatePressed]) {
            final ground = Color.alphaBlend(c.colorTextDefault.withValues(alpha: opacity), surface);
            expect(ratio(c.colorTextDefault, ground), greaterThanOrEqualTo(7), reason: '$name, title, $opacity on $surface');
          }
        }
      }
    });

    testWidgets('mirrors in right-to-left layouts', (tester) async {
      await tester.pumpWidget(_page(_row(onTap: () {}), direction: TextDirection.rtl));
      expect(tester.getCenter(_caret).dx, lessThan(tester.getCenter(find.text('6.25')).dx));
      expect(tester.getCenter(find.text('6.25')).dx, lessThan(tester.getCenter(find.text('Left knee, front')).dx));
      expect(tester.widget<PxDsIcon>(_caret).icon, PxDsIcons.caretLeft);
    });
  });

  group('size', () {
    testWidgets('stays 48 high when the reader makes text smaller', (tester) async {
      await tester.pumpWidget(_page(_row(subtitle: null, value: null, onTap: () {}), textScale: 0.8));
      expect(tester.getSize(find.byType(PxDsListRow)).height, 48);
    });

    testWidgets('fills the width and is at least 48 high', (tester) async {
      await tester.pumpWidget(_page(_row(title: 'A', subtitle: null, value: null, onTap: () {})));
      expect(tester.getSize(find.byType(PxDsListRow)), const Size(328, 48));
      await tester.pumpWidget(_page(_row(onTap: () {})));
      expect(tester.getSize(find.byType(PxDsListRow)).height, greaterThan(48));
    });

    testWidgets('a value that fits is at the end; one over half of the space goes below', (tester) async {
      await tester.pumpWidget(_page(_row(onTap: () {})));
      expect(tester.getTopLeft(find.text('6.25')).dx, greaterThan(tester.getTopRight(find.text('Left knee, front')).dx));
      const long = 'Every morning and evening';
      await tester.pumpWidget(_page(_row(onTap: () {}, value: long)));
      expect(tester.getTopLeft(find.text(long)).dy, greaterThanOrEqualTo(tester.getBottomLeft(find.text('Left knee, front')).dy));
      expect(tester.getTopLeft(find.text(long)).dx, tester.getTopLeft(find.text('Left knee, front')).dx);
    });

    testWidgets('long text wraps at 200% on a narrow phone without overflow', (tester) async {
      const title = 'A long title that needs more than one line to be read in full';
      await tester.pumpWidget(_page(
        _row(title: title, subtitle: title, value: 'Not recorded', leading: const PxDsIcon(PxDsIcons.bell), onTap: () {}),
        width: 288,
        textScale: 2,
      ));
      expect(tester.takeException(), isNull);
      for (final p in tester.renderObjectList<RenderParagraph>(find.descendant(of: find.byType(PxDsListRow), matching: find.byType(RichText)))) {
        expect(p.didExceedMaxLines, isFalse);
      }
      expect(tester.getSize(find.text(title).first).height, greaterThan(64));
    });

    testWidgets('works in a lazy list with dividers', (tester) async {
      await tester.pumpWidget(themed(ListView.separated(itemCount: 200, separatorBuilder: (_, __) => const PxDsDivider(), itemBuilder: (_, i) => _row(title: 'Row $i', onTap: () {}))));
      expect(tester.takeException(), isNull);
      expect(find.byType(PxDsListRow).evaluate().length, lessThan(30));
    });

    for (final brand in PxDsBrand.values) {
      for (final brightness in Brightness.values) {
        testWidgets('meets the tap target and contrast guidelines: ${brand.name} ${brightness.name}', (tester) async {
          await tester.pumpWidget(_page(Column(children: [_row(onTap: () {}), _row(title: 'A', subtitle: null, value: null, onTap: () {}), _row()]), brand: brand, brightness: brightness));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
        });
      }
    }
  });
}
