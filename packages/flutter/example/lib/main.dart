// The catalog of px_ds widgets for checks on a real device (#182), as docs/reference-apps.md lays
// it out. Every value on screen is synthetic.
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';
import 'package:px_ds_example/catalog/controls.dart';
import 'package:px_ds_example/catalog/display.dart';
import 'package:px_ds_example/catalog/feedback.dart';
import 'package:px_ds_example/catalog/navigation.dart';
import 'package:px_ds_example/catalog/side_menu.dart';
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

  ThemeData _theme(Brightness brightness) => ThemeData(
    brightness: brightness,
    extensions: PxDsTheme.extensions(_brand, brightness),
  );

  @override
  Widget build(BuildContext context) => MaterialApp(
    title: 'PxDS Demo',
    debugShowCheckedModeBanner: false,
    theme: _theme(Brightness.light),
    darkTheme: _theme(Brightness.dark),
    themeMode: _mode,
    locale: _locale,
    supportedLocales: const [Locale('es', 'CL'), Locale('en', 'US')],
    localizationsDelegates: const [
      AppLocalizations.delegate,
      ...GlobalMaterialLocalizations.delegates,
    ],
    // Built under the app's theme, so the launch follows light and dark.
    home: Builder(
      builder: (context) {
        final colors = PxDsThemeData.of(context).colors;
        final dark = Theme.of(context).brightness == Brightness.dark;
        final px = _brand == PxDsBrand.px;
        return PxDsLaunch(
          animate: widget.launch || _replay > 0,
          replay: _replay,
          label: 'PxDS Demo',
          // Each brand's official stacked lockup, in the variant for this ground. TreatMint's files
          // are local, so they stay out of this public repo.
          color: colors.colorSurfacePage,
          icon: Image.asset(
            px
                ? 'assets/px-logo-stacked${dark ? '' : '-light'}.png'
                : 'assets/local/treatmint-logo-stacked${dark ? '-dark' : ''}.png',
            width: 280,
            // Without the local file: a neutral icon and the name.
            errorBuilder: (context, _, _) => Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                PxDsIcon(
                  PxDsIcons.checkCircle,
                  size: 128,
                  color: colors.colorTextDefault,
                ),
                Text(
                  px ? 'Polinom.io' : 'TreatMint',
                  style: TextStyle(color: colors.colorTextDefault),
                ),
              ],
            ),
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
        );
      },
    ),
  );
}

