import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

const _label = 'Average, 0\u00A0to\u00A010';
const _phrase = '$_label: 5.42';

Widget _page(Widget child, {double? width = 158, double textScale = 1, TextDirection direction = TextDirection.ltr, PxDsBrand brand = PxDsBrand.px, Brightness brightness = Brightness.light}) => themed(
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

Text _text(WidgetTester tester, String text) => tester.widget<Text>(find.text(text));
int _lines(WidgetTester tester, String text) => tester.renderObject<RenderParagraph>(find.descendant(of: find.text(text), matching: find.byType(RichText))).getBoxesForSelection(TextSelection(baseOffset: 0, extentOffset: text.length)).map((b) => b.top).toSet().length;

void main() {
  setUpAll(loadBundledFonts);

  group('semantics', () {
    testWidgets('is one phrase, label first, with no role and no action', (tester) async {
      await tester.pumpWidget(_page(const PxDsStat(value: '5.42', label: _label)));
      final data = tester.getSemantics(find.bySemanticsLabel(_phrase)).getSemanticsData();
      expect(data.flagsCollection.isButton, isFalse);
      expect(data.flagsCollection.isHeader, isFalse);
      expect(data.flagsCollection.isLiveRegion, isFalse);
      expect(data.hasAction(SemanticsAction.tap), isFalse);
      expect(find.bySemanticsLabel('5.42'), findsNothing);
      expect(find.bySemanticsLabel(_label), findsNothing);
    });

    testWidgets('two stats are two stops', (tester) async {
      await tester.pumpWidget(_page(const Column(children: [
        PxDsStat(value: '5.42', label: _label),
        PxDsStat(value: '12', label: 'Entries'),
      ])));
      expect(find.bySemanticsLabel(_phrase), findsOneWidget);
      expect(find.bySemanticsLabel('Entries: 12'), findsOneWidget);
    });

    testWidgets('semanticLabel replaces the phrase', (tester) async {
      await tester.pumpWidget(_page(const PxDsStat(value: '5.42', label: _label, semanticLabel: 'Average 5.42 of 10')));
      expect(find.bySemanticsLabel('Average 5.42 of 10'), findsOneWidget);
      expect(find.bySemanticsLabel(_phrase), findsNothing);
    });

    testWidgets('is not a Tab stop', (tester) async {
      await tester.pumpWidget(_page(Column(children: [
        const PxDsStat(value: '5.42', label: _label),
        PxDsButton(label: 'Next', onPressed: () {}),
      ])));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      final focused = FocusManager.instance.primaryFocus!.context!;
      expect(focused.findAncestorWidgetOfExactType<PxDsButton>(), isNotNull);
    });
  });

  group('look', () {
    for (final brand in PxDsBrand.values) {
      for (final brightness in Brightness.values) {
        testWidgets('${brand.name} ${brightness.name}: main text colour over muted, both at 7:1', (tester) async {
          await tester.pumpWidget(_page(const PxDsStat(value: '5.42', label: _label), brand: brand, brightness: brightness));
          final c = PxDsThemeData.of(tester.element(find.byType(PxDsStat))).colors;
          expect(_text(tester, '5.42').style!.color, c.colorTextDefault);
          expect(_text(tester, _label).style!.color, c.colorTextMuted);
          for (final ground in [c.colorSurfacePage, c.colorSurfaceSunken, c.colorSurfaceDefault, c.colorSurfaceRaised, c.colorSurfaceOverlay]) {
            for (final ink in [c.colorTextDefault, c.colorTextMuted]) {
              final (a, b) = (ink.computeLuminance(), ground.computeLuminance());
              expect(a > b ? (a + .05) / (b + .05) : (b + .05) / (a + .05), greaterThanOrEqualTo(7));
            }
          }
        });
      }
    }

    testWidgets('the figure is over the label, space-1 apart, at the start of the line', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(_page(const PxDsStat(value: '5.42', label: _label), direction: direction));
        final (figure, label) = (tester.getRect(find.text('5.42')), tester.getRect(find.text(_label)));
        expect(label.top - figure.bottom, PxDsTokens.space1);
        direction == TextDirection.ltr ? expect(figure.left, label.left) : expect(figure.right, label.right);
      }
    });
  });

  group('size', () {
    double? size(WidgetTester tester, String value) => _text(tester, value).style!.fontSize;

    testWidgets('the figure is 36, and 22 when it does not fit on one line', (tester) async {
      await tester.pumpWidget(_page(const PxDsStat(value: '5.42', label: _label)));
      expect(size(tester, '5.42'), 36);
      await tester.pumpWidget(_page(const PxDsStat(value: '10.00', label: _label), width: 80));
      expect(size(tester, '10.00'), 22);
      expect(_lines(tester, '10.00'), 1);
    });

    testWidgets('the fit counts the text size of the reader', (tester) async {
      await tester.pumpWidget(_page(const PxDsStat(value: '10.00', label: _label), textScale: 2));
      expect(size(tester, '10.00'), 22);
      expect(_lines(tester, '10.00'), 1);
      expect(tester.getSize(find.text('10.00')).height, greaterThan(50), reason: 'still doubled');
    });

    testWidgets('the fit counts bold text from the system', (tester) async {
      Future<double?> at({required bool bold, required double width}) async {
        await tester.pumpWidget(themed(Builder(
          builder: (context) => MediaQuery(
            data: MediaQuery.of(context).copyWith(boldText: bold),
            child: Align(alignment: Alignment.topLeft, child: SizedBox(width: width, child: const PxDsStat(value: '1,284', label: _label))),
          ),
        )));
        return size(tester, '1,284');
      }

      var smaller = 0;
      for (var width = 60.0; width < 110; width++) {
        final normal = await at(bold: false, width: width);
        final bold = await at(bold: true, width: width);
        expect(_lines(tester, '1,284'), 1, reason: 'width $width');
        if (normal == 36 && bold == 22) smaller++;
      }
      expect(smaller, greaterThan(0), reason: 'the bold figure is wider, so it steps down at some width where the normal one fits');
    });

    testWidgets('a number is never split over two lines: it shrinks to the width as a last resort', (tester) async {
      // Two cards side by side on a 360 wide phone leave 110 each.
      await tester.pumpWidget(_page(const PxDsStat(value: '10.00', label: 'Highest'), width: 110, textScale: 2));
      expect(tester.takeException(), isNull);
      expect(_lines(tester, '10.00'), 1);
      final drawn = tester.getRect(find.text('10.00'));
      expect(drawn.width, lessThanOrEqualTo(110.01));
      expect(drawn.width, greaterThan(105), reason: 'no smaller than needed');
      expect(drawn.left, tester.getRect(find.text('Highest')).left);
    });

    testWidgets('no-break spaces keep a number and its unit, and a range, on one line', (tester) async {
      await tester.pumpWidget(_page(const PxDsStat(value: '1,250\u00A0mg', label: _label), width: 110, textScale: 1.5));
      expect(_lines(tester, '1,250\u00A0mg'), 1);
      await tester.pumpWidget(_page(const PxDsStat(value: '5.42', label: _label), width: 110));
      final range = tester.renderObject<RenderParagraph>(find.descendant(of: find.text(_label), matching: find.byType(RichText)));
      final tops = range.getBoxesForSelection(TextSelection(baseOffset: _label.indexOf('0'), extentOffset: _label.length)).map((b) => b.top).toSet();
      expect(_lines(tester, _label), 2);
      expect(tops, hasLength(1));
    });

    testWidgets('words that still do not fit wrap, and nothing is cut at 200%', (tester) async {
      const words = 'No entries this month';
      await tester.pumpWidget(_page(const PxDsStat(value: words, label: 'Highest value recorded'), textScale: 2));
      expect(tester.takeException(), isNull);
      expect(size(tester, words), 22);
      expect(_lines(tester, words), greaterThan(1));
      expect(_lines(tester, 'Highest value recorded'), greaterThan(1));
      for (final p in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
        expect(p.didExceedMaxLines, isFalse);
      }
    });

    testWidgets('works without a width limit', (tester) async {
      await tester.pumpWidget(_page(const Row(mainAxisSize: MainAxisSize.min, children: [PxDsStat(value: '5.42', label: _label)]), width: 328));
      expect(tester.takeException(), isNull);
      expect(size(tester, '5.42'), 36);
    });
  });
}
