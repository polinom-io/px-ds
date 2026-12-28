// The parts of the device checklist (#182) that a widget test can cover, on every destination and
// tab of the example app. They add to the pass on a phone and never replace it.
import 'package:flutter/semantics.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/l10n/app_localizations.dart';
import 'package:px_ds_example/main.dart';

import '../../test/support.dart' show loadBundledFonts;
import 'example_test.dart' show catalog, go, phone, tap, window;

/// Every destination and tab; Settings has no tabs.
final screens = [
  for (final MapEntry(key: destination, value: tabs) in catalog.entries)
    for (final tab in tabs.keys) (destination, tab),
  ('settings', null),
];

const locales = [Locale('es', 'CL'), Locale('en', 'US')];

/// Starts the app, which opens in Spanish, and changes it to [locale] from Settings.
Future<void> start(WidgetTester tester, Locale locale) async {
  await tester.pumpWidget(const ExampleApp());
  if (locale.languageCode == 'es') return;
  await go(tester, 'settings');
  await tap(tester, find.text('English'));
  await go(tester, 'controls');
  expect(Localizations.localeOf(tester.element(find.byType(PxDsTabs).first)), locale);
}

/// As [go], with the tab found by its label in [locale].
Future<void> open(WidgetTester tester, Locale locale, String destination, String? tab) async {
  await go(tester, destination);
  if (tab == null) return;
  final l10n = lookupAppLocalizations(locale);
  final label = {
    'actions': l10n.actions,
    'inputs': l10n.inputs,
    'status': l10n.status,
    'overlays': l10n.overlays,
    'data': l10n.data,
    'content': l10n.content,
    'layout': l10n.layout,
  }[tab]!;
  await tap(tester, find.descendant(of: find.byType(PxDsTabs), matching: find.text(label)).first);
  expect(find.byKey(Key('tab-$tab')), findsOneWidget);
}

String nameOf(SemanticsNode node) {
  final data = node.getSemanticsData();
  return [data.label, data.value, data.tooltip, data.hint].where((s) => s.isNotEmpty).join(' ');
}

void main() {
  // The real label widths; the test font draws every letter one em wide.
  setUpAll(loadBundledFonts);

  for (final locale in locales) {
    testWidgets('tap targets, labels and contrast on every tab (${locale.languageCode})', (tester) async {
      window(tester, phone);
      final handle = tester.ensureSemantics();
      await start(tester, locale);
      for (final (destination, tab) in screens) {
        await open(tester, locale, destination, tab);
        final reason = '$destination $tab';
        await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: reason);
        await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: reason);
        await expectLater(tester, meetsGuideline(textContrastGuideline), reason: reason);
      }
      handle.dispose();
    });

    testWidgets('a screen reader reads the page first and the destinations last, in order (${locale.languageCode})', (tester) async {
      window(tester, phone);
      final handle = tester.ensureSemantics();
      await start(tester, locale);
      final l10n = lookupAppLocalizations(locale);
      final destinations = [l10n.controls, l10n.navigation, l10n.feedback, l10n.display];
      // Settings has no destinations bar.
      for (final (destination, tab) in screens.where((s) => s.$1 != 'settings')) {
        await open(tester, locale, destination, tab);
        final names = tester.semantics.simulatedAccessibilityTraversal().map(nameOf).where((n) => n.isNotEmpty).toList();
        expect(names.length, greaterThan(destinations.length), reason: '$destination $tab');
        final last = names.sublist(names.length - destinations.length);
        for (var i = 0; i < destinations.length; i++) {
          expect(last[i], contains(destinations[i]), reason: '$destination $tab: $last');
        }
      }
      handle.dispose();
    });

    testWidgets('Tab never gets stuck, and every stop has a name (${locale.languageCode})', (tester) async {
      window(tester, phone);
      final handle = tester.ensureSemantics();
      await start(tester, locale);
      for (final (destination, tab) in screens) {
        await open(tester, locale, destination, tab);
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

    testWidgets('with animations removed, nothing keeps moving on any tab (${locale.languageCode})', (tester) async {
      window(tester, phone);
      tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(disableAnimations: true);
      addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
      await start(tester, locale);
      for (final (destination, tab) in screens) {
        // open() settles, which fails by itself on an animation that never ends.
        await open(tester, locale, destination, tab);
        expect(tester.binding.hasScheduledFrame, isFalse, reason: '$destination $tab');
      }
    });

    // A large display size leaves about 320 logical pixels of width.
    for (final size in [phone, const Size(320, 690)]) {
      testWidgets('the largest text with bold overflows nowhere at ${size.width.toInt()} dp (${locale.languageCode})', (tester) async {
        window(tester, size, textScale: 2);
        tester.platformDispatcher.accessibilityFeaturesTestValue = const FakeAccessibilityFeatures(boldText: true);
        addTearDown(tester.platformDispatcher.clearAccessibilityFeaturesTestValue);
        await start(tester, locale);
        for (final (destination, tab) in screens) {
          await open(tester, locale, destination, tab);
          expect(tester.takeException(), isNull, reason: '$destination $tab');
        }
      });
    }
  }
}
