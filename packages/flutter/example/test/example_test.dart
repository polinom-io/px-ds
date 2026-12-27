import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/main.dart';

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
}
