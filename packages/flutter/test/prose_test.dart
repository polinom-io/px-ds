import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

const _blocks = <PxDsProseBlock>[
  PxDsProseHeading('What we collect'),
  PxDsProseParagraph([
    PxDsProseText('Read the '),
    PxDsProseLink('terms of use', target: '/terms'),
    PxDsProseText(' and the '),
    PxDsProseLink('privacy policy', target: '/privacy'),
    PxDsProseText('.'),
  ]),
  PxDsProseHeading('Details', depth: 1),
  PxDsProseList(ordered: true, items: [
    PxDsProseListItem([PxDsProseText('Account')], children: PxDsProseList(items: [PxDsProseListItem([PxDsProseText('Name')])])),
    PxDsProseListItem([PxDsProseText('Usage, see '), PxDsProseLink('metrics', target: '/metrics')]),
  ]),
  PxDsProseQuote([PxDsProseText('Keep it short.')], source: 'Data policy'),
  PxDsProseCode('final days = 30;'),
  PxDsProseDivider(),
  PxDsProseParagraph([PxDsProseEmphasis('Soft'), PxDsProseText(' '), PxDsProseStrong('loud'), PxDsProseText(' '), PxDsProseInlineCode('code')]),
];

Future<void> _pump(WidgetTester tester, Widget child, {double width = 360, double textScale = 1, bool bold = false}) async {
  tester.view.physicalSize = Size(width, 2400);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(boldText: bold);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(themed(SingleChildScrollView(child: child)));
}

Finder _text(String text) => find.text(text, findRichText: true);

/// The style each run of text is drawn with, by its text.
Map<String, TextStyle> _runs(WidgetTester tester) {
  final runs = <String, TextStyle>{};
  void visit(InlineSpan span, TextStyle inherited) {
    if (span is! TextSpan) return;
    final style = inherited.merge(span.style);
    if (span.text != null) runs[span.text!] = style;
    for (final child in span.children ?? const <InlineSpan>[]) {
      visit(child, style);
    }
  }

  for (final p in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
    visit(p.text, const TextStyle());
  }
  return runs;
}

Finder _rings() => find.byWidgetPredicate((w) => w is CustomPaint && w.foregroundPainter != null && w.key == const Key('px-focus-ring'));

List<SemanticsData> _nodes(WidgetTester tester) {
  final all = <SemanticsData>[];
  void walk(SemanticsNode node) {
    if (!node.isMergedIntoParent) all.add(node.getSemanticsData());
    for (final child in node.debugListChildrenInOrder(DebugSemanticsDumpOrder.traversalOrder)) {
      walk(child);
    }
  }

  walk(tester.binding.renderViews.first.owner!.semanticsOwner!.rootSemanticsNode!);
  return all;
}

