import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

void main() {
  String? result;

  Future<void> open(WidgetTester tester, {bool reducedMotion = false, double textScale = 1, bool settle = true}) async {
    result = 'not closed';
    await tester.pumpWidget(themed(Builder(
      builder: (context) => MediaQuery(
        data: MediaQuery.of(context).copyWith(disableAnimations: reducedMotion, textScaler: TextScaler.linear(textScale)),
        child: Builder(
          builder: (context) => PxDsButton(
            label: 'Menu',
            onPressed: () async {
              result = await showPxDsDrawer<String>(
                context: context,
                title: 'Main menu',
                child: Builder(builder: (context) => PxDsButton(label: 'Settings', onPressed: () => Navigator.pop(context, 'settings'))),
              );
            },
          ),
        ),
      ),
    )));
    await tester.tap(find.text('Menu'));
    if (settle) await tester.pumpAndSettle();
  }

  testWidgets('sits at the reading start, at most 320 wide, and returns what it was closed with', (tester) async {
    await open(tester);
    final panel = tester.getRect(find.byType(PxDsDrawer));
    expect(panel.left, 0);
    expect(panel.width, 320);
    expect(panel.height, 600);
    await tester.tap(find.text('Settings'));
    await tester.pumpAndSettle();
    expect(result, 'settings');
    expect(find.byType(PxDsDrawer), findsNothing);
  });

  testWidgets('leaves 56 of scrim on a narrow window', (tester) async {
    tester.view.physicalSize = const Size(300, 600);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester);
    expect(tester.getRect(find.byType(PxDsDrawer)).width, 244);
  });

  testWidgets('the close button, Esc, the backdrop and the back gesture dismiss it', (tester) async {
    final ways = <Future<void> Function()>[
      () => tester.tap(find.byTooltip('Close')),
      () => tester.sendKeyEvent(LogicalKeyboardKey.escape),
      () => tester.tapAt(const Offset(780, 300)),
      () => tester.binding.handlePopRoute(),
    ];
    for (final dismiss in ways) {
      await open(tester);
      await dismiss();
      await tester.pumpAndSettle();
      expect(find.byType(PxDsDrawer), findsNothing);
      expect(result, isNull);
    }
  });

  testWidgets('names the route, marks the title as a heading and draws the scrim', (tester) async {
    final handle = tester.ensureSemantics();
    await open(tester);
    expect(tester.getSemantics(find.text('Main menu')), isSemantics(isHeader: true));
    expect(
      find.byWidgetPredicate((w) => w is Semantics && w.properties.scopesRoute == true && w.properties.namesRoute == true && w.properties.label == 'Main menu'),
      findsOneWidget,
    );
    expect(tester.widget<ModalBarrier>(find.byType(ModalBarrier).last).color, PxDsColors.pxLight.colorScrim);
    handle.dispose();
  });

  testWidgets('slides in from the start', (tester) async {
    await open(tester, settle: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.getRect(find.byType(PxDsDrawer)).left, lessThan(0));
    await tester.pumpAndSettle();
  });

  testWidgets('with reduced motion it fades and does not move', (tester) async {
    await open(tester, reducedMotion: true, settle: false);
    await tester.pump();
    await tester.pump(const Duration(milliseconds: 40));
    expect(tester.getRect(find.byType(PxDsDrawer)).left, 0);
    await tester.pumpAndSettle();
  });

  testWidgets('the body scrolls at 200% text on a small window', (tester) async {
    tester.view.physicalSize = const Size(360, 240);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await open(tester, textScale: 2);
    expect(find.descendant(of: find.byType(PxDsDrawer), matching: find.byType(SingleChildScrollView)), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('focus moves into the panel and returns to what opened it', (tester) async {
    final opener = FocusNode();
    addTearDown(opener.dispose);
    await tester.pumpWidget(themed(Builder(
      builder: (context) => TextButton(
        focusNode: opener,
        onPressed: () => showPxDsDrawer<void>(context: context, title: 'Main menu', child: const Text('Items')),
        child: const Text('Menu'),
      ),
    )));
    opener.requestFocus();
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(opener.hasFocus, isFalse);
    await tester.sendKeyEvent(LogicalKeyboardKey.escape);
    await tester.pumpAndSettle();
    expect(opener.hasFocus, isTrue);
  });
  group('footer', () {
    Future<void> pump(WidgetTester tester, {double textScale = 1}) async {
      await tester.pumpWidget(themed(MediaQuery(
        data: MediaQueryData(size: const Size(800, 600), textScaler: TextScaler.linear(textScale)),
        child: const Align(
          alignment: Alignment.centerLeft,
          child: PxDsDrawer(
            title: 'Main menu',
            footer: PxDsAppVersion(label: 'Version 1.2.3'),
            child: SizedBox(height: 200, child: Text('Places')),
          ),
        ),
      )));
    }

    testWidgets('sits at the bottom of the panel when everything fits', (tester) async {
      await pump(tester);
      expect(tester.getRect(find.byType(PxDsAppVersion)).bottom, tester.getRect(find.byType(PxDsDrawer)).bottom - PxDsTokens.space2);
    });

    testWidgets('scrolls with the menu when it does not fit', (tester) async {
      tester.view.physicalSize = const Size(800, 260);
      tester.view.devicePixelRatio = 1;
      addTearDown(tester.view.reset);
      await pump(tester, textScale: 2);
      expect(tester.takeException(), isNull);
      await tester.ensureVisible(find.text('Version 1.2.3'));
      await tester.pumpAndSettle();
      expect(tester.getRect(find.text('Version 1.2.3')).bottom, lessThanOrEqualTo(260));
    });
  });

  testWidgets('on the end side it sits at the right', (tester) async {
    await tester.pumpWidget(themed(Builder(
      builder: (context) => PxDsButton(label: 'Menu', onPressed: () => showPxDsDrawer<void>(context: context, title: 'Main menu', side: PxDsSide.end, child: const Text('Places'))),
    )));
    await tester.tap(find.text('Menu'));
    await tester.pumpAndSettle();
    expect(tester.getRect(find.byType(PxDsDrawer)).right, 800);
    expect(tester.getRect(find.byType(PxDsDrawer)).width, 320);
  });

}
