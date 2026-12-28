// The structure of docs/reference-apps.md, and its checks (section 6).
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/main.dart';

/// Destination → tab (null for a destination without tabs) → demos, as in spec 4.1.
const catalog = <String, Map<String?, List<String>>>{
  'controls': {
    'actions': ['act-01'],
    'inputs': ['inp-01', 'inp-03', 'inp-05', 'inp-06', 'inp-07', 'inp-08', 'inp-09', 'inp-19', 'inp-20'],
  },
  'navigation': {
    null: ['nav-02', 'nav-03', 'nav-07'],
  },
  'feedback': {
    'status': ['fbk-01', 'fbk-08'],
    'overlays': ['ovl-01'],
  },
  'display': {
    'data': ['dsp-01', 'dsp-02', 'dsp-03', 'dsp-09', 'dsp-12'],
    'content': ['cnt-01', 'cnt-02', 'cnt-09'],
    'layout': ['lay-01', 'lay-02', 'lay-03', 'lay-04', 'lay-05', 'lay-08'],
  },
};

const phone = Size(360, 780);

/// The tabs in Spanish, the language the app starts in.
const tabLabels = {'actions': 'Acciones', 'inputs': 'Entradas', 'status': 'Estado', 'overlays': 'Capas', 'data': 'Datos', 'content': 'Contenido', 'layout': 'Estructura'};

void window(WidgetTester tester, Size size, {double textScale = 1}) {
  tester.view.physicalSize = size;
  tester.view.devicePixelRatio = 1;
  tester.platformDispatcher.textScaleFactorTestValue = textScale;
  addTearDown(tester.view.reset);
  addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
}

Future<void> tap(WidgetTester tester, Finder finder) async {
  await tester.ensureVisible(finder);
  await tester.pumpAndSettle();
  await tester.tap(finder);
  await tester.pumpAndSettle();
}

Future<void> go(WidgetTester tester, String destination, [String? tab]) async {
  await tap(tester, find.byKey(Key('nav-$destination')));
  if (tab != null) {
    final label = tabLabels[tab]!;
    await tap(tester, find.descendant(of: find.byType(PxDsTabs), matching: find.text(label)).first);
    expect(find.byKey(Key('tab-$tab')), findsOneWidget);
  }
}

/// The demos on screen; the pages of the other destinations are offstage, which finders skip.
List<String> demos(WidgetTester tester) => [
      for (final w in find.byWidgetPredicate((w) => w.key is ValueKey<String> && (w.key! as ValueKey<String>).value.startsWith('demo-')).evaluate())
        (w.widget.key! as ValueKey<String>).value.substring(5),
    ];