void main() {
  final colors = PxDsTheme.extensions(PxDsBrand.px, Brightness.light).whereType<PxDsColors>().first;
  const type = PxDsTypography.standard;

  testWidgets('heading levels start at 2, follow the depth and stop at 6 with the style of level 4', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(
      tester,
      const PxDsProse(headingStart: 3, blocks: [
        PxDsProseHeading('H3'),
        PxDsProseHeading('H4', depth: 1),
        PxDsProseHeading('H5', depth: 2),
        PxDsProseHeading('H6', depth: 3),
        PxDsProseHeading('H7', depth: 4),
      ]),
    );
    final headings = {for (final n in _nodes(tester)) if (n.flagsCollection.isHeader) n.label: n.headingLevel};
    expect(headings, {'H3': 3, 'H4': 4, 'H5': 5, 'H6': 6, 'H7': 6});
    final runs = _runs(tester);
    expect(runs['H3']!.fontSize, type.textHeadingSm.fontSize);
    for (final h in ['H4', 'H5', 'H6', 'H7']) {
      expect(runs[h]!.fontSize, type.textTitleMd.fontSize, reason: h);
    }

    await _pump(tester, const PxDsProse(blocks: [PxDsProseHeading('H2')]));
    expect(_nodes(tester).singleWhere((n) => n.label == 'H2').headingLevel, 2);
    expect(_runs(tester)['H2']!.fontSize, type.textHeadingMd.fontSize);
    semantics.dispose();
  });

  testWidgets('a heading that skips a level is a mistake', (tester) async {
    await _pump(tester, const PxDsProse(blocks: [PxDsProseHeading('A'), PxDsProseHeading('B', depth: 1), PxDsProseHeading('C')]));
    expect(tester.takeException(), isNull);
    await _pump(tester, const PxDsProse(blocks: [PxDsProseHeading('A'), PxDsProseHeading('B', depth: 2)]));
    expect(tester.takeException(), isAssertionError);
  });

  testWidgets('a link with no handler is a mistake', (tester) async {
    await _pump(tester, const PxDsProse(blocks: [PxDsProseParagraph([PxDsProseLink('a', target: '/a')])]));
    expect(tester.takeException(), isAssertionError);
  });

  for (final (variant, body, gap, before, after) in [
    (PxDsProseVariant.standard, type.textBodyLg, 20.0, [40.0, 32.0, 24.0], 12.0),
    (PxDsProseVariant.compact, type.textBodyMd, 16.0, [32.0, 24.0, 20.0], 8.0),
  ]) {
    testWidgets('${variant.name}: text size and spacing', (tester) async {
      PxDsProseParagraph p(String text) => PxDsProseParagraph([PxDsProseText(text)]);
      await _pump(
        tester,
        PxDsProse(key: const Key('prose'), variant: variant, blocks: [
          p('a'), p('b'), const PxDsProseHeading('h2'), p('c'), const PxDsProseHeading('h3', depth: 1), p('d'), const PxDsProseHeading('h4', depth: 2), p('e'),
        ]),
      );
      expect(_runs(tester)['a']!.fontSize, body.fontSize);
      expect(_runs(tester)['a']!.color, colors.colorTextDefault);
      double space(String above, String below) => tester.getTopLeft(_text(below)).dy - tester.getBottomLeft(_text(above)).dy;
      expect(space('a', 'b'), gap);
      expect([space('b', 'h2'), space('c', 'h3'), space('d', 'h4')], before);
      expect([space('h2', 'c'), space('h3', 'd'), space('h4', 'e')], [after, after, after]);
      // No outer margin: flush with its parent.
      final box = tester.getRect(find.byKey(const Key('prose')));
      expect(tester.getTopLeft(_text('a')).dy, box.top);
      expect(tester.getBottomLeft(_text('e')).dy, box.bottom);
    });
  }

  testWidgets('the measure grows with the text size, and the text fills a narrow screen', (tester) async {
    final long = PxDsProse(blocks: [PxDsProseParagraph([PxDsProseText('word ' * 200)])]);
    double width() => tester.getSize(find.byType(RichText)).width;
    await _pump(tester, long, width: 1600);
    expect(width(), PxDsTokens.layoutMeasureText);
    await _pump(tester, long, width: 1600, textScale: 2);
    expect(width(), PxDsTokens.layoutMeasureText * 2);
    await _pump(tester, long, width: 320);
    expect(width(), 320 - 32);
  });

  testWidgets('nothing overflows at 320 wide and 200%, with a long URL and long code', (tester) async {
    final url = 'https://example.com/${'path' * 40}';
    await _pump(
      tester,
      PxDsProse(onLinkTap: (_) {}, blocks: [
        ..._blocks,
        PxDsProseParagraph([PxDsProseLink(url, target: url)]),
        PxDsProseCode('x' * 200),
      ]),
      width: 320,
      textScale: 2,
    );
    expect(tester.takeException(), isNull);
    for (final e in find.byType(RichText).evaluate()) {
      expect(tester.getRect(find.byWidget(e.widget)).right, lessThanOrEqualTo(320 - 16));
    }
  });

  testWidgets('marks: emphasis, strong and code, which is never under 16', (tester) async {
    await _pump(tester, PxDsProse(blocks: _blocks, onLinkTap: (_) {}));
    final runs = _runs(tester);
    expect(runs['Soft']!.fontStyle, FontStyle.italic);
    expect(runs['loud']!.fontWeight, FontWeight.w700);
    expect(runs['code']!.fontFamily, type.textCodeMd.fontFamily);
    expect(runs['code']!.backgroundColor, colors.colorSurfaceSunken);
    expect(runs['Data policy']!.color, colors.colorTextMuted);
    for (final run in runs.entries) {
      expect(run.value.fontSize, greaterThanOrEqualTo(16), reason: run.key);
    }
  });

  testWidgets('bold text setting reaches every run', (tester) async {
    await _pump(tester, PxDsProse(blocks: _blocks, onLinkTap: (_) {}), bold: true);
    for (final run in _runs(tester).entries) {
      expect(run.value.fontWeight, FontWeight.bold, reason: run.key);
    }
  });

  testWidgets('each block is its own node, and each link is a link with its text', (tester) async {
    final semantics = tester.ensureSemantics();
    final opened = <String>[];
    await _pump(tester, PxDsProse(blocks: _blocks, onLinkTap: opened.add));
    final nodes = _nodes(tester);
    final labels = [for (final n in nodes) if (n.label.isNotEmpty) n.label];
    expect(labels, containsAllInOrder(['What we collect', 'Read the ', 'terms of use', ' and the ', 'privacy policy', '.', 'Details', '1.\nAccount', 'Name', '2.', 'Usage, see ', 'metrics', 'Keep it short.\nData policy', 'final days = 30;', 'Soft loud code']));
    final links = nodes.where((n) => n.flagsCollection.isLink).toList();
    expect([for (final l in links) l.label], ['terms of use', 'privacy policy', 'metrics']);
    expect(links.any((l) => l.flagsCollection.isButton), isFalse);
    expect(links.every((l) => l.hasAction(SemanticsAction.tap)), isTrue);
    semantics.dispose();
  });

  testWidgets('the texts of a numbered list line up, past item 9 too', (tester) async {
    await _pump(tester, PxDsProse(blocks: [PxDsProseList(ordered: true, items: [for (var i = 1; i <= 10; i++) PxDsProseListItem([PxDsProseText('item $i')])])]));
    final lefts = {for (var i = 1; i <= 10; i++) tester.getTopLeft(_text('item $i')).dx};
    expect(lefts, hasLength(1));
    expect(tester.getTopRight(_text('10.')).dx, lessThan(lefts.single));
  });

  testWidgets('links open with a tap', (tester) async {
    final opened = <String>[];
    await _pump(tester, PxDsProse(blocks: _blocks, onLinkTap: opened.add));
    await tester.tapOnText(find.textRange.ofSubstring('privacy policy'));
    expect(opened, ['/privacy']);
    final link = _runs(tester)['privacy policy']!;
    expect(link.color, colors.colorTextLink);
    expect(link.decoration, TextDecoration.underline);
  });

  testWidgets('links take focus in reading order, show the ring and open with Enter', (tester) async {
    final opened = <String>[];
    await _pump(tester, PxDsProse(blocks: _blocks, onLinkTap: opened.add));
    expect(_rings(), findsNothing);
    for (var i = 0; i < 3; i++) {
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.pump();
      expect(_rings(), findsOneWidget);
      expect(tester.renderObject(_rings()), paints..rrect(color: colors.colorFocusRing, style: PaintingStyle.stroke));
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    }
    expect(opened, ['/terms', '/privacy', '/metrics']);
  });

  testWidgets('a focused link far down a long paragraph scrolls into view', (tester) async {
    await _pump(
      tester,
      PxDsProse(onLinkTap: (_) {}, blocks: [
        PxDsProseParagraph([PxDsProseText('word ' * 600), const PxDsProseLink('the end', target: '/end'), PxDsProseText(' word' * 600)]),
      ]),
    );
    tester.view.physicalSize = const Size(360, 600);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pumpAndSettle();
    final p = tester.renderObject<RenderParagraph>(find.byType(RichText));
    final box = p.getBoxesForSelection(const TextSelection(baseOffset: 3000, extentOffset: 3007)).first.toRect();
    final top = p.localToGlobal(box.topLeft).dy;
    expect(top, inInclusiveRange(0, 600 - box.height));
  });

  testWidgets('hover changes the link colour', (tester) async {
    await _pump(tester, PxDsProse(blocks: _blocks, onLinkTap: (_) {}));
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    final p = tester.renderObject<RenderParagraph>(_text('Read the terms of use and the privacy policy.'));
    final box = p.getBoxesForSelection(const TextSelection(baseOffset: 9, extentOffset: 14)).first.toRect();
    await mouse.moveTo(p.localToGlobal(box.center));
    await tester.pump();
    expect(_runs(tester)['terms of use']!.color, colors.colorTextLinkHover);
    expect(_runs(tester)['privacy policy']!.color, colors.colorTextLink);
  });

  testWidgets('links can be added and removed', (tester) async {
    final opened = <String>[];
    PxDsProse prose(List<String> links) => PxDsProse(onLinkTap: opened.add, blocks: [
          PxDsProseParagraph([for (final l in links) PxDsProseLink(l, target: l)]),
        ]);
    await _pump(tester, prose(['one']));
    await _pump(tester, prose(['one ', 'two']));
    await tester.tapOnText(find.textRange.ofSubstring('two'));
    await _pump(tester, prose(['three']));
    await tester.tapOnText(find.textRange.ofSubstring('three'));
    expect(opened, ['two', 'three']);
  });
}
