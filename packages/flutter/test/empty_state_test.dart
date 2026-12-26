import 'package:flutter/rendering.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

Future<void> _pump(WidgetTester tester, Widget child, {Size size = const Size(360, 800), double textScale = 1, bool bold = false}) async {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  tester.platformDispatcher.accessibilityFeaturesTestValue = FakeAccessibilityFeatures(boldText: bold);
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearAllTestValues);
  await tester.pumpWidget(themed(child));
}

PxDsEmptyState _error({PxDsEmptyStateSize size = PxDsEmptyStateSize.inline, VoidCallback? onRetry}) => PxDsEmptyState(
      variant: PxDsEmptyStateVariant.error,
      size: size,
      title: "We couldn't load your appointments",
      text: 'Check your connection, or try again in a few minutes.',
      action: PxDsButton(label: 'Try again', onPressed: onRetry ?? () {}),
      secondaryAction: PxDsButton(label: 'Go to the home page', variant: PxDsButtonVariant.ghost, onPressed: () {}),
    );

PxDsIconData _icon(WidgetTester tester) => tester.widget<PxDsIcon>(find.byType(PxDsIcon)).icon;
double _fontSize(WidgetTester tester, String text) => tester.widget<Text>(find.text(text)).style!.fontSize!;

void main() {
  const type = PxDsTypography.standard;

  testWidgets('the variant sets the icon, which can be replaced or hidden', (tester) async {
    for (final (variant, icon) in [
      (PxDsEmptyStateVariant.notFound, PxDsIcons.magnifyingGlass),
      (PxDsEmptyStateVariant.noResults, PxDsIcons.magnifyingGlass),
      (PxDsEmptyStateVariant.firstUse, PxDsIcons.info),
      (PxDsEmptyStateVariant.noPermission, PxDsIcons.eyeSlash),
      (PxDsEmptyStateVariant.error, PxDsIcons.warningCircle),
    ]) {
      await _pump(tester, PxDsEmptyState(variant: variant, title: 'a', action: const SizedBox()));
      expect(_icon(tester), icon, reason: variant.name);
    }
    await _pump(tester, const PxDsEmptyState(variant: PxDsEmptyStateVariant.firstUse, title: 'a', icon: PxDsIcon(PxDsIcons.user)));
    expect(_icon(tester), PxDsIcons.user);
    await _pump(tester, const PxDsEmptyState(variant: PxDsEmptyStateVariant.firstUse, title: 'a', showIcon: false));
    expect(find.byType(PxDsIcon), findsNothing);
  });

  testWidgets('an error with no action is a mistake', (tester) async {
    expect(() => PxDsEmptyState(variant: PxDsEmptyStateVariant.error, title: 'a'), throwsAssertionError);
  });

  testWidgets('sizes, colours and gaps', (tester) async {
    final c = PxDsTheme.extensions(PxDsBrand.px, Brightness.light).whereType<PxDsColors>().first;
    const title = "We couldn't load your appointments";
    const text = 'Check your connection, or try again in a few minutes.';
    await _pump(tester, _error());
    expect(_fontSize(tester, title), type.textTitleMd.fontSize);
    expect(tester.widget<Text>(find.text(text)).style!.color, c.colorTextMuted);
    double gap(Finder a, Finder b) => tester.getTopLeft(b).dy - tester.getBottomLeft(a).dy;
    expect(gap(find.byType(PxDsIcon), find.text(title)), PxDsTokens.space4);
    expect(gap(find.text(title), find.text(text)), PxDsTokens.space4);
    expect(gap(find.text(text), find.byType(PxDsButton).first), PxDsTokens.space8);
    await _pump(tester, _error(size: PxDsEmptyStateSize.page));
    expect(_fontSize(tester, title), type.textHeadingLg.fontSize);
  });

  testWidgets('page size is centred in the height it has, and scrolls when it does not fit', (tester) async {
    await _pump(tester, _error(size: PxDsEmptyStateSize.page));
    final top = tester.getTopLeft(find.byType(PxDsIcon)).dy;
    final bottom = 800 - tester.getBottomLeft(find.byType(PxDsButton).last).dy;
    expect(top, moreOrLessEquals(bottom, epsilon: 1));
    expect(top, greaterThan(100));

    var retried = false;
    await _pump(tester, _error(size: PxDsEmptyStateSize.page, onRetry: () => retried = true), size: const Size(320, 480), textScale: 2, bold: true);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.text('Try again'));
    await tester.tap(find.text('Try again'));
    expect(retried, isTrue);
  });

  testWidgets('both sizes work inside a scroll view', (tester) async {
    for (final size in PxDsEmptyStateSize.values) {
      await _pump(tester, SingleChildScrollView(child: _error(size: size)));
      expect(tester.takeException(), isNull, reason: size.name);
    }
  });

  testWidgets('is centred, and no wider than the reading measure at the reader\'s text size', (tester) async {
    for (final scale in [1.0, 2.0]) {
      await _pump(tester, PxDsEmptyState(variant: PxDsEmptyStateVariant.noResults, title: 'No results', text: 'word ' * 200), size: const Size(1600, 6000), textScale: scale);
      final rect = tester.getRect(find.text('word ' * 200));
      expect(rect.width, lessThanOrEqualTo(PxDsTokens.layoutMeasureText * scale));
      expect(rect.width, greaterThan(PxDsTokens.layoutMeasureText * scale * 0.9));
      expect(rect.center.dx, moreOrLessEquals(800, epsilon: 1));
    }
  });

  testWidgets('the title is a heading, announced when the state replaces content', (tester) async {
    final semantics = tester.ensureSemantics();
    const title = "We couldn't load your appointments";
    await _pump(tester, _error());
    expect(tester.getSemantics(find.text(title)), isSemantics(label: title, isHeader: true, isLiveRegion: true));
    expect(tester.getSemantics(find.textContaining('Check your')), isSemantics(isHeader: false, isLiveRegion: false));
    await _pump(tester, const PxDsEmptyState(variant: PxDsEmptyStateVariant.notFound, title: 'Page not found', announce: false));
    expect(tester.getSemantics(find.text('Page not found')), isSemantics(isHeader: true, isLiveRegion: false));
    semantics.dispose();
  });

  testWidgets('no text is under 16', (tester) async {
    await _pump(tester, _error());
    for (final p in tester.renderObjectList<RenderParagraph>(find.byType(RichText))) {
      expect(p.text.style!.fontSize, greaterThanOrEqualTo(16));
    }
  });
}
