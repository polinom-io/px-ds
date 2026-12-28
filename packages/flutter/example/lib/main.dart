// The catalog of px_ds widgets for checks on a real device (#182), as docs/reference-apps.md lays
// it out. Every value on screen is synthetic.
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';
import 'package:px_ds_example/catalog/controls.dart';
import 'package:px_ds_example/catalog/display.dart';
import 'package:px_ds_example/catalog/feedback.dart';
import 'package:px_ds_example/catalog/navigation.dart';
import 'package:px_ds_example/l10n/app_localizations.dart';

void main() => runApp(const ExampleApp(launch: true));

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key, this.launch = false});

  /// Whether the launch animation is shown first; the app on a device has it.
  final bool launch;

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  var _brand = PxDsBrand.treatmint;
  var _mode = ThemeMode.system;
  var _locale = const Locale('es', 'CL');
  var _replay = 0;

  ThemeData _theme(Brightness brightness) => ThemeData(brightness: brightness, extensions: PxDsTheme.extensions(_brand, brightness));

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'PxDS Demo',
        debugShowCheckedModeBanner: false,
        theme: _theme(Brightness.light),
        darkTheme: _theme(Brightness.dark),
        themeMode: _mode,
        locale: _locale,
        supportedLocales: const [Locale('es', 'CL'), Locale('en', 'US')],
        localizationsDelegates: const [AppLocalizations.delegate, ...GlobalMaterialLocalizations.delegates],
        home: PxDsLaunch(
          animate: widget.launch || _replay > 0,
          replay: _replay,
          label: 'PxDS Demo',
          // The logos sit on their brand's dark ground. Polinom.io's official image holds its icon
          // and wordmark; TreatMint's files are local, so they stay out of this public repo.
          color: (_brand == PxDsBrand.px ? PxDsColors.pxDark : PxDsColors.treatmintDark).colorSurfacePage,
          icon: _brand == PxDsBrand.px
              ? Image.asset('assets/px-profile-wordmark-512.png', width: 280, height: 280)
              : Image.asset(
                  'assets/local/treatmint-icon.png',
                  width: 128,
                  height: 128,
                  errorBuilder: (context, _, _) => PxDsIcon(PxDsIcons.checkCircle, size: 128, color: PxDsColors.treatmintDark.colorTextDefault),
                ),
          wordmark: _brand == PxDsBrand.px
              ? null
              : Image.asset(
                  'assets/local/treatmint-wordmark.png',
                  width: 220,
                  errorBuilder: (context, _, _) => Text('TreatMint', style: TextStyle(color: PxDsColors.treatmintDark.colorTextDefault)),
                ),
          child: Shell(
          brand: _brand,
          mode: _mode,
          onBrand: (b) => setState(() => _brand = b),
          onMode: (m) => setState(() => _mode = m),
          locale: _locale,
          onLocale: (l) => setState(() => _locale = l),
          onReplay: () => setState(() => _replay++),
          ),
        ),
      );
}

/// The five destinations, in a bottom bar on a compact window and a rail on a wider one.
class Shell extends StatefulWidget {
  const Shell({super.key, required this.onReplay, required this.brand, required this.mode, required this.onBrand, required this.onMode, required this.locale, required this.onLocale});

  final Locale locale;
  final ValueChanged<Locale> onLocale;
  final PxDsBrand brand;
  final ThemeMode mode;
  final ValueChanged<PxDsBrand> onBrand;
  final ValueChanged<ThemeMode> onMode;
  final VoidCallback onReplay;

  @override
  State<Shell> createState() => _ShellState();
}

class _ShellState extends State<Shell> {
  List<PxDsDestination> get _destinations => [
    PxDsDestination(key: const Key('nav-controls'), label: context.l10n.controls, icon: PxDsIcons.pencilSimple),
    PxDsDestination(key: const Key('nav-navigation'), label: context.l10n.navigation, icon: PxDsIcons.compass),
    PxDsDestination(key: const Key('nav-feedback'), label: context.l10n.feedback, icon: PxDsIcons.checkCircle, selectedIcon: PxDsIcons.checkCircleFill),
    PxDsDestination(key: const Key('nav-display'), label: context.l10n.display, icon: PxDsIcons.eye),
    PxDsDestination(key: const Key('nav-settings'), label: context.l10n.settings, icon: PxDsIcons.gear, selectedIcon: PxDsIcons.gearFill),
  ];

  var _place = 0;
  // Keeps each page's values when the window changes between the bar and the rail.
  final _pages = GlobalKey();

