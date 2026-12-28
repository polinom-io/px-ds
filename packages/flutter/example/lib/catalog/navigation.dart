// Navigation (NAV). The app's own bar or rail shows one form; the demos open the others.
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';

List<PxDsDestination> _four(BuildContext context) => [
  PxDsDestination(label: context.l10n.home, icon: PxDsIcons.house, selectedIcon: PxDsIcons.houseFill),
  PxDsDestination(label: context.l10n.search, icon: PxDsIcons.magnifyingGlass),
  PxDsDestination(label: context.l10n.alerts, icon: PxDsIcons.bell, selectedIcon: PxDsIcons.bellFill),
  PxDsDestination(label: context.l10n.profile, icon: PxDsIcons.user, selectedIcon: PxDsIcons.userFill),
];

class NavigationPage extends StatelessWidget {
  const NavigationPage({super.key, required this.compact});

  /// Whether the app itself shows the bar, so the other form is the rail.
  final bool compact;

  void _open(BuildContext context, Widget page) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final text = bodyStyle(context);
    return CatalogPage(
      title: context.l10n.navigation,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Demo(id: 'NAV-02', name: 'Side navigation', children: [
          Text(compact ? context.l10n.widerWindowsUseItForThe : context.l10n.theAppItselfIsUsingIt, style: text),
          gap,
          PxDsButton(
            key: const Key('open-other-form'),
            label: compact ? context.l10n.showTheSideNavigation : context.l10n.showTheBottomNavigation,
            variant: PxDsButtonVariant.secondary,
            onPressed: () => _open(context, compact ? const _RailDemo() : const _BarDemo()),
          ),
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

class _RailDemo extends StatefulWidget {
  const _RailDemo();

  @override
  State<_RailDemo> createState() => _RailDemoState();
}

class _RailDemoState extends State<_RailDemo> {
  var _selected = 0;

  @override
  Widget build(BuildContext context) => FullScreen(
        child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          SingleChildScrollView(child: PxDsSideNavigation(label: context.l10n.demoSections, destinations: _four(context), selectedIndex: _selected, onSelected: (i) => setState(() => _selected = i))),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(PxDsTokens.space3), children: [
              backButton(context),
              gap,
              Text(context.l10n.selected(_four(context)[_selected].label), style: bodyStyle(context)),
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
