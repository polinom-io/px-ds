// The catalog of px_ds widgets for checks on a real device (#182), as docs/reference-apps.md lays
// it out. Every value on screen is synthetic.
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';
import 'package:px_ds_example/catalog/controls.dart';
import 'package:px_ds_example/catalog/display.dart';
import 'package:px_ds_example/catalog/feedback.dart';
import 'package:px_ds_example/catalog/navigation.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  var _brand = PxDsBrand.treatmint;
  var _mode = ThemeMode.system;
  var _locale = const Locale('es', 'CL');

  ThemeData _theme(Brightness brightness) => ThemeData(brightness: brightness, extensions: PxDsTheme.extensions(_brand, brightness));

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'px_ds example',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: _mode,
        locale: _locale,
        supportedLocales: const [Locale('es', 'CL'), Locale('en')],
        localizationsDelegates: GlobalMaterialLocalizations.delegates,
        home: Shell(
          brand: _brand,
          mode: _mode,
          onBrand: (b) => setState(() => _brand = b),
          onMode: (m) => setState(() => _mode = m),
          locale: _locale,
          onLocale: (l) => setState(() => _locale = l),
        ),
      );
}

/// The five destinations, in a bottom bar on a compact window and a rail on a wider one.
class Shell extends StatefulWidget {
  const Shell({super.key, required this.brand, required this.mode, required this.onBrand, required this.onMode, required this.locale, required this.onLocale});

  final Locale locale;
  final ValueChanged<Locale> onLocale;
  final PxDsBrand brand;
  final ThemeMode mode;
  final ValueChanged<PxDsBrand> onBrand;
  final ValueChanged<ThemeMode> onMode;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  List<PxDsDestination> get _destinations => [
    PxDsDestination(key: const Key('nav-controls'), label: context.tr('Controles', 'Controls'), icon: PxDsIcons.pencilSimple),
    PxDsDestination(key: const Key('nav-navigation'), label: context.tr('Navegación', 'Navigation'), icon: PxDsIcons.compass),
    PxDsDestination(key: const Key('nav-feedback'), label: context.tr('Avisos', 'Feedback'), icon: PxDsIcons.checkCircle, selectedIcon: PxDsIcons.checkCircleFill),
    PxDsDestination(key: const Key('nav-display'), label: context.tr('Vistas', 'Display'), icon: PxDsIcons.eye),
    PxDsDestination(key: const Key('nav-settings'), label: context.tr('Ajustes', 'Settings'), icon: PxDsIcons.gear, selectedIcon: PxDsIcons.gearFill),
  ];

  var _place = 0;
  // Keeps each page's values when the window changes between the bar and the rail.
  final _pages = GlobalKey();

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final colors = PxDsThemeData.of(context).colors;
    final pages = IndexedStack(key: _pages, index: _place, children: [
      const ControlsPage(),
      NavigationPage(compact: compact),
      const FeedbackPage(),
      const DisplayPage(),
      SettingsPage(brand: widget.brand, mode: widget.mode, onBrand: widget.onBrand, onMode: widget.onMode, locale: widget.locale, onLocale: widget.onLocale),
    ]);
    void select(int i) => setState(() => _place = i);
    return Scaffold(
      backgroundColor: colors.colorSurfacePage,
      body: SafeArea(
        bottom: false,
        child: compact
            ? pages
            : Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                ColoredBox(
                  color: colors.colorSurfaceSunken,
                  // Scrolls, so five destinations fit a phone on its side.
                  child: SingleChildScrollView(child: PxDsSideNavigation(label: context.tr('Principal', 'Main'), destinations: _destinations, selectedIndex: _place, onSelected: select)),
                ),
                Expanded(child: pages),
              ]),
      ),
      bottomNavigationBar: compact ? PxDsBottomNavigation(label: context.tr('Principal', 'Main'), destinations: _destinations, selectedIndex: _place, onSelected: select) : null,
    );
  }
}

/// Only the variants of the app itself (spec 2.1 and section 5).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.brand, required this.mode, required this.onBrand, required this.onMode, required this.locale, required this.onLocale});

  final Locale locale;
  final ValueChanged<Locale> onLocale;
  final PxDsBrand brand;
  final ThemeMode mode;
  final ValueChanged<PxDsBrand> onBrand;
  final ValueChanged<ThemeMode> onMode;

  @override
  Widget build(BuildContext context) => CatalogPage(
        title: context.tr('Ajustes', 'Settings'),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PxDsRadioGroup<PxDsBrand>(
            label: context.tr('Marca', 'Brand'),
            value: brand,
            options: const [PxDsRadioOption(value: PxDsBrand.treatmint, label: 'TreatMint'), PxDsRadioOption(value: PxDsBrand.px, label: 'Polinom.io')],
            onChanged: onBrand,
          ),
          gap,
          PxDsRadioGroup<ThemeMode>(
            label: context.tr('Apariencia', 'Appearance'),
            value: mode,
            options: [
              PxDsRadioOption(value: ThemeMode.system, label: context.tr('Sistema', 'System')),
              PxDsRadioOption(value: ThemeMode.light, label: context.tr('Claro', 'Light')),
              PxDsRadioOption(value: ThemeMode.dark, label: context.tr('Oscuro', 'Dark')),
            ],
            onChanged: onMode,
          ),
          gap,
          // Each language is named in itself.
          PxDsRadioGroup<String>(
            label: context.tr('Idioma', 'Language'),
            value: locale.languageCode,
            options: const [PxDsRadioOption(value: 'es', label: 'Español'), PxDsRadioOption(value: 'en', label: 'English')],
            onChanged: (code) => onLocale(code == 'es' ? const Locale('es', 'CL') : const Locale('en')),
          ),
        ]),
      );
}
