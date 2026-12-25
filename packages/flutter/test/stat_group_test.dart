import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

const _average = PxDsStat(value: '5.42', label: 'Average, 0\u00A0to\u00A010');
const _highest = PxDsStat(value: '10.00', label: 'Highest');
const _entries = PxDsStat(value: '12', label: 'Entries');

/// A 360 wide phone with 16 of margin on each side.
const _phone = 328.0;

Widget _page(
  Widget child, {
  double width = _phone,
  double textScale = 1,
  bool bold = false,
  TextDirection direction = TextDirection.ltr,
  PxDsBrand brand = PxDsBrand.px,
  Brightness brightness = Brightness.light,
}) => themed(
  Directionality(
    textDirection: direction,
    child: MediaQuery(
      data: MediaQueryData(textScaler: TextScaler.linear(textScale), boldText: bold),
      child: Align(
        alignment: Alignment.topLeft,
        child: SizedBox(width: width, child: SingleChildScrollView(child: child)),
      ),
    ),
  ),
  brand: brand,
  brightness: brightness,
);

RenderParagraph _paragraph(WidgetTester tester, String text) => tester.renderObject<RenderParagraph>(find.descendant(of: find.text(text), matching: find.byType(RichText)));

Set<double> _tops(WidgetTester tester, String text, int start, int end) => _paragraph(tester, text).getBoxesForSelection(TextSelection(baseOffset: start, extentOffset: end)).map((b) => b.top).toSet();

int _lines(WidgetTester tester, String text) => _tops(tester, text, 0, text.length).length;

/// Whether every word of [text] is on one line. A no-break space joins two words.
bool _wordsWhole(WidgetTester tester, String text) => RegExp('[^ ]+').allMatches(text).every((word) => _tops(tester, text, word.start, word.end).length == 1);

double? _size(WidgetTester tester, String value) => tester.widget<Text>(find.text(value)).style!.fontSize;

/// The number of columns drawn: how many different left edges the figures have.
int _columns(WidgetTester tester, List<PxDsStat> stats) => stats.map((s) => tester.getTopLeft(find.text(s.value)).dx.round()).toSet().length;