  // The same destinations as the bar or rail, for the app bar's menu button.
  Future<void> _openMenu() async {
    final chosen = await showPxDsDrawer<int>(
      context: context,
      title: context.l10n.menu,
      child: Builder(
        builder: (drawer) => PxDsSideNavigation(label: context.l10n.main, destinations: _destinations, selectedIndex: _place, onSelected: (i) => Navigator.of(drawer).pop(i)),
      ),
    );
    if (chosen != null && mounted) setState(() => _place = chosen);
  }

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final colors = PxDsThemeData.of(context).colors;
    final pages = IndexedStack(key: _pages, index: _place, children: [
      const ControlsPage(),
      NavigationPage(compact: compact),
      const FeedbackPage(),
      const DisplayPage(),
      SettingsPage(brand: widget.brand, mode: widget.mode, onBrand: widget.onBrand, onMode: widget.onMode, locale: widget.locale, onLocale: widget.onLocale, onReplay: widget.onReplay),
    ]);
    void select(int i) => setState(() => _place = i);
    final spanish = widget.locale.languageCode == 'es';
    final content = compact
            ? pages
            : Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                ColoredBox(
                  color: colors.colorSurfaceSunken,
                  // Scrolls, so five destinations fit a phone on its side.
                  child: SingleChildScrollView(child: PxDsSideNavigation(label: context.l10n.main, destinations: _destinations, selectedIndex: _place, onSelected: select)),
                ),
                Expanded(child: pages),
              ]);
    return Scaffold(
      backgroundColor: colors.colorSurfacePage,
      body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        PxDsAppBar(
          title: widget.brand == PxDsBrand.px ? 'Polinom.io' : 'TreatMint',
          onMenu: _openMenu,
          menuLabel: context.l10n.menu,
          // Offers the other language, named in itself.
          language: PxDsAppBarLanguage(
            code: spanish ? 'EN' : 'ES',
            name: spanish ? 'English' : 'Español',
            onPressed: () => widget.onLocale(spanish ? const Locale('en', 'US') : const Locale('es', 'CL')),
          ),
          darkMode: Theme.of(context).brightness == Brightness.dark,
          onDarkModeChanged: (dark) => widget.onMode(dark ? ThemeMode.dark : ThemeMode.light),
          darkModeLabel: context.l10n.darkMode,
        ),
        // The app bar already keeps clear of the top system area.
        Expanded(child: MediaQuery.removePadding(context: context, removeTop: true, child: SafeArea(top: false, bottom: false, child: content))),
      ]),
      bottomNavigationBar: compact ? PxDsBottomNavigation(label: context.l10n.main, destinations: _destinations, selectedIndex: _place, onSelected: select) : null,
    );
  }
}

/// Only the variants of the app itself (spec 2.1 and section 5).
class SettingsPage extends StatelessWidget {
  const SettingsPage({super.key, required this.onReplay, required this.brand, required this.mode, required this.onBrand, required this.onMode, required this.locale, required this.onLocale});

  final Locale locale;
  final ValueChanged<Locale> onLocale;
  final PxDsBrand brand;
  final ThemeMode mode;
  final ValueChanged<PxDsBrand> onBrand;
  final ValueChanged<ThemeMode> onMode;
  final VoidCallback onReplay;

  @override
  Widget build(BuildContext context) => CatalogPage(
        title: context.l10n.settings,
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PxDsRadioGroup<PxDsBrand>(
            label: context.l10n.brand,
            value: brand,
            options: const [PxDsRadioOption(value: PxDsBrand.treatmint, label: 'TreatMint'), PxDsRadioOption(value: PxDsBrand.px, label: 'Polinom.io')],
            onChanged: onBrand,
          ),
          gap,
          PxDsRadioGroup<ThemeMode>(
            label: context.l10n.appearance,
            value: mode,
            options: [
              PxDsRadioOption(value: ThemeMode.system, label: context.l10n.system),
              PxDsRadioOption(value: ThemeMode.light, label: context.l10n.light),
              PxDsRadioOption(value: ThemeMode.dark, label: context.l10n.dark),
            ],
            onChanged: onMode,
          ),
          gap,
          // Each language is named in itself.
          PxDsRadioGroup<String>(
            label: context.l10n.language,
            value: locale.languageCode,
            options: const [PxDsRadioOption(value: 'es', label: 'Español'), PxDsRadioOption(value: 'en', label: 'English')],
            onChanged: (code) => onLocale(code == 'es' ? const Locale('es', 'CL') : const Locale('en', 'US')),
          ),
          gap,
          PxDsButton(key: const Key('replay-launch'), label: context.l10n.replayLaunch, onPressed: onReplay),
        ]),
      );
}
