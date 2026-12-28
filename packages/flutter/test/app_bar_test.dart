import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

void main() {
  Widget bar({VoidCallback? onMenu, VoidCallback? onLanguage, ValueChanged<bool>? onDark, bool dark = false, String title = 'Example App'}) => PxDsAppBar(
        title: title,
        onMenu: onMenu,
        menuLabel: onMenu == null ? null : 'Menu',
        language: onLanguage == null ? null : PxDsAppBarLanguage(code: 'EN', name: 'English', onPressed: onLanguage),
        darkMode: dark,
        onDarkModeChanged: onDark,
        darkModeLabel: onDark == null ? null : 'Dark mode',
      );

  testWidgets('shows only the name when no callback is given', (tester) async {
    await tester.pumpWidget(themed(bar()));
    expect(find.text('Example App'), findsOneWidget);
    expect(find.byType(InkWell), findsNothing);
  });

  testWidgets('each control calls its callback and is at least 48 by 48', (tester) async {
    var menu = 0, language = 0;
    bool? dark;
    await tester.pumpWidget(themed(bar(onMenu: () => menu++, onLanguage: () => language++, onDark: (v) => dark = v)));
    for (final key in ['px-app-bar-menu', 'px-app-bar-language', 'px-app-bar-dark']) {
      final size = tester.getSize(find.byKey(Key(key)));
      expect(size.width, greaterThanOrEqualTo(48), reason: key);
      expect(size.height, greaterThanOrEqualTo(48), reason: key);
      await tester.tap(find.byKey(Key(key)));
    }
    expect((menu, language, dark), (1, 1, true));
  });

  testWidgets('screen readers get a heading, labels and the dark mode state', (tester) async {
    final handle = tester.ensureSemantics();
    await tester.pumpWidget(themed(bar(onMenu: () {}, onLanguage: () {}, onDark: (_) {}, dark: true)));
    expect(tester.getSemantics(find.text('Example App')), isSemantics(isHeader: true));
    expect(tester.getSemantics(find.byKey(const Key('px-app-bar-menu'))), isSemantics(label: 'Menu', isButton: true));
    expect(tester.getSemantics(find.byKey(const Key('px-app-bar-language'))), isSemantics(label: 'EN, English', isButton: true));
    expect(tester.getSemantics(find.byKey(const Key('px-app-bar-dark'))), isSemantics(label: 'Dark mode', isButton: true, hasToggledState: true, isToggled: true));
    handle.dispose();
  });

  testWidgets('the dark mode icon is a sun while dark and a moon while light', (tester) async {
    for (final (dark, icon) in [(true, PxDsIcons.sun), (false, PxDsIcons.moon)]) {
      await tester.pumpWidget(themed(bar(onDark: (_) {}, dark: dark)));
      expect(find.byWidgetPredicate((w) => w is PxDsIcon && w.icon == icon), findsOneWidget);
    }
  });

  testWidgets('works with the keyboard', (tester) async {
    var menu = 0;
    await tester.pumpWidget(themed(bar(onMenu: () => menu++)));
    await tester.sendKeyEvent(LogicalKeyboardKey.tab);
    await tester.sendKeyEvent(LogicalKeyboardKey.enter);
    expect(menu, 1);
  });

  testWidgets('the name takes its own row when it does not fit, and nothing overflows', (tester) async {
    tester.view.physicalSize = const Size(360, 640);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(themed(bar(title: 'A long application name', onMenu: () {}, onLanguage: () {}, onDark: (_) {})));
    final name = tester.getRect(find.text('A long application name'));
    expect(name.top, greaterThanOrEqualTo(tester.getRect(find.byKey(const Key('px-app-bar-menu'))).bottom));
    expect(tester.takeException(), isNull);
  });

  testWidgets('keeps one row when everything fits', (tester) async {
    await tester.pumpWidget(themed(bar(title: 'Example', onMenu: () {}, onDark: (_) {})));
    final name = tester.getCenter(find.text('Example'));
    expect(name.dy, closeTo(tester.getCenter(find.byKey(const Key('px-app-bar-menu'))).dy, 1));
  });
  testWidgets('the menu button can be on the end side', (tester) async {
    await tester.pumpWidget(themed(Align(
      alignment: Alignment.topCenter,
      child: PxDsAppBar(title: 'Sample', menuLabel: 'Menu', onMenu: () {}, menuSide: PxDsSide.end, darkModeLabel: 'Dark mode', onDarkModeChanged: (_) {}),
    )));
    final menu = tester.getRect(find.byKey(const Key('px-app-bar-menu')));
    expect(menu.left, greaterThan(tester.getRect(find.byKey(const Key('px-app-bar-dark'))).right - 1));
    expect(tester.getRect(find.text('Sample')).left, lessThan(menu.left));
  });

}