void main() {
  setUpAll(loadBundledFonts);

  group('columns', () {
    testWidgets('two framed stats on a phone: two columns at 100%, one at 200% with a long word', (tester) async {
      const stats = [_average, PxDsStat(value: '12', label: 'Medications')];
      await tester.pumpWidget(_page(PxDsStatGroup(stats: stats)));
      expect(_columns(tester, stats), 2);
      await tester.pumpWidget(_page(PxDsStatGroup(stats: stats), textScale: 2));
      expect(_columns(tester, stats), 1);
      expect(tester.takeException(), isNull);
      expect(_wordsWhole(tester, 'Medications'), isTrue);
      expect(_size(tester, '5.42'), 36, reason: 'columns go before type size');
    });

    testWidgets('three stats go through three, two and one columns as the width shrinks', (tester) async {
      const stats = [_average, _highest, _entries];
      final seen = <int>[];
      for (var width = 700.0; width >= 160; width -= 4) {
        await tester.pumpWidget(_page(PxDsStatGroup(stats: stats, maxColumns: 3), width: width));
        expect(tester.takeException(), isNull);
        final columns = _columns(tester, stats);
        if (seen.isEmpty || seen.last != columns) seen.add(columns);
        for (final stat in stats) {
          expect(_lines(tester, stat.value), 1, reason: '${stat.value} at $width');
          expect(_wordsWhole(tester, stat.label), isTrue, reason: '${stat.label} at $width');
        }
      }
      expect(seen, [3, 2, 1]);
    });

    testWidgets('are never more than maxColumns, 2 by default, or than the stats', (tester) async {
      const stats = [_average, _highest, _entries];
      await tester.pumpWidget(_page(PxDsStatGroup(stats: stats), width: 760));
      expect(_columns(tester, stats), 2);
      await tester.pumpWidget(_page(PxDsStatGroup(stats: stats, maxColumns: 1), width: 760));
      expect(_columns(tester, stats), 1);
      await tester.pumpWidget(_page(PxDsStatGroup(stats: const [_average, _entries], maxColumns: 5), width: 760));
      expect(tester.getSize(find.byType(PxDsCard).first).width, (760 - PxDsTokens.space4) / 2);
    });

    testWidgets('one wide figure changes them for the whole group, and every figure keeps one size', (tester) async {
      const stats = [_average, _entries, PxDsStat(value: '1,284,300', label: 'Steps')];
      await tester.pumpWidget(_page(PxDsStatGroup(stats: stats)));
      expect(_columns(tester, stats), 1);
      expect(stats.map((s) => _size(tester, s.value)).toSet(), {36});
    });

    testWidgets('without a frame the stats have more space, so two columns last longer', (tester) async {
      const stats = [_average, _highest];
      await tester.pumpWidget(_page(PxDsStatGroup(stats: stats), width: 240));
      expect(_columns(tester, stats), 1);
      await tester.pumpWidget(_page(PxDsStatGroup(stats: stats, framed: false), width: 240));
      expect(_columns(tester, stats), 2);
    });

    testWidgets('follow a change of stats', (tester) async {
      await tester.pumpWidget(_page(PxDsStatGroup(stats: const [_average, _entries])));
      expect(_columns(tester, const [_average, _entries]), 2);
      const wide = [_average, PxDsStat(value: '1,284,300', label: 'Entries')];
      await tester.pumpWidget(_page(PxDsStatGroup(stats: wide)));
      expect(_columns(tester, wide), 1);
    });

    testWidgets('with bold text on, no width breaks a figure or a word', (tester) async {
      // The figures are narrow, so the words of the labels set the columns.
      const stats = [PxDsStat(value: '4', label: 'Medications'), PxDsStat(value: '12', label: 'Measurements')];
      for (final bold in [false, true]) {
        for (var width = 200.0; width < 400; width++) {
          await tester.pumpWidget(_page(PxDsStatGroup(stats: stats), width: width, bold: bold));
          for (final stat in stats) {
            expect(_lines(tester, stat.value), 1, reason: '${stat.value} at $width, bold $bold');
            expect(_wordsWhole(tester, stat.label), isTrue, reason: '${stat.label} at $width, bold $bold');
          }
        }
      }
    });

    testWidgets('a hyphenated word and text joined by no-break spaces stay whole', (tester) async {
      const stats = [PxDsStat(value: '7', label: 'Follow-up visits'), PxDsStat(value: '3', label: 'Dose, 1,250\u00A0mg')];
      for (var width = 170.0; width < 400; width += 2) {
        await tester.pumpWidget(_page(PxDsStatGroup(stats: stats), width: width));
        for (final stat in stats) {
          expect(_wordsWhole(tester, stat.label), isTrue, reason: '${stat.label} at $width');
        }
      }
    });
  });

  group('one column that is still too narrow', () {
    testWidgets('all the figures use the small size together', (tester) async {
      const stats = [_entries, PxDsStat(value: '1,284,300', label: 'Steps')];
      await tester.pumpWidget(_page(PxDsStatGroup(stats: stats), width: 180));
      expect(stats.map((s) => _size(tester, s.value)).toSet(), {22});
      expect(_lines(tester, '1,284,300'), 1);
    });

    testWidgets('a number shrinks alone to the width, and words wrap', (tester) async {
      const stats = [_entries, PxDsStat(value: '1,284,300', label: 'Steps'), PxDsStat(value: 'No entries', label: 'Pain')];
      await tester.pumpWidget(_page(PxDsStatGroup(stats: stats), width: 210, textScale: 2));
      expect(tester.takeException(), isNull);
      expect(_lines(tester, '1,284,300'), 1);
      expect(tester.getRect(find.text('1,284,300')).width, lessThanOrEqualTo(210 - 2 * PxDsTokens.space6 + .01));
      expect(tester.getRect(find.text('12')).height, greaterThan(tester.getRect(find.text('1,284,300')).height), reason: 'only the one that does not fit shrinks');
      expect(_lines(tester, 'No entries'), 2);
    });

    testWidgets('a label word wider than the card breaks, and is never cut', (tester) async {
      const stats = [PxDsStat(value: '4', label: 'Electroencephalograms'), _entries];
      await tester.pumpWidget(_page(PxDsStatGroup(stats: stats), width: 200, textScale: 2));
      expect(tester.takeException(), isNull);
      expect(_lines(tester, 'Electroencephalograms'), greaterThan(1));
      expect(_paragraph(tester, 'Electroencephalograms').didExceedMaxLines, isFalse);
      expect(_size(tester, '4'), 36, reason: 'a label never makes the figures smaller');
    });
  });

  group('layout', () {
    testWidgets('fills each row from the start, space-4 apart, and leaves the rest of the last one empty', (tester) async {
      for (final direction in TextDirection.values) {
        await tester.pumpWidget(_page(PxDsStatGroup(stats: const [_average, _highest, _entries]), direction: direction));
        final cards = [for (var i = 0; i < 3; i++) tester.getRect(find.byType(PxDsCard).at(i))];
        const width = (_phone - PxDsTokens.space4) / 2;
        expect(cards.map((c) => c.width).toSet(), {width});
        final (start, end) = direction == TextDirection.ltr ? (0.0, width + PxDsTokens.space4) : (width + PxDsTokens.space4, 0.0);
        final edge = tester.getTopLeft(find.byType(PxDsStatGroup)).dx;
        expect(cards.map((c) => c.left - edge), [start, end, start], reason: direction.name);
        expect(cards[1].top, cards[0].top);
        expect(cards[2].top - cards[0].bottom, PxDsTokens.space4);
      }
    });

    testWidgets('cards in one row have the same height when only one label wraps', (tester) async {
      await tester.pumpWidget(_page(PxDsStatGroup(stats: const [_average, _entries])));
      expect(_lines(tester, _average.label), 2);
      expect(_lines(tester, _entries.label), 1);
      expect(tester.getSize(find.byType(PxDsCard).first).height, tester.getSize(find.byType(PxDsCard).last).height);
      expect(tester.getTopLeft(find.text('5.42')).dy, tester.getTopLeft(find.text('12')).dy);
    });

    testWidgets('has one card for each stat, and none without a frame', (tester) async {
      await tester.pumpWidget(_page(PxDsStatGroup(stats: const [_average, _entries])));
      expect(find.byType(PxDsCard), findsNWidgets(2));
      await tester.pumpWidget(_page(PxDsStatGroup(stats: const [_average, _entries], framed: false)));
      expect(find.byType(PxDsCard), findsNothing);
      expect(tester.getTopLeft(find.text('5.42')), tester.getTopLeft(find.byType(PxDsStatGroup)));
    });

    testWidgets('takes no space without stats', (tester) async {
      await tester.pumpWidget(_page(PxDsStatGroup(stats: const [])));
      expect(tester.takeException(), isNull);
      expect(tester.getSize(find.byType(PxDsStatGroup)).height, 0);
    });

    testWidgets('keeps the key of each stat', (tester) async {
      await tester.pumpWidget(_page(PxDsStatGroup(stats: const [PxDsStat(key: Key('entries'), value: '12', label: 'Entries')])));
      expect(find.byKey(const Key('entries')), findsOneWidget);
    });

    test('needs at least one column', () {
      expect(() => PxDsStatGroup(stats: const [_entries], maxColumns: 0), throwsAssertionError);
    });

    testWidgets('says so when the width has no limit', (tester) async {
      await tester.pumpWidget(_page(SingleChildScrollView(scrollDirection: Axis.horizontal, child: PxDsStatGroup(stats: const [_entries]))));
      expect(tester.takeException(), isA<FlutterError>().having((e) => e.message, 'message', contains('bounded width')));
    });

    for (final brand in PxDsBrand.values) {
      for (final brightness in Brightness.values) {
        testWidgets('${brand.name} ${brightness.name}: nothing overflows at 200%', (tester) async {
          for (final framed in [true, false]) {
            await tester.pumpWidget(_page(PxDsStatGroup(stats: const [_average, _highest, _entries], framed: framed), textScale: 2, brand: brand, brightness: brightness));
            expect(tester.takeException(), isNull);
            final c = PxDsThemeData.of(tester.element(find.byType(PxDsStatGroup))).colors;
            expect(tester.widget<Text>(find.text('5.42')).style!.color, c.colorTextDefault);
            expect(tester.widget<Text>(find.text('Highest')).style!.color, c.colorTextMuted);
          }
        });
      }
    }
  });

  group('semantics', () {
    testWidgets('each stat is one stop, in the order given, in any number of columns', (tester) async {
      const stats = [_average, PxDsStat(value: '10.00', label: 'Highest', semanticLabel: 'Highest, 10 of 10'), _entries];
      for (final maxColumns in [1, 2, 3]) {
        await tester.pumpWidget(_page(PxDsStatGroup(stats: stats, maxColumns: maxColumns), width: 760));
        final labels = tester.semantics.simulatedAccessibilityTraversal().map((n) => n.label).toList();
        expect(labels, ['${_average.label}: 5.42', 'Highest, 10 of 10', 'Entries: 12'], reason: '$maxColumns columns');
      }
    });

    testWidgets('is not a Tab stop', (tester) async {
      await tester.pumpWidget(_page(Column(children: [
        PxDsStatGroup(stats: const [_average, _entries]),
        PxDsButton(label: 'Next', onPressed: () {}),
      ])));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(FocusManager.instance.primaryFocus!.context!.findAncestorWidgetOfExactType<PxDsButton>(), isNotNull);
    });
  });
}
