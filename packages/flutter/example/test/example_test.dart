import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/main.dart';
import 'package:px_ds_example/more_widgets.dart';

void main() {
  testWidgets('opens on the controls with two places in the bar', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    expect(find.byType(PxDsSlider), findsOneWidget);
    expect(find.byType(PxDsBottomNavigation), findsOneWidget);
    expect(find.byKey(const Key('place-controls')), findsOneWidget);
    expect(find.byKey(const Key('place-history')), findsNothing);
  });

  testWidgets('settings switch to four places, dark mode and the other brand without errors', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.tap(find.byKey(const Key('place-settings')));
    await tester.pumpAndSettle();
    for (final label in ['Four places', 'Dark mode', 'TreatMint brand']) {
      await tester.tap(find.text(label));
      await tester.pumpAndSettle();
    }
    expect(tester.takeException(), isNull);
    expect(find.byKey(const Key('place-history')), findsOneWidget);
    expect(find.byType(PxDsFlag), findsNWidgets(4));
    await tester.tap(find.byKey(const Key('place-history')));
    await tester.pumpAndSettle();
    expect(find.byType(PxDsCalendar), findsOneWidget);
    expect(tester.takeException(), isNull);
    await tester.ensureVisible(find.byKey(const Key('pick-moment')));
    await tester.tap(find.byKey(const Key('pick-moment')));
    await tester.pumpAndSettle();
    expect(find.byType(PxDsDateTimePicker), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('meets the tap target and contrast guidelines on the controls page', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(const ExampleApp());
    await expectLater(tester, meetsGuideline(androidTapTargetGuideline));
    await expectLater(tester, meetsGuideline(labeledTapTargetGuideline));
    await expectLater(tester, meetsGuideline(textContrastGuideline));
    handle.dispose();
  });

  testWidgets('shows the content widgets, and the empty state in place of the card', (tester) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.tap(find.byKey(const Key('place-settings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(const Key('open-content')));
    await tester.tap(find.byKey(const Key('open-content')));
    await tester.pumpAndSettle();
    expect(find.byType(PxDsArticleCard), findsOneWidget);
    expect(find.byType(PxDsProse), findsOneWidget);
    await tester.tap(find.text('No articles'));
    await tester.pumpAndSettle();
    expect(find.byType(PxDsEmptyState), findsOneWidget);
    expect(find.byType(PxDsArticleCard), findsNothing);
    expect(tester.takeException(), isNull);
  });

  Future<void> open(WidgetTester tester, String button) async {
    await tester.pumpWidget(const ExampleApp());
    await tester.tap(find.byKey(const Key('place-settings')));
    await tester.pumpAndSettle();
    await tester.ensureVisible(find.byKey(Key(button)));
    await tester.pumpAndSettle();
    await tester.tap(find.byKey(Key(button)));
    await tester.pumpAndSettle();
  }

  testWidgets('shows the form widgets, and asks for the name when it is missing', (tester) async {
    await open(tester, 'open-forms');
    for (final type in [PxDsTextField, PxDsSelect<String>, PxDsRadioGroup<String>, PxDsCheckbox, PxDsPainScale, PxDsBodyOutline]) {
      await tester.scrollUntilVisible(find.byType(type), 200, scrollable: find.byType(Scrollable).first);
      expect(find.byType(type), findsOneWidget);
    }
    await tester.scrollUntilVisible(find.byKey(const Key('send')), 200, scrollable: find.byType(Scrollable).first);
    await tester.tap(find.byKey(const Key('send')));
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byType(PxDsTextField), -200, scrollable: find.byType(Scrollable).first);
    expect(find.text('Write a name.'), findsOneWidget);
    expect(tester.takeException(), isNull);
  });

  testWidgets('side navigation switches between the tabs and the card with its dialog', (tester) async {
    await open(tester, 'open-layout');
    expect(find.byType(PxDsSideNavigation), findsOneWidget);
    expect(find.byType(PxDsTabs), findsOneWidget);
    await tester.tap(find.byKey(const Key('side-card')));
    await tester.pumpAndSettle();
    expect(find.byType(PxDsCard), findsOneWidget);
    await tester.tap(find.byKey(const Key('open-dialog')));
    await tester.pumpAndSettle();
    expect(find.byType(PxDsDialog), findsOneWidget);
    await tester.tap(find.text('Keep'));
    await tester.pumpAndSettle();
    expect(find.byType(PxDsDialog), findsNothing);
    expect(tester.takeException(), isNull);
  });

  for (final button in ['open-forms', 'open-layout']) {
    testWidgets('$button fits a 360 dp phone with the largest text', (tester) async {
      tester.view.physicalSize = const Size(360, 780);
      tester.view.devicePixelRatio = 1;
      tester.platformDispatcher.textScaleFactorTestValue = 2;
      addTearDown(tester.view.reset);
      addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
      await open(tester, button);
      expect(find.byType(button == 'open-forms' ? FormsPage : LayoutPage), findsOneWidget);
      for (var i = 0; i < 12; i++) {
        await tester.drag(find.byType(Scrollable).last, const Offset(0, -500));
        await tester.pumpAndSettle();
      }
      expect(tester.takeException(), isNull);
    });
  }
}