/// The five destinations, in a bottom bar on a compact window and a rail on a wider one.
class Shell extends StatefulWidget {
  const Shell({
    super.key,
    required this.onReplay,
    required this.brand,
    required this.mode,
    required this.onBrand,
    required this.onMode,
    required this.locale,
    required this.onLocale,
  });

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
    PxDsDestination(
      key: const Key('nav-controls'),
      label: context.l10n.controls,
      icon: PxDsIcons.pencilSimple,
      selectedIcon: PxDsIcons.pencilSimpleFill,
    ),
    PxDsDestination(
      key: const Key('nav-navigation'),
      label: context.l10n.navigation,
      icon: PxDsIcons.compass,
      selectedIcon: PxDsIcons.compassFill,
    ),
    PxDsDestination(
      key: const Key('nav-feedback'),
      label: context.l10n.feedback,
      icon: PxDsIcons.checkCircle,
      selectedIcon: PxDsIcons.checkCircleFill,
    ),
    PxDsDestination(
      key: const Key('nav-display'),
      label: context.l10n.display,
      icon: PxDsIcons.eye,
      selectedIcon: PxDsIcons.eyeFill,
    ),
  ];

  var _place = 0;
  // Settings is not a destination: it opens from the foot of the menu (PAT-10) and goes back.
  var _settings = false;
  var _side = SideMenu.compact;
  var _menuSide = PxDsSide.start;
  // Keeps each page's values when the window changes between the bar and the rail.
  final _pages = GlobalKey();

  // The same destinations as the bar or rail, then Settings and the version at the foot.
  Future<void> _openMenu() async {
    final chosen = await showPxDsDrawer<int>(
      context: context,
      title: context.l10n.menu,
      side: _menuSide,
      child: Builder(
        builder: (drawer) => PxDsSideNavigation(
          label: context.l10n.main,
          extended: true,
          side: _menuSide,
          destinations: _destinations,
          selectedIndex: _place,
          onSelected: (i) => Navigator.of(drawer).pop(i),
        ),
      ),
      footer: Builder(
        builder: (drawer) => Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PxDsSideNavigationAction(
              key: const Key('drawer-settings'),
              extended: true,
              side: _menuSide,
              destination: PxDsDestination(
                label: context.l10n.settings,
                icon: PxDsIcons.gear,
              ),
              onPressed: () => Navigator.of(drawer).pop(-1),
            ),
            PxDsAppVersion(
              label: context.l10n.version(appVersion),
              side: _menuSide,
            ),
          ],
        ),
      ),
    );
    if (chosen == null || !mounted) return;
    setState(() {
      _settings = chosen < 0;
      if (chosen >= 0) _place = chosen;
    });
  }

  void _nextSide() => setState(
    () => _side = SideMenu.values[(_side.index + 1) % SideMenu.values.length],
  );

  @override
  Widget build(BuildContext context) {
    final compact = MediaQuery.sizeOf(context).width < 600;
    final colors = PxDsThemeData.of(context).colors;
    final pages = IndexedStack(
      key: _pages,
      index: _settings ? _destinations.length : _place,
      children: [
        const ControlsPage(),
        NavigationPage(
          destinations: _destinations,
          side: _menuSide,
          onSide: (s) => setState(() => _menuSide = s),
          form: _side,
          onForm: (f) => setState(() => _side = f),
        ),
        FeedbackPage(onReplayLaunch: widget.onReplay),
        const DisplayPage(),
        SettingsPage(
          brand: widget.brand,
          mode: widget.mode,
          onBrand: widget.onBrand,
          onMode: widget.onMode,
          locale: widget.locale,
          onLocale: widget.onLocale,
          onBack: () => setState(() => _settings = false),
        ),
      ],
    );
    void select(int i) => setState(() {
      _place = i;
      _settings = false;
    });
    final spanish = widget.locale.languageCode == 'es';
    final full = _side == SideMenu.full;
    final content = compact || _side == SideMenu.hidden
        ? pages
        : Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              if (_menuSide == PxDsSide.end) Expanded(child: pages),
              ColoredBox(
                color: colors.colorSurfacePage,
                // Settings and the version stay at the foot; on a short window it all scrolls.
                child: LayoutBuilder(
                  builder: (context, box) => SingleChildScrollView(
                    child: ConstrainedBox(
                      constraints: BoxConstraints(minHeight: box.maxHeight),
                      child: AppSideMenu(
                        destinations: _destinations,
                        selectedIndex: _settings ? null : _place,
                        onSelected: select,
                        extended: full,
                        side: _menuSide,
                        settingsKey: const Key('rail-settings'),
                        settingsSelected: _settings,
                        onSettings: () => setState(() => _settings = true),
                      ),
                    ),
                  ),
                ),
              ),
              if (_menuSide == PxDsSide.start) Expanded(child: pages),
            ],
          );
    return PopScope(
      // The system's back gesture leaves Settings first.
      canPop: !_settings,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) setState(() => _settings = false);
      },
      child: Scaffold(
        backgroundColor: colors.colorSurfacePage,
        body: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PxDsAppBar(
              title: widget.brand == PxDsBrand.px ? 'Polinom.io' : 'TreatMint',
              // Narrow: opens the drawer. Wide: the next state of the side menu, named by what it does.
              menuSide: _menuSide,
              onMenu: compact ? _openMenu : _nextSide,
              menuLabel: compact
                  ? context.l10n.menu
                  : switch (_side) {
                      SideMenu.compact => context.l10n.expandMenu,
                      SideMenu.full => context.l10n.hideMenu,
                      SideMenu.hidden => context.l10n.showMenu,
                    },
              // Offers the other language, named in itself.
              language: PxDsAppBarLanguage(
                code: spanish ? 'EN' : 'ES',
                name: spanish ? 'English' : 'Español',
                onPressed: () => widget.onLocale(
                  spanish ? const Locale('en', 'US') : const Locale('es', 'CL'),
                ),
              ),
              darkMode: Theme.of(context).brightness == Brightness.dark,
              onDarkModeChanged: (dark) =>
                  widget.onMode(dark ? ThemeMode.dark : ThemeMode.light),
              darkModeLabel: context.l10n.darkMode,
            ),
            // The app bar already keeps clear of the top system area.
            Expanded(
              child: MediaQuery.removePadding(
                context: context,
                removeTop: true,
                child: SafeArea(top: false, bottom: false, child: content),
              ),
            ),
          ],
        ),
        bottomNavigationBar: compact && !_settings
            ? PxDsBottomNavigation(
                label: context.l10n.main,
                destinations: _destinations,
                selectedIndex: _place,
                onSelected: select,
              )
            : null,
      ),
    );
  }
}

/// Only the variants of the app itself (spec 2.1 and section 5).
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.onBack,
    required this.brand,
    required this.mode,
    required this.onBrand,
    required this.onMode,
    required this.locale,
    required this.onLocale,
  });

  final Locale locale;
  final ValueChanged<Locale> onLocale;
  final PxDsBrand brand;
  final ThemeMode mode;
  final ValueChanged<PxDsBrand> onBrand;
  final ValueChanged<ThemeMode> onMode;
  final VoidCallback onBack;

  @override
  Widget build(BuildContext context) => CatalogPage(
    title: context.l10n.settings,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: PxDsButton(
            key: const Key('settings-back'),
            label: context.l10n.back,
            icon: Directionality.of(context) == TextDirection.rtl
                ? PxDsIcons.caretRight
                : PxDsIcons.caretLeft,
            variant: PxDsButtonVariant.ghost,
            onPressed: onBack,
          ),
        ),
        PxDsRadioGroup<PxDsBrand>(
          label: context.l10n.brand,
          value: brand,
          options: const [
            PxDsRadioOption(value: PxDsBrand.treatmint, label: 'TreatMint'),
            PxDsRadioOption(value: PxDsBrand.px, label: 'Polinom.io'),
          ],
          onChanged: onBrand,
        ),
        gap,
        PxDsRadioGroup<ThemeMode>(
          label: context.l10n.appearance,
          value: mode,
          options: [
            PxDsRadioOption(
              value: ThemeMode.system,
              label: context.l10n.system,
            ),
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
          options: const [
            PxDsRadioOption(value: 'es', label: 'Español'),
            PxDsRadioOption(value: 'en', label: 'English'),
          ],
          onChanged: (code) => onLocale(
            code == 'es' ? const Locale('es', 'CL') : const Locale('en', 'US'),
          ),
        ),
      ],
    ),
  );
}