void main() {
  setUp(() => TestWidgetsFlutterBinding.ensureInitialized());

  testWidgets('opens on Controls, Actions, with five destinations in a bottom bar', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp());
    expect(find.byType(PxDsBottomNavigation), findsOneWidget);
    expect(find.byType(PxDsSideNavigation), findsNothing);
    for (final d in [...catalog.keys, 'settings']) {
      expect(find.byKey(Key('nav-$d')), findsOneWidget);
    }
    expect(find.byKey(const Key('tab-actions')), findsOneWidget);
  });

  testWidgets('a wider window uses side navigation', (tester) async {
    window(tester, const Size(900, 700));
    await tester.pumpWidget(const ExampleApp());
    expect(find.byType(PxDsSideNavigation), findsOneWidget);
    expect(find.byType(PxDsBottomNavigation), findsNothing);
  });

  testWidgets('each component appears once, in the destination and tab of its ID', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp());
    for (final MapEntry(key: destination, value: tabs) in catalog.entries) {
      for (final MapEntry(key: tab, value: expected) in tabs.entries) {
        await go(tester, destination, tab);
        expect(demos(tester), expected, reason: '$destination $tab');
      }
    }
    await go(tester, 'settings');
    expect(demos(tester), isEmpty);
    expect(tester.takeException(), isNull);
  });

  testWidgets('settings change the brand and the appearance, and System follows the platform', (tester) async {
    window(tester, phone);
    tester.platformDispatcher.platformBrightnessTestValue = Brightness.dark;
    addTearDown(tester.platformDispatcher.clearPlatformBrightnessTestValue);
    await tester.pumpWidget(const ExampleApp());
    ThemeData theme() => Theme.of(tester.element(find.byType(PxDsBottomNavigation)));
    Color page() => theme().extension<PxDsColors>()!.colorSurfacePage;
    expect(theme().brightness, Brightness.dark);
    await go(tester, 'settings');
    await tap(tester, find.text('Claro'));
    expect(theme().brightness, Brightness.light);
    final treatmint = page();
    await tap(tester, find.text('Polinom.io'));
    expect(page(), isNot(treatmint));
  });

  testWidgets('starts in Spanish (Chile) and changes to English from Settings', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp());
    Locale locale() => Localizations.localeOf(tester.element(find.byType(PxDsBottomNavigation)));
    expect(locale(), const Locale('es', 'CL'));
    expect(find.text('Controles'), findsWidgets);
    await go(tester, 'settings');
    await tap(tester, find.text('English'));
    expect(locale(), const Locale('en', 'US'));
    expect(find.text('Controls'), findsOneWidget);
    expect(find.text('Controles'), findsNothing);
    for (final destination in catalog.keys) {
      await tap(tester, find.byKey(Key('nav-$destination')));
      expect(tester.takeException(), isNull, reason: destination);
    }
  });

  testWidgets('the app bar changes the language and dark mode from any destination', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp());
    Locale locale() => Localizations.localeOf(tester.element(find.byType(PxDsAppBar)));
    Brightness brightness() => Theme.of(tester.element(find.byType(PxDsAppBar))).brightness;
    expect(brightness(), Brightness.light);
    await tap(tester, find.byKey(const Key('px-app-bar-dark')));
    expect(brightness(), Brightness.dark);
    await tap(tester, find.byKey(const Key('px-app-bar-dark')));
    expect(brightness(), Brightness.light);
    await tap(tester, find.byKey(const Key('px-app-bar-language')));
    expect(locale(), const Locale('en', 'US'));
    await tap(tester, find.byKey(const Key('px-app-bar-language')));
    expect(locale(), const Locale('es', 'CL'));
  });

  testWidgets('the app bar menu opens a drawer that changes destination and closes', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp());
    await tap(tester, find.byKey(const Key('px-app-bar-menu')));
    await tap(tester, find.descendant(of: find.byType(PxDsDrawer), matching: find.byKey(const Key('nav-settings'))));
    expect(find.byType(PxDsDrawer), findsNothing);
    expect(tester.widget<PxDsBottomNavigation>(find.byType(PxDsBottomNavigation)).selectedIndex, 4);
  });

  testWidgets('on a device it starts with the launch animation, then shows the catalog', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp(launch: true));
    expect(find.byKey(const Key('px-launch')), findsOneWidget);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('px-launch')), findsNothing);
    expect(find.byKey(const Key('tab-actions')), findsOneWidget);
  });

  testWidgets('Settings replays the launch animation with the chosen brand', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp());
    await go(tester, 'settings');
    for (final brand in ['Polinom.io', 'TreatMint']) {
      await tap(tester, find.descendant(of: find.byType(PxDsRadioGroup<PxDsBrand>), matching: find.text(brand)));
      await tester.ensureVisible(find.byKey(const Key('replay-launch')));
      await tester.pumpAndSettle();
      await tester.tap(find.byKey(const Key('replay-launch')));
      await tester.pump();
      final layer = find.byKey(const Key('px-launch'));
      expect(layer, findsOneWidget);
      expect(find.descendant(of: layer, matching: find.byType(Image)), findsWidgets);
      await tester.pumpAndSettle();
      expect(find.byKey(const Key('px-launch')), findsNothing);
    }
  });

  testWidgets('entered values and the selected tab survive changing tab and destination', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp());
    await go(tester, 'controls', 'inputs');
    await tester.enterText(find.byType(EditableText).first, 'Sample');
    await go(tester, 'controls', 'actions');
    await go(tester, 'controls', 'inputs');
    expect(find.text('Sample'), findsOneWidget);
    await go(tester, 'settings');
    await go(tester, 'controls');
    expect(find.byKey(const Key('tab-inputs')), findsOneWidget);
    expect(find.text('Sample'), findsOneWidget);
  });

  testWidgets('the name is asked for, and the dialog answers', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp());
    await go(tester, 'controls', 'inputs');
    await tap(tester, find.byKey(const Key('send')));
    expect(find.text('Escribe un nombre.'), findsOneWidget);
    await go(tester, 'feedback', 'overlays');
    await tap(tester, find.byKey(const Key('open-dialog')));
    await tap(tester, find.text('Conservar'));
    expect(find.text('Respuesta: conservada'), findsOneWidget);
  });

  testWidgets('navigation demos: the rail on a phone, and a bar with two or four destinations', (tester) async {
    window(tester, phone);
    await tester.pumpWidget(const ExampleApp());
    await go(tester, 'navigation');
    await tap(tester, find.byKey(const Key('open-other-form')));
    expect(find.byType(PxDsSideNavigation), findsOneWidget);
    await tap(tester, find.text('Volver'));
    await tap(tester, find.byKey(const Key('open-bar')));
    PxDsBottomNavigation bar() => tester.widget(find.byType(PxDsBottomNavigation));
    expect(bar().destinations, hasLength(2));
    await tap(tester, find.text('Cuatro destinos'));
    expect(bar().destinations, hasLength(4));
    expect(tester.takeException(), isNull);
  });

  for (final (name, size, scale) in [('a 360 dp phone at 200% text', phone, 2.0), ('a phone on its side', const Size(740, 360), 1.0)]) {
    testWidgets('no destination or tab overflows on $name', (tester) async {
      window(tester, size, textScale: scale);
      await tester.pumpWidget(const ExampleApp());
      for (final MapEntry(key: destination, value: tabs) in catalog.entries) {
        for (final tab in tabs.keys) {
          await go(tester, destination, tab);
          expect(tester.takeException(), isNull, reason: '$destination $tab');
        }
      }
      await go(tester, 'settings');
      expect(tester.takeException(), isNull);
    });
  }

  for (final brand in ['TreatMint', 'Polinom.io']) {
    for (final appearance in ['Claro', 'Oscuro']) {
      testWidgets('tap targets, labels and contrast: $brand, $appearance', (tester) async {
        window(tester, phone);
        final handle = tester.ensureSemantics();
        await tester.pumpWidget(const ExampleApp());
        await go(tester, 'settings');
        await tap(tester, find.descendant(of: find.byType(PxDsRadioGroup<PxDsBrand>), matching: find.text(brand)));
        await tap(tester, find.text(appearance));
        for (final destination in [...catalog.keys, 'settings']) {
          await go(tester, destination);
          if (destination == 'settings') {
            // From the top: an option cut off by the edge would be measured short.
            await tester.ensureVisible(find.byType(PxDsRadioGroup<PxDsBrand>));
            await tester.pumpAndSettle();
          }
          await expectLater(tester, meetsGuideline(androidTapTargetGuideline), reason: destination);
          await expectLater(tester, meetsGuideline(labeledTapTargetGuideline), reason: destination);
          await expectLater(tester, meetsGuideline(textContrastGuideline), reason: destination);
        }
        handle.dispose();
      });
    }
  }
}
