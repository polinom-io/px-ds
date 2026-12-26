import 'dart:ui' show PointerDeviceKind;

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

const _excerpt = 'Why the price follows the shape of the work, and what that means for the first month of a project, the second one and all the months that come after it.';

PxDsArticleCard _full(VoidCallback onTap, {PxDsTone? tone}) => PxDsArticleCard(
      title: 'Pricing by degree',
      dateLabel: '25 Dec 2026',
      meta: '4 min read',
      excerpt: _excerpt,
      image: const ColoredBox(key: Key('image'), color: Color(0xFF888888)),
      tone: tone,
      onTap: onTap,
    );

Future<void> _pump(WidgetTester tester, Widget child, {double width = 360, double textScale = 1, bool bold = false}) async {
  tester.view.physicalSize = Size(width, 1600);
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(boldText: bold);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(themed(SingleChildScrollView(child: child)));
}

RenderParagraph _paragraph(WidgetTester tester, String text) => tester.renderObject(find.descendant(of: find.text(text), matching: find.byType(RichText)));

Color _border(WidgetTester tester) {
  final box = tester.widget<DecoratedBox>(find.byKey(const Key('px-article-card'))).decoration as BoxDecoration;
  return (box.border! as Border).bottom.color;
}

void main() {
  final colors = PxDsTheme.extensions(PxDsBrand.px, Brightness.light).whereType<PxDsColors>().first;

  testWidgets('one button, read as title, date, meta, excerpt', (tester) async {
    final semantics = tester.ensureSemantics();
    await _pump(tester, _full(() {}));
    expect(
      tester.getSemantics(find.byType(PxDsArticleCard)),
      isSemantics(label: 'Pricing by degree, 25 Dec 2026, 4 min read, $_excerpt', isButton: true, isEnabled: true, hasEnabledState: true, isFocusable: true, hasTapAction: true, hasFocusAction: true),
    );
    await _pump(tester, PxDsArticleCard(title: 'Pricing', meta: 'News', onTap: () {}));
    expect(tester.getSemantics(find.byType(PxDsArticleCard)).label, 'Pricing, News');
    expect(find.textContaining('·'), findsNothing);
    semantics.dispose();
  });

  testWidgets('opens with a tap anywhere and with Enter', (tester) async {
    var opened = 0;
    await _pump(tester, _full(() => opened++));
    await tester.tapAt(tester.getCenter(find.byKey(const Key('image'))));
    await tester.tapAt(tester.getBottomRight(find.byType(PxDsArticleCard)) - const Offset(6, 12));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(opened, 3);
  });

  testWidgets('hover and press strengthen the border, and nothing moves', (tester) async {
    await _pump(tester, _full(() {}));
    final rest = tester.getRect(find.text('Pricing by degree'));
    expect(_border(tester), colors.colorBorderSubtle);
    final press = await tester.startGesture(tester.getCenter(find.text('Pricing by degree')));
    await tester.pump(const Duration(milliseconds: 200));
    expect(_border(tester), colors.colorBorderStrong);
    expect(tester.getRect(find.text('Pricing by degree')), rest);
    await press.up();
    await tester.pump();
    expect(_border(tester), colors.colorBorderSubtle);

    // Hover shows only while the last input was not a touch.
    FocusManager.instance.highlightStrategy = FocusHighlightStrategy.alwaysTraditional;
    addTearDown(() => FocusManager.instance.highlightStrategy = FocusHighlightStrategy.automatic);
    final mouse = await tester.createGesture(kind: PointerDeviceKind.mouse);
    await mouse.addPointer(location: Offset.zero);
    addTearDown(mouse.removePointer);
    await mouse.moveTo(rest.center);
    await tester.pump();
    expect(_border(tester), colors.colorBorderStrong);
  });

  testWidgets('the focus ring surrounds the whole card', (tester) async {
    await _pump(tester, _full(() {}));
    final ring = find.byKey(const Key('px-focus-ring'));
    expect(ring, findsNothing);
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(tester.getRect(ring), tester.getRect(find.byType(PxDsArticleCard)).inflate(PxDsTokens.borderWidthFocus));
  });

  testWidgets('the image is 16:9 and the excerpt stops at three lines', (tester) async {
    await _pump(tester, _full(() {}));
    final image = tester.getSize(find.byKey(const Key('image')));
    expect(image.width / image.height, moreOrLessEquals(16 / 9, epsilon: 0.01));
    final excerpt = _paragraph(tester, _excerpt);
    expect(excerpt.maxLines, 3);
    expect(excerpt.didExceedMaxLines, isTrue);
  });

  testWidgets('the tone is an edge at the top, and none by default', (tester) async {
    await _pump(tester, _full(() {}, tone: PxDsTone.secondary));
    final edge = find.byKey(const Key('px-article-card-tone'));
    expect(tester.widget<ColoredBox>(edge).color, colors.colorAccentSecondary);
    expect(tester.getTopLeft(edge).dy, tester.getTopLeft(find.byType(PxDsArticleCard)).dy);
    await _pump(tester, _full(() {}));
    expect(edge, findsNothing);
  });

  testWidgets('date and meta share a row when they fit, and wrap whole when they do not', (tester) async {
    double top(String text) => tester.getTopLeft(find.textContaining(text)).dy;
    await _pump(tester, _full(() {}), width: 700);
    expect(top('4 min read'), top('25 Dec 2026'));
    await _pump(tester, _full(() {}), width: 360, textScale: 2);
    expect(top('4 min read'), greaterThan(top('25 Dec 2026')));
  });

  testWidgets('nothing overflows at 320 wide, 200% and bold, and no text is under 16', (tester) async {
    await _pump(
      tester,
      PxDsArticleCard(title: 'Otorrinolaringología ${'x' * 60}', dateLabel: '25 de diciembre de 2026', meta: 'Lectura de unos cuatro minutos', excerpt: _excerpt, onTap: () {}),
      width: 320,
      textScale: 2,
      bold: true,
    );
    expect(tester.takeException(), isNull);
    for (final p in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
      expect(p.text.style!.fontSize, greaterThanOrEqualTo(16));
      expect(p.localToGlobal(Offset(p.size.width, 0)).dx, lessThanOrEqualTo(320 - 16 - PxDsTokens.space6));
    }
  });

  testWidgets('fills the height a grid gives it', (tester) async {
    await _pump(tester, SizedBox(height: 700, child: _full(() {})));
    expect(tester.getSize(find.byKey(const Key('px-article-card'))).height, 700);
    expect(tester.takeException(), isNull);
  });
}
