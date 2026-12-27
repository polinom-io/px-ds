// Feedback and status (FBK) and Overlays (OVL).
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key});

  @override
  State<FeedbackPage> createState() => _FeedbackPageState();
}

class _FeedbackPageState extends State<FeedbackPage> {
  var _tab = 0;
  var _failed = true;
  var _cleared = false;
  String? _answer;

  Future<void> _ask() async {
    final answer = await showPxDsDialog<String>(
      context: context,
      title: context.tr('¿Eliminar este registro?', 'Delete this entry?'),
      message: context.tr('Es inventado y no se borra nada.', 'It is made up, and nothing is deleted.'),
      alert: true,
      actions: [
        Builder(builder: (context) => PxDsButton(label: context.tr('Conservar', 'Keep'), variant: PxDsButtonVariant.secondary, onPressed: () => Navigator.of(context).pop('kept'))),
        Builder(builder: (context) => PxDsButton(label: context.tr('Eliminar', 'Delete'), variant: PxDsButtonVariant.danger, onPressed: () => Navigator.of(context).pop('deleted'))),
      ],
    );
    if (mounted) setState(() => _answer = answer);
  }

  @override
  Widget build(BuildContext context) => CatalogPage(
        title: context.tr('Avisos', 'Feedback'),
        child: PxDsTabs(
          label: context.tr('Categorías de avisos', 'Feedback categories'),
          initialIndex: _tab,
          onChanged: (i) => _tab = i,
          tabs: [
            PxDsTab(label: context.tr('Estado', 'Status'), content: tabContent('status', _status())),
            PxDsTab(label: context.tr('Capas', 'Overlays'), content: tabContent('overlays', _overlays(context))),
          ],
        ),
      );

  List<Widget> _status() => [
        Demo(id: 'FBK-01', name: 'Alert', children: [
          if (_failed)
            PxDsAlert(tone: PxDsAlertTone.danger, toneLabel: context.tr('Error', 'Error'), title: context.tr('No se guardó el registro', 'Entry not saved'), body: context.tr('Se cortó la conexión. Tu registro queda en este teléfono.', 'The connection dropped. Your entry is kept on this phone.'), actionLabel: context.tr('Reintentar', 'Try again'), onAction: () => setState(() => _failed = false))
          else
            PxDsAlert(tone: PxDsAlertTone.success, toneLabel: context.tr('Listo', 'Success'), title: context.tr('Registro guardado', 'Entry saved')),
          gap,
          PxDsAlert(tone: PxDsAlertTone.warning, toneLabel: context.tr('Atención', 'Warning'), title: context.tr('Recordatorio apagado', 'Reminder off'), body: context.tr('Actívalo en tus recordatorios.', 'Turn it on in your reminders.')),
          gap,
          PxDsAlert(tone: PxDsAlertTone.info, toneLabel: context.tr('Información', 'Information'), title: context.tr('Datos inventados', 'Synthetic data'), body: context.tr('Nada en esta pantalla es real.', 'Nothing on this screen is real.')),
        ]),
        Demo(id: 'FBK-08', name: 'Empty state', children: [
          PxDsEmptyState(
            variant: PxDsEmptyStateVariant.noResults,
            title: _cleared ? context.tr('Búsqueda borrada', 'Search cleared') : context.tr('No hay artículos', 'No articles match'),
            text: context.tr('Prueba con menos palabras.', 'Try fewer words.'),
            action: PxDsButton(label: context.tr('Borrar la búsqueda', 'Clear the search'), variant: PxDsButtonVariant.secondary, onPressed: () => setState(() => _cleared = !_cleared)),
          ),
        ]),
      ];

  List<Widget> _overlays(BuildContext context) => [
        Demo(id: 'OVL-01', name: 'Dialog', children: [
          PxDsButton(key: const Key('open-dialog'), label: context.tr('Eliminar registro', 'Delete entry'), variant: PxDsButtonVariant.secondary, onPressed: _ask),
          gap,
          Text('${context.tr('Respuesta', 'Answer')}: ${switch (_answer) { 'kept' => context.tr('conservada', 'kept'), 'deleted' => context.tr('eliminada', 'deleted'), _ => context.tr('ninguna', 'none') }}', style: bodyStyle(context)),
        ]),
      ];
}
