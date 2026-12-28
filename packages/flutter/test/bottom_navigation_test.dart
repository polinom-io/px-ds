import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

const _mark = Key('px-bottom-nav-mark');
const _keys = ['log', 'history', 'body', 'settings'];

List<PxDsDestination> _destinations([int count = 4]) => const [
      PxDsDestination(key: Key('dest-log'), label: 'Log', icon: PxDsIcons.bell, selectedIcon: PxDsIcons.bellFill),
      PxDsDestination(key: Key('dest-history'), label: 'History', icon: PxDsIcons.gear),
      PxDsDestination(key: Key('dest-body'), label: 'Body', icon: PxDsIcons.gear),
      PxDsDestination(key: Key('dest-settings'), label: 'Settings', icon: PxDsIcons.gear),
      PxDsDestination(key: Key('dest-more'), label: 'More', icon: PxDsIcons.gear),
    ].take(count).toList();

/// A screen with the bar at the bottom, whose selection the harness owns.
class _Screen extends StatefulWidget {
  const _Screen({this.destinations, this.initial = 0, this.onSelected, this.contentFocusNode});

  final List<PxDsDestination>? destinations;
  final int initial;
  final ValueChanged<int>? onSelected;
  final FocusNode? contentFocusNode;

  @override
  State<_Screen> createState() => _ScreenState();
}

class _ScreenState extends State<_Screen> {
  late int _selected = widget.initial;

  @override
  Widget build(BuildContext context) => Scaffold(
        body: Focus(focusNode: widget.contentFocusNode, skipTraversal: true, child: const SizedBox.expand()),
        bottomNavigationBar: PxDsBottomNavigation(
          label: 'Main',
          destinations: widget.destinations ?? _destinations(),
          selectedIndex: _selected,
          contentFocusNode: widget.contentFocusNode,
          onSelected: (i) {
            setState(() => _selected = i);
            widget.onSelected?.call(i);
          },
        ),
      );
}

Future<void> _pump(
  WidgetTester tester,
  Widget screen, {
  double width = 360,
  double height = 800,
  double textScale = 1,
  TextDirection dir = TextDirection.ltr,
  PxDsBrand brand = PxDsBrand.px,
  Brightness brightness = Brightness.light,
  EdgeInsets safeArea = EdgeInsets.zero,
  bool reduceMotion = false,
}) async {
  tester.view.physicalSize = Size(width, height);
  tester.view.devicePixelRatio = 1;
  addTearDown(tester.view.reset);
  await tester.pumpWidget(MaterialApp(
    theme: ThemeData(brightness: brightness, extensions: PxDsTheme.extensions(brand, brightness)),
    builder: (context, child) => MediaQuery(
      data: MediaQuery.of(context).copyWith(textScaler: TextScaler.linear(textScale), padding: safeArea, disableAnimations: reduceMotion),
      child: Directionality(textDirection: dir, child: child!),
    ),
    home: screen,
  ));
}

Rect _item(WidgetTester tester, String key) => tester.getRect(find.byKey(Key('dest-$key')));

String? _focused() => FocusManager.instance.primaryFocus?.debugLabel;

