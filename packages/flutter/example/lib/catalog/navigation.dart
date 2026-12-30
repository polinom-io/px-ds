// Navigation (NAV). The NAV-02 demo shows the app's own side menu and sets how it looks.
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';
import 'package:px_ds_example/catalog/side_menu.dart';

List<PxDsDestination> _four(BuildContext context) => [
  PxDsDestination(label: context.l10n.home, icon: PxDsIcons.house, selectedIcon: PxDsIcons.houseFill),
  PxDsDestination(label: context.l10n.search, icon: PxDsIcons.magnifyingGlass),
  PxDsDestination(label: context.l10n.alerts, icon: PxDsIcons.bell, selectedIcon: PxDsIcons.bellFill),
  PxDsDestination(label: context.l10n.profile, icon: PxDsIcons.user, selectedIcon: PxDsIcons.userFill),
];

class NavigationPage extends StatelessWidget {
  const NavigationPage({super.key, required this.destinations, required this.side, required this.onSide, required this.form, required this.onForm});

  /// The app's own destinations.
  final List<PxDsDestination> destinations;
  final PxDsSide side;
  final ValueChanged<PxDsSide> onSide;
  final SideMenu form;
  final ValueChanged<SideMenu> onForm;

  void _open(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final text = bodyStyle(context);
    return CatalogPage(
      title: context.l10n.navigation,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Demo(id: 'NAV-01', name: 'App bar', children: [
          PxDsButton(key: const Key('open-app-bar'), label: context.l10n.showTheAppBar, variant: PxDsButtonVariant.secondary, onPressed: () => _open(context, const _AppBarDemo())),
        ]),
        Demo(id: 'NAV-02', name: 'Side navigation', children: [
          Text(context.l10n.theAppItselfIsUsingIt, style: text),
          gap,
          PxDsRadioGroup<PxDsSide>(
            label: context.l10n.menuPosition,
            value: side,
            options: [PxDsRadioOption(value: PxDsSide.start, label: context.l10n.menuLeft), PxDsRadioOption(value: PxDsSide.end, label: context.l10n.menuRight)],
            onChanged: onSide,
          ),
          gap,
          PxDsRadioGroup<SideMenu>(
            label: context.l10n.menuForm,
            value: form,
            options: [
              PxDsRadioOption(value: SideMenu.compact, label: context.l10n.compactForm),
              PxDsRadioOption(value: SideMenu.full, label: context.l10n.fullForm),
              PxDsRadioOption(value: SideMenu.hidden, label: context.l10n.hiddenForm),
            ],
            onChanged: onForm,
          ),
          gap,
          if (form != SideMenu.hidden) _Preview(destinations: destinations, extended: form == SideMenu.full, side: side),
        ]),
        Demo(id: 'NAV-03', name: 'Tabs', children: [
          PxDsTabs(label: context.l10n.entryDetails, tabs: [
            PxDsTab(label: context.l10n.notes, content: Text(context.l10n.aMadeUpNote, style: text)),
            PxDsTab(label: context.l10n.history, content: Text(context.l10n.noChangesYet, style: text)),
            PxDsTab(label: context.l10n.files, enabled: false, content: Text(context.l10n.noFiles, style: text)),
          ]),
        ]),
        Demo(id: 'NAV-07', name: 'Bottom navigation', children: [
          PxDsButton(key: const Key('open-bar'), label: context.l10n.showABarWithTwoOr, variant: PxDsButtonVariant.secondary, onPressed: () => _open(context, const _BarDemo())),
        ]),
      ]),
    );
  }
}

/// The app's side menu as it is, with a selection of its own.
class _Preview extends StatefulWidget {
  const _Preview({required this.destinations, required this.extended, required this.side});

  final List<PxDsDestination> destinations;
  final bool extended;
  final PxDsSide side;

  @override
  State<_Preview> createState() => _PreviewState();
}

class _PreviewState extends State<_Preview> {
  int? _selected = 0;

  @override
  Widget build(BuildContext context) => Align(
        key: const Key('side-menu-preview'),
        alignment: widget.side == PxDsSide.start ? AlignmentDirectional.centerStart : AlignmentDirectional.centerEnd,
        child: ColoredBox(
          color: PxDsThemeData.of(context).colors.colorSurfaceSunken,
          child: AppSideMenu(
            // Without their keys, so each destination of the app is found only once.
            destinations: [for (final d in widget.destinations) PxDsDestination(label: d.label, icon: d.icon, selectedIcon: d.selectedIcon)],
            selectedIndex: _selected,
            onSelected: (i) => setState(() => _selected = i),
            extended: widget.extended,
            side: widget.side,
            settingsSelected: _selected == null,
            onSettings: () => setState(() => _selected = null),
          ),
        ),
      );
}

/// The app bar with every control, on a screen of its own so the app keeps a single one.
class _AppBarDemo extends StatefulWidget {
  const _AppBarDemo();

  @override
  State<_AppBarDemo> createState() => _AppBarDemoState();
}

class _AppBarDemoState extends State<_AppBarDemo> {
  var _dark = false;
  var _pressed = '';

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: PxDsThemeData.of(context).colors.colorSurfacePage,
        body: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PxDsAppBar(
            title: context.l10n.demo,
            onMenu: () => setState(() => _pressed = context.l10n.menu),
            menuLabel: context.l10n.menu,
            language: PxDsAppBarLanguage(code: 'EN', name: 'English', onPressed: () => setState(() => _pressed = 'English')),
            darkMode: _dark,
            onDarkModeChanged: (v) => setState(() => _dark = v),
            darkModeLabel: context.l10n.darkMode,
          ),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(PxDsTokens.space3), children: [
              backButton(context),
              gap,
              Text(context.l10n.selected(_pressed), style: bodyStyle(context)),
            ]),
          ),
        ]),
      );
}

class _BarDemo extends StatefulWidget {
  const _BarDemo();

  @override
  State<_BarDemo> createState() => _BarDemoState();
}

class _BarDemoState extends State<_BarDemo> {
  var _selected = 0;
  var _all = false;

  @override
  Widget build(BuildContext context) {
    final destinations = _all ? _four(context) : _four(context).sublist(0, 2);
    final selected = _selected.clamp(0, destinations.length - 1);
    return Scaffold(
      backgroundColor: PxDsThemeData.of(context).colors.colorSurfacePage,
      body: SafeArea(
        bottom: false,
        child: ListView(padding: const EdgeInsets.all(PxDsTokens.space3), children: [
          backButton(context),
          gap,
          PxDsSwitch(label: context.l10n.fourDestinations, description: context.l10n.offShowsTwo, value: _all, onChanged: (v) => setState(() => _all = v)),
          gap,
          Text(context.l10n.selected(destinations[selected].label), style: bodyStyle(context)),
        ]),
      ),
      bottomNavigationBar: PxDsBottomNavigation(label: context.l10n.demo, destinations: destinations, selectedIndex: selected, onSelected: (i) => setState(() => _selected = i)),
    );
  }
}
