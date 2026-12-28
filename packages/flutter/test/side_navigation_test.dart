import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

const _mark = Key('px-side-nav-mark');

List<PxDsDestination> _destinations([int count = 4]) => [
      PxDsDestination(key: const Key('dest-log'), label: 'Log', icon: PxDsIcons.bell, selectedIcon: PxDsIcons.bellFill),
      const PxDsDestination(key: Key('dest-history'), label: 'History', icon: PxDsIcons.gear),
      const PxDsDestination(key: Key('dest-body'), label: 'Body', icon: PxDsIcons.gear),
      const PxDsDestination(key: Key('dest-settings'), label: 'Settings', icon: PxDsIcons.gear),
      const PxDsDestination(key: Key('dest-more'), label: 'More', icon: PxDsIcons.gear),
    ].take(count).toList();

/// A rail whose selection the harness owns, as a consumer's screen would.
class _Harness extends StatefulWidget {
  const _Harness({this.count = 4, this.initial = 0, this.onSelected, this.contentFocusNode});

  final int count;
  final int initial;
  final ValueChanged<int>? onSelected;
  final FocusNode? contentFocusNode;

  @override
  State<_Harness> createState() => _HarnessState();
}

class _HarnessState extends State<_Harness> {
  late int _selected = widget.initial;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    return ColoredBox(
      color: ds.colors.colorSurfacePage,
      child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PxDsSideNavigation(
          label: 'Main',
          destinations: _destinations(widget.count),
          selectedIndex: _selected,
          contentFocusNode: widget.contentFocusNode,
          onSelected: (i) {
            setState(() => _selected = i);
            widget.onSelected?.call(i);
          },
        ),
        Expanded(
          child: Align(
            alignment: AlignmentDirectional.topStart,
            child: Focus(
              focusNode: widget.contentFocusNode,
              skipTraversal: true, // reached by code, as a heading would be, not by Tab
              child: Text('content $_selected', style: ds.type.textBodyMd.copyWith(color: ds.colors.colorTextDefault)),
            ),
          ),
        ),
      ]),
    );
  }
}

Widget _rail({
  int count = 4,
  int initial = 0,
  ValueChanged<int>? onSelected,
  FocusNode? contentFocusNode,
  TextDirection dir = TextDirection.ltr,
}) =>
    themed(
      Directionality(textDirection: dir, child: _Harness(count: count, initial: initial, onSelected: onSelected, contentFocusNode: contentFocusNode)),
    );

