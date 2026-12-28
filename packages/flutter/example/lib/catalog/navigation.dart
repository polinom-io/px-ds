// Navigation (NAV). The app's own bar or rail shows one form; the demos open the others.
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';

List<PxDsDestination> _four(BuildContext context) => [
  PxDsDestination(label: context.tr('Inicio', 'Home'), icon: PxDsIcons.house, selectedIcon: PxDsIcons.houseFill),
  PxDsDestination(label: context.tr('Buscar', 'Search'), icon: PxDsIcons.magnifyingGlass),
  PxDsDestination(label: context.tr('Alertas', 'Alerts'), icon: PxDsIcons.bell, selectedIcon: PxDsIcons.bellFill),
  PxDsDestination(label: context.tr('Perfil', 'Profile'), icon: PxDsIcons.user, selectedIcon: PxDsIcons.userFill),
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
      title: context.tr('Navegación', 'Navigation'),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Demo(id: 'NAV-02', name: 'Side navigation', children: [
          Text(compact ? context.tr('Las ventanas anchas la usan en la propia app.', 'Wider windows use it for the app itself.') : context.tr('La app la está usando ahora.', 'The app itself is using it now.'), style: text),
          gap,
          PxDsButton(
            key: const Key('open-other-form'),
            label: compact ? context.tr('Ver la navegación lateral', 'Show the side navigation') : context.tr('Ver la barra inferior', 'Show the bottom navigation'),
            variant: PxDsButtonVariant.secondary,
            onPressed: () => _open(context, compact ? const _RailDemo() : const _BarDemo()),
          ),
        ]),
        Demo(id: 'NAV-03', name: 'Tabs', children: [
          PxDsTabs(label: context.tr('Detalle del registro', 'Entry details'), tabs: [
            PxDsTab(label: context.tr('Notas', 'Notes'), content: Text(context.tr('Una nota inventada.', 'A made-up note.'), style: text)),
            PxDsTab(label: context.tr('Historial', 'History'), content: Text(context.tr('Sin cambios todavía.', 'No changes yet.'), style: text)),
            PxDsTab(label: context.tr('Archivos', 'Files'), enabled: false, content: Text(context.tr('Ninguno.', 'None.'), style: text)),
          ]),
        ]),
        Demo(id: 'NAV-07', name: 'Bottom navigation', children: [
          PxDsButton(key: const Key('open-bar'), label: context.tr('Ver una barra de dos o cuatro', 'Show a bar with two or four'), variant: PxDsButtonVariant.secondary, onPressed: () => _open(context, const _BarDemo())),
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
          SingleChildScrollView(child: PxDsSideNavigation(label: context.tr('Secciones de ejemplo', 'Demo sections'), destinations: _four(context), selectedIndex: _selected, onSelected: (i) => setState(() => _selected = i))),
          Expanded(
            child: ListView(padding: const EdgeInsets.all(PxDsTokens.space3), children: [
              backButton(context),
              gap,
              Text('${context.tr('Selección', 'Selected')}: ${_four(context)[_selected].label}', style: bodyStyle(context)),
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
          PxDsSwitch(label: context.tr('Cuatro destinos', 'Four destinations'), description: context.tr('Apagado muestra dos.', 'Off shows two.'), value: _all, onChanged: (v) => setState(() => _all = v)),
          gap,
          Text('${context.tr('Selección', 'Selected')}: ${destinations[selected].label}', style: bodyStyle(context)),
        ]),
      ),
      bottomNavigationBar: PxDsBottomNavigation(label: context.tr('Ejemplo', 'Demo'), destinations: destinations, selectedIndex: selected, onSelected: (i) => setState(() => _selected = i)),
    );
  }
}