void main() {
  // The test font draws every letter one em wide; the real fonts give the real label widths.
  setUpAll(loadBundledFonts);

  testWidgets('four destinations sit in one row of equal widths, each with a visible label', (tester) async {
    await _pump(tester, const _Screen());
    for (final label in ['Log', 'History', 'Body', 'Settings']) {
      expect(find.text(label), findsOneWidget);
    }
    for (final key in _keys) {
      expect(_item(tester, key).width, 90);
      expect(_item(tester, key).top, _item(tester, 'log').top);
      expect(_item(tester, key).height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('labels are at least 16 pt', (tester) async {
    await _pump(tester, const _Screen());
    for (final label in ['Log', 'History', 'Body', 'Settings']) {
      expect(tester.widget<Text>(find.text(label)).style?.fontSize, greaterThanOrEqualTo(16));
    }
  });

  testWidgets('tapping a destination reports its index and moves the mark', (tester) async {
    int? selected;
    await _pump(tester, _Screen(onSelected: (i) => selected = i));
    await tester.tap(find.text('Body'));
    await tester.pump();
    expect(selected, 2);
    expect(tester.getRect(find.byKey(_mark)).center.dx, _item(tester, 'body').center.dx);
  });

  testWidgets('the selected item has a bar at its top, a bold label and its filled icon', (tester) async {
    await _pump(tester, const _Screen());
    expect(find.byKey(_mark), findsOneWidget);
    final bar = tester.getRect(find.byKey(_mark));
    expect(bar.height, 4);
    expect(bar.top, _item(tester, 'log').top);
    expect(tester.widget<Text>(find.text('Log')).style?.fontWeight, FontWeight.w700);
    expect(tester.widget<Text>(find.text('History')).style?.fontWeight, isNot(FontWeight.w700));
    expect(tester.widget<PxDsIcon>(find.descendant(of: find.byKey(const Key('dest-log')), matching: find.byType(PxDsIcon))).icon, PxDsIcons.bellFill);
  });

  testWidgets('keyboard: one Tab stop; Left and Right move and wrap, Home and End jump, Enter selects', (tester) async {
    final selected = <int>[];
    await _pump(tester, _Screen(initial: 1, onSelected: selected.add));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(_focused(), 'PxDsBottomNavigation item 1');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.pump();
    expect(_focused(), 'PxDsBottomNavigation item 2');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight); // wraps to the first
    await tester.pump();
    expect(_focused(), 'PxDsBottomNavigation item 0');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft); // wraps to the last
    await tester.pump();
    expect(_focused(), 'PxDsBottomNavigation item 3');
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(_focused(), 'PxDsBottomNavigation item 0');
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(_focused(), 'PxDsBottomNavigation item 3');
    expect(selected, isEmpty, reason: 'moving focus does not select');
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(selected, [3]);
  });

  testWidgets('right-to-left mirrors the order and the arrow keys', (tester) async {
    await _pump(tester, const _Screen(), dir: TextDirection.rtl);
    expect(_item(tester, 'log').left, greaterThan(_item(tester, 'history').left));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.pump();
    expect(_focused(), 'PxDsBottomNavigation item 1');
  });

  testWidgets('after selecting, focus moves to contentFocusNode when given', (tester) async {
    final node = FocusNode(debugLabel: 'content heading');
    addTearDown(node.dispose);
    await _pump(tester, _Screen(contentFocusNode: node));
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(node.hasPrimaryFocus, isTrue);
  });

  testWidgets('semantics: a named navigation landmark; each item is one node with its label and selected state', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(tester, const _Screen());
    expect(tester.getSemantics(find.bySemanticsLabel('Main')).getSemanticsData().role, SemanticsRole.navigation);
    final log = tester.getSemantics(find.byKey(const Key('dest-log')));
    expect(log, isSemantics(label: 'Log', isSelected: true, hasTapAction: true));
    expect(log.getSemanticsData().role, SemanticsRole.listItem);
    expect(tester.getSemantics(find.byKey(const Key('dest-history'))), isSemantics(label: 'History', isSelected: false));
    handle.dispose();
  });

  testWidgets('a badge sits at the top end of the icon and its label is read with the destination', (tester) async {
    final handle = tester.ensureSemantics();
    await _pump(
      tester,
      const _Screen(destinations: [
        PxDsDestination(key: Key('dest-log'), label: 'Log', icon: PxDsIcons.bell),
        PxDsDestination(
          key: Key('dest-history'),
          label: 'History',
          icon: PxDsIcons.gear,
          badge: SizedBox(key: Key('badge'), width: 8, height: 8),
          badgeLabel: '2 new',
        ),
        PxDsDestination(key: Key('dest-body'), label: 'Body', icon: PxDsIcons.gear),
      ]),
    );
    final icon = tester.getRect(find.descendant(of: find.byKey(const Key('dest-history')), matching: find.byType(PxDsIcon)));
    final badge = tester.getRect(find.byKey(const Key('badge')));
    expect(badge.center.dx, greaterThan(icon.center.dx));
    expect(badge.center.dy, lessThan(icon.center.dy));
    expect(tester.getSemantics(find.byKey(const Key('dest-history'))), isSemantics(label: 'History, 2 new'));
    handle.dispose();
  });

  test('a badge and its label go together', () {
    expect(() => PxDsDestination(label: 'Log', icon: PxDsIcons.gear, badge: const SizedBox()), throwsAssertionError);
    expect(() => PxDsDestination(label: 'Log', icon: PxDsIcons.gear, badgeLabel: '2 new'), throwsAssertionError);
  });

  testWidgets('200% text: the bar takes a second row; no word is broken and nothing overflows', (tester) async {
    await _pump(tester, const _Screen(), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(_item(tester, 'history').top, _item(tester, 'log').top);
    expect(_item(tester, 'body').top, greaterThan(_item(tester, 'log').top));
    for (final key in _keys) {
      expect(_item(tester, key).width, 180);
    }
    final oneLine = tester.getSize(find.text('Log')).height;
    for (final label in ['History', 'Body', 'Settings']) {
      expect(tester.getSize(find.text(label)).height, oneLine, reason: '$label stays on one line');
    }
  });

  group('when the rows would take more than a third of the height', () {
    Future<void> pump(WidgetTester tester, {int initial = 0}) async {
      await _pump(tester, _Screen(destinations: _destinations(5), initial: initial), width: 320, height: 690, textScale: 2);
      await tester.pumpAndSettle();
    }

    bool onScreen(WidgetTester tester, String key) => _item(tester, key).left >= 0 && _item(tester, key).right <= 320;

    testWidgets('one row scrolls sideways, with the labels whole', (tester) async {
      await pump(tester);
      expect(tester.takeException(), isNull);
      expect(_item(tester, 'more').top, _item(tester, 'log').top);
      expect(tester.getSize(find.byType(PxDsBottomNavigation)).height, lessThanOrEqualTo(690 / 3));
      expect(tester.getSize(find.text('Settings')).height, tester.getSize(find.text('Log')).height);
      expect(onScreen(tester, 'more'), isFalse);
      await tester.drag(find.byKey(const Key('dest-log')), const Offset(-2000, 0));
      await tester.pumpAndSettle();
      expect(onScreen(tester, 'more'), isTrue);
    });

    testWidgets('the selected destination starts on screen', (tester) async {
      await pump(tester, initial: 4);
      expect(onScreen(tester, 'more'), isTrue);
    });

    testWidgets('the keyboard brings the focused destination on screen', (tester) async {
      await pump(tester);
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.end);
      await tester.pumpAndSettle();
      expect(onScreen(tester, 'more'), isTrue);
    });
  });

  testWidgets('the bar stays above the system area at the bottom of the screen', (tester) async {
    await _pump(tester, const _Screen(), safeArea: const EdgeInsets.only(bottom: 34));
    expect(_item(tester, 'log').bottom, 800 - 34);
    expect(tester.getRect(find.byType(PxDsBottomNavigation)).bottom, 800, reason: 'its background reaches the edge');
  });

  testWidgets('reduced motion: no press ripple', (tester) async {
    await _pump(tester, const _Screen(), reduceMotion: true);
    final ink = tester.widget<InkWell>(find.descendant(of: find.byKey(const Key('dest-log')), matching: find.byType(InkWell)));
    expect(ink.splashFactory, NoSplash.splashFactory);
  });

  test('two to five destinations are allowed; fewer or more is a mistake', () {
    for (final count in [1, 6]) {
      expect(
        () => PxDsBottomNavigation(
          label: 'Main',
          destinations: [for (var i = 0; i < count; i++) PxDsDestination(label: 'D$i', icon: PxDsIcons.gear)],
          selectedIndex: 0,
          onSelected: (_) {},
        ),
        throwsAssertionError,
      );
    }
  });

  testWidgets('two destinations: two equal halves, still navigation, keys wrap between them', (tester) async {
    final handle = tester.ensureSemantics();
    int? selected;
    await _pump(tester, _Screen(destinations: _destinations(2), onSelected: (i) => selected = i));
    expect(tester.takeException(), isNull);
    expect(_item(tester, 'log').width, 180);
    expect(_item(tester, 'history').width, 180);
    expect(_item(tester, 'history').top, _item(tester, 'log').top);
    expect(tester.getRect(find.byKey(_mark)).center.dx, _item(tester, 'log').center.dx);
    expect(tester.getSemantics(find.bySemanticsLabel('Main')).getSemanticsData().role, SemanticsRole.navigation);
    expect(tester.getSemantics(find.byKey(const Key('dest-history'))), isSemantics(label: 'History', isSelected: false, hasTapAction: true));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowRight); // wraps back to the first
    await tester.pump();
    expect(_focused(), 'PxDsBottomNavigation item 0');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowLeft);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    expect(selected, 1);
    handle.dispose();
  });

  testWidgets('two destinations at 200% text stay in one row', (tester) async {
    await _pump(tester, _Screen(destinations: _destinations(2)), textScale: 2);
    expect(tester.takeException(), isNull);
    expect(_item(tester, 'history').top, _item(tester, 'log').top);
  });

  group('guidelines in all four themes', () {
    for (final brand in PxDsBrand.values) {
      for (final brightness in Brightness.values) {
        for (final count in [2, 4]) {
          testWidgets('${brand.name} ${brightness.name}, $count destinations', (tester) async {
            final handle = tester.ensureSemantics();
            await _pump(tester, _Screen(destinations: _destinations(count)), brand: brand, brightness: brightness);
            await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
            await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
            await expectLater(tester, meetsGuideline(textContrastGuideline));
            handle.dispose();
          });
        }
      }
    }
  });
  testWidgets('the selected item is filled with the primary colour, its icon and label on it', (tester) async {
    await tester.pumpWidget(themed(Align(
      alignment: Alignment.topLeft,
      child: PxDsBottomNavigation(label: 'Main', selectedIndex: 0, onSelected: (_) {}, destinations: const [
        PxDsDestination(label: 'Log', icon: PxDsIcons.bell),
        PxDsDestination(label: 'History', icon: PxDsIcons.gear),
      ]),
    )));
    final colors = Theme.of(tester.element(find.text('Log'))).extension<PxDsColors>()!;
    Color? fill(String label) {
      final box = tester.widgetList<Container>(find.ancestor(of: find.text(label), matching: find.byType(Container))).first;
      return (box.decoration! as BoxDecoration).color;
    }

    expect(fill('Log'), colors.colorActionPrimaryBg);
    expect(fill('History'), isNull);
    expect(tester.widget<Text>(find.text('Log')).style!.color, colors.colorActionPrimaryFg);
    expect(tester.widget<PxDsIcon>(find.byType(PxDsIcon).first).color, colors.colorActionPrimaryFg);
  });

}
