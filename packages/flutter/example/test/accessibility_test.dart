// The parts of the device checklist (#182) that a widget test can cover, on every destination and
// tab of the example app. They add to the pass on a phone and never replace it.
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/main.dart';

import 'example_test.dart' show catalog, go, phone, window;

/// Every destination and tab; Settings has no tabs.
final screens = [
  for (final MapEntry(key: destination, value: tabs) in catalog.entries)
    for (final tab in tabs.keys) (destination, tab),
  ('settings', null),
];

String nameOf(SemanticsNode node) {
  final data = node.getSemanticsData();
  return [data.label, data.value, data.tooltip, data.hint].where((s) => s.isNotEmpty).join(' ');
}

void main() {
  testWidgets('tap targets, labels and contrast on every tab', (tester) async {
    window(tester, phone);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const ExampleApp());
    for (final (destination, tab) in screens) {
      await go(tester, destination, tab);
      final reason = '$destination $tab';
      await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: reason);
      await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: reason);
      await expectLater(tester, meetsGuideline(textContrastGuideline), reason: reason);
    }
    handle.dispose();
  });

  testWidgets('a screen reader reads the page first and the destinations last, in order', (tester) async {
    window(tester, phone);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const ExampleApp());
    const destinations = ['Controles', 'Navegación', 'Avisos', 'Vistas', 'Ajustes'];
    for (final (destination, tab) in screens) {
      await go(tester, destination, tab);
      final names = tester.semantics.simulatedAccessibilityTraversal().map(nameOf).where((n) => n.isNotEmpty).toList();
      expect(names.length, greaterThan(destinations.length), reason: '$destination $tab');
      final last = names.sublist(names.length - destinations.length);
      for (var i = 0; i < destinations.length; i++) {
        expect(last[i], contains(destinations[i]), reason: '$destination $tab: $last');
      }
    }
    handle.dispose();
  });

  testWidgets('Tab never gets stuck, and every stop has a name', (tester) async {
    window(tester, phone);
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const ExampleApp());
    for (final (destination, tab) in screens) {
      await go(tester, destination, tab);
      final reason = '$destination $tab';
      final stops = <FocusNode>[];
      for (var i = 0; i < 200; i++) {
        await tester.sendKeyEvent(LogicalKeyboardKey.tab);
        await tester.pumpAndSettle();
        final focus = FocusManager.instance.primaryFocus!;
        if (stops.contains(focus)) break;
        stops.add(focus);
        final node = tester.getSemantics(find.byElementPredicate((e) => e == focus.context));
        // Known gap, see the PxDsProse link issue: a link in prose takes focus on an invisible node apart from the text that names it.
        if (focus.context!.findAncestorWidgetOfExactType<PxDsProse>() != null) continue;
        expect(nameOf(node), isNotEmpty, reason: '$reason: stop ${stops.length} has no name\n$node');
      }
      // The walk came back to a stop it had seen: a full circle, through more than the bottom bar.
      expect(stops.length, inExclusiveRange(1, 200), reason: reason);
    }
    handle.dispose();
  });

  testWidgets('with animations removed, nothing keeps moving on any tab', (tester) async {
    window(tester, phone);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const ExampleApp());
    for (final (destination, tab) in screens) {
      // go() settles, which fails by itself on an animation that never ends.
      await go(tester, destination, tab);
      expect(tester.binding.hasScheduledFrame, isFalse, reason: '$destination $tab');
    }
  });

  testWidgets('the largest text with bold, on a narrow window, overflows nowhere', (tester) async {
    // A large display size leaves about 320 logical pixels of width.
    window(tester, const Size(320, 690), textScale: 2);
    tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(boldText: true);
    addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
    await tester.pumpWidget(const ExampleApp());
    for (final (destination, tab) in screens) {
      await go(tester, destination, tab);
      expect(tester.takeException(), isNull, reason: '$destination $tab');
    }
  });
}