void main() {
  // The test font draws every letter one em wide; the real fonts give the real rail width.
  setUpAll(loadBundledFonts);

  testWidgets('shows every label, always, and no destination is icon-only', (tester) async {
    await tester.pumpWidget(_rail());
    for (final label in ['Log', 'History', 'Body', 'Settings']) {
      expect(find.text(label), findsOneWidget);
    }
  });

  testWidgets('labels are at least 16 pt', (tester) async {
    await tester.pumpWidget(_rail());
    for (final label in ['Log', 'History', 'Body', 'Settings']) {
      expect(tester.widget<Text>(find.text(label)).style?.fontSize, greaterThanOrEqualTo(16));
    }
  });

  testWidgets('the rail is 80 dp wide at default text size', (tester) async {
    await tester.pumpWidget(_rail());
    expect(tester.getSize(find.byType(PxDsSideNavigation)).width, 80);
  });

  testWidgets('tapping a destination reports its index and selects it', (tester) async {
    int? selected;
    await tester.pumpWidget(_rail(onSelected: (i) => selected = i));
    await tester.tap(find.text('Body'));
    await tester.pump();
    expect(selected, 2);
    expect(find.text('content 2'), findsOneWidget);
  });

  testWidgets('keyboard: Tab enters at the selected item; Up and Down move focus without selecting and wrap', (tester) async {
    int? selected;
    await tester.pumpWidget(_rail(initial: 1, onSelected: (i) => selected = i));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'PxDsSideNavigation item 1');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'PxDsSideNavigation item 2');
    expect(selected, isNull, reason: 'moving focus does not select');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown); // wraps to the first
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'PxDsSideNavigation item 0');
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowUp); // wraps to the last
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'PxDsSideNavigation item 3');
    await tester.sendKeyEvent(LogicalKeyboardKey.home);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'PxDsSideNavigation item 0');
    await tester.sendKeyEvent(LogicalKeyboardKey.end);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'PxDsSideNavigation item 3');
    expect(selected, isNull);
  });

  testWidgets('keyboard: Enter and Space select the focused item', (tester) async {
    final selected = <int>[];
    await tester.pumpWidget(_rail(onSelected: selected.add));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pump();
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.space);
    await tester.pump();
    expect(selected, [1, 2]);
  });

  testWidgets('only the selected item is a Tab stop', (tester) async {
    await tester.pumpWidget(themed(Row(children: [
      PxDsSideNavigation(label: 'Main', destinations: _destinations(), selectedIndex: 2, onSelected: (_) {}),
      TextButton(onPressed: () {}, child: const Text('after')),
    ])));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'PxDsSideNavigation item 2');
    await tester.sendKeyEvent(LogicalKeyboardKey.tab); // leaves the rail, not on to the next item
    await tester.pump();
    expect(FocusManager.instance.primaryFocus?.debugLabel, isNot(contains('PxDsSideNavigation item')));
  });

  testWidgets('after selecting, focus moves to contentFocusNode when given', (tester) async {
    final node = FocusNode(debugLabel: 'content heading');
    addTearDown(node.dispose);
    await tester.pumpWidget(_rail(contentFocusNode: node));
    await tester.tap(find.text('History'));
    await tester.pumpAndSettle();
    expect(node.hasPrimaryFocus, isTrue);
  });

  testWidgets('without contentFocusNode, focus stays on the item that was selected', (tester) async {
    await tester.pumpWidget(_rail());
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.arrowDown);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    await tester.pumpAndSettle();
    expect(FocusManager.instance.primaryFocus?.debugLabel, 'PxDsSideNavigation item 1');
  });

  testWidgets('the selected item has a bar at the start edge and a bold label; the others do not', (tester) async {
    await tester.pumpWidget(_rail(initial: 1));
    expect(find.byKey(_mark), findsOneWidget);
    final barBox = tester.getRect(find.byKey(_mark));
    final itemBox = tester.getRect(find.byKey(const Key('dest-history')));
    expect(barBox.width, 4);
    expect(barBox.left, itemBox.left, reason: 'the bar sits at the reading-start edge');
    expect(tester.widget<Text>(find.text('History')).style?.fontWeight, FontWeight.w700);
    expect(tester.widget<Text>(find.text('Log')).style?.fontWeight, isNot(FontWeight.w700));
  });

  testWidgets('right-to-left puts the bar on the right edge', (tester) async {
    await tester.pumpWidget(_rail(dir: TextDirection.rtl));
    final barBox = tester.getRect(find.byKey(_mark));
    final itemBox = tester.getRect(find.byKey(const Key('dest-log')));
    expect(barBox.right, itemBox.right);
  });

  testWidgets('the selected destination draws its filled icon when it has one', (tester) async {
    await tester.pumpWidget(_rail());
    expect(tester.widget<PxDsIcon>(find.descendant(of: find.byKey(const Key('dest-log')), matching: find.byType(PxDsIcon))).icon, PxDsIcons.bellFill);
    await tester.tap(find.text('History'));
    await tester.pump();
    expect(tester.widget<PxDsIcon>(find.descendant(of: find.byKey(const Key('dest-log')), matching: find.byType(PxDsIcon))).icon, PxDsIcons.bell);
  });

  testWidgets('semantics: a named navigation landmark; each item is one node with its label and selected state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(_rail());
    final landmark = tester.getSemantics(find.bySemanticsLabel('Main')).getSemanticsData();
    expect(landmark.role, SemanticsRole.navigation);
    final log = tester.getSemantics(find.byKey(const Key('dest-log')));
    expect(log, isSemantics(label: 'Log', isSelected: true, hasTapAction: true));
    expect(log.getSemanticsData().role, SemanticsRole.listItem);
    final history = tester.getSemantics(find.byKey(const Key('dest-history')));
    expect(history, isSemantics(label: 'History', isSelected: false, hasTapAction: true));
    handle.dispose();
  });

  testWidgets(
    'every destination is at least 48 dp tall and the full rail wide',
    (tester) async {
      await tester.pumpWidget(_rail());
      for (final key in ['log', 'history', 'body', 'settings']) {
        final size = tester.getSize(find.byKey(Key('dest-$key')));
        expect(size.height, greaterThanOrEqualTo(48));
        expect(
          size.width,
          72,
        ); // the 80 wide rail, less the margin around each entry
      }
    },
  );

  testWidgets('200% text: labels wrap, nothing overflows, targets keep their size', (tester) async {
    await tester.pumpWidget(MediaQuery(
      data: const MediaQueryData(textScaler: TextScaler.linear(2), size: Size(600, 800)),
      child: _rail(),
    ));
    expect(tester.takeException(), isNull);
    expect(tester.getSize(find.byType(PxDsSideNavigation)).width, greaterThanOrEqualTo(80));
    for (final key in ['log', 'history', 'body', 'settings']) {
      expect(tester.getSize(find.byKey(Key('dest-$key'))).height, greaterThanOrEqualTo(48));
    }
  });

  testWidgets('two to five destinations are allowed; fewer or more is a mistake', (tester) async {
    for (final count in [2, 3, 5]) {
      await tester.pumpWidget(_rail(count: count));
      expect(tester.takeException(), isNull);
    }
    for (final count in [1, 5 + 1]) {
      expect(
        () => PxDsSideNavigation(
          label: 'Main',
          destinations: [for (var i = 0; i < count; i++) PxDsDestination(label: 'D$i', icon: PxDsIcons.gear)],
          selectedIndex: 0,
          onSelected: (_) {},
        ),
        throwsAssertionError,
      );
    }
  });

  group('guidelines in all four themes', () {
    for (final brand in PxDsBrand.values) {
      for (final brightness in Brightness.values) {
        testWidgets('${brand.name} ${brightness.name}', (tester) async {
          final handle = tester.ensureSemantics();
          // The rail alone: the guidelines measure the widget, not the harness's page text.
          await tester.pumpWidget(themed(
            Row(children: [PxDsSideNavigation(label: 'Main', destinations: _destinations(), selectedIndex: 0, onSelected: (_) {})]),
            brand: brand,
            brightness: brightness,
          ));
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
          await expectLater(tester, meetsGuideline(textContrastGuideline));
          handle.dispose();
        });
      }
    }
  });
  testWidgets(
    'an action at its foot looks like a destination and is its own button',
    (tester) async {
      final handle = tester.ensureSemantics();
      var taps = 0;
      await tester.pumpWidget(
        themed(
          Align(
            alignment: Alignment.topLeft,
            child: PxDsSideNavigationAction(
              destination: const PxDsDestination(
                label: 'Settings',
                icon: PxDsIcons.gear,
              ),
              selected: true,
              onPressed: () => taps++,
            ),
          ),
        ),
      );
      final size = tester.getSize(find.byType(PxDsSideNavigationAction));
      expect(size.width, 80);
      expect(size.height, greaterThanOrEqualTo(48));
      await tester.tap(find.text('Settings'));
      await tester.sendKeyEvent(LogicalKeyboardKey.tab);
      await tester.sendKeyEvent(LogicalKeyboardKey.enter);
      expect(taps, 2);
      await tester.pump();
      expect(
        tester.getSemantics(find.text('Settings')),
        matchesSemantics(
          label: 'Settings',
          isSelected: true,
          hasSelectedState: true,
          isFocusable: true,
          isFocused: true,
          hasTapAction: true,
          hasFocusAction: true,
        ),
      );
      handle.dispose();
    },
  );

  testWidgets(
    'extended: the label is beside the icon, in a panel at least 200 wide',
    (tester) async {
      await tester.pumpWidget(
        themed(
          Align(
            alignment: Alignment.topLeft,
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                PxDsSideNavigation(
                  label: 'Main',
                  extended: true,
                  selectedIndex: 0,
                  onSelected: (_) {},
                  destinations: const [
                    PxDsDestination(label: 'Log', icon: PxDsIcons.bell),
                    PxDsDestination(label: 'History', icon: PxDsIcons.gear),
                  ],
                ),
                PxDsSideNavigationAction(
                  extended: true,
                  destination: const PxDsDestination(
                    label: 'Settings',
                    icon: PxDsIcons.gear,
                  ),
                  onPressed: () {},
                ),
              ],
            ),
          ),
        ),
      );
      expect(tester.getSize(find.byType(PxDsSideNavigation)).width, 200);
      expect(tester.getSize(find.byType(PxDsSideNavigationAction)).width, 200);
      for (final label in ['Log', 'Settings']) {
        final text = tester.getRect(find.text(label));
        final icon = tester.getRect(
          find.byType(PxDsIcon).at(label == 'Log' ? 0 : 2),
        );
        expect(text.left, greaterThan(icon.right), reason: label);
        expect(
          (text.center.dy - icon.center.dy).abs(),
          lessThan(1),
          reason: label,
        );
      }
      expect(tester.takeException(), isNull);
    },
  );

  testWidgets(
    'on the end side the icon and the label sit at the right, and so does the mark',
    (tester) async {
      await tester.pumpWidget(
        themed(
          Align(
            alignment: Alignment.topLeft,
            child: PxDsSideNavigation(
              label: 'Main',
              extended: true,
              side: PxDsSide.end,
              selectedIndex: 0,
              onSelected: (_) {},
              destinations: const [
                PxDsDestination(label: 'Log', icon: PxDsIcons.bell),
                PxDsDestination(label: 'History', icon: PxDsIcons.gear),
              ],
            ),
          ),
        ),
      );
      final panel = tester.getRect(find.byType(PxDsSideNavigation));
      final icon = tester.getRect(find.byType(PxDsIcon).first);
      expect(icon.left, greaterThan(tester.getRect(find.text('Log')).right));
      expect(panel.right - icon.right, lessThan(32));
      expect(
        tester.getRect(find.byKey(const Key('px-side-nav-mark'))).right,
        greaterThan(icon.right),
      );
    },
  );

  testWidgets(
    'the selected item is filled with the primary colour, its icon and label on it',
    (tester) async {
      await tester.pumpWidget(
        themed(
          Align(
            alignment: Alignment.topLeft,
            child: PxDsSideNavigation(
              label: 'Main',
              selectedIndex: 0,
              onSelected: (_) {},
              destinations: const [
                PxDsDestination(label: 'Log', icon: PxDsIcons.bell),
                PxDsDestination(label: 'History', icon: PxDsIcons.gear),
              ],
            ),
          ),
        ),
      );
      final colors = Theme.of(tester.element(find.text('Log')))
          .extension<PxDsColors>()!;
      Color? fill(String label) {
        final box = tester
            .widgetList<Container>(
              find.ancestor(
                of: find.text(label),
                matching: find.byType(Container),
              ),
            )
            .first;
        return (box.decoration! as BoxDecoration).color;
      }

      expect(fill('Log'), colors.colorActionPrimaryBg);
      expect(fill('History'), isNull);
      expect(
        tester.widget<Text>(find.text('Log')).style!.color,
        colors.colorActionPrimaryFg,
      );
      expect(
        tester.widget<PxDsIcon>(find.byType(PxDsIcon).first).color,
        colors.colorActionPrimaryFg,
      );
    },
  );

  testWidgets(
    'it paints no background of its own, so it matches the drawer it sits in',
    (tester) async {
      await tester.pumpWidget(_rail());
      final painted = find.descendant(
        of: find.byType(PxDsSideNavigation),
        matching: find.byType(ColoredBox),
      );
      expect(painted, findsNothing);
    },
  );
}
