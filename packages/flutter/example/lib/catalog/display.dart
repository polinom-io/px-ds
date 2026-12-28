// Data display (DSP), Content (CNT) and Layout (LAY).
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';

class DisplayPage extends StatefulWidget {
  const DisplayPage({super.key});

  @override
  State<DisplayPage> createState() => _DisplayPageState();
}

class _DisplayPageState extends State<DisplayPage> {
  var _tab = 0;
  DateTime? _day;
  String? _opened;

  String? _value(DateTime day) => day.day % 3 == 0 ? const ['0', '4.5', '6.25', '10'][day.day % 4] : null;

  @override
  Widget build(BuildContext context) => CatalogPage(
        title: context.tr('Vistas', 'Display'),
        child: PxDsTabs(
          label: context.tr('Categorías de vistas', 'Display categories'),
          initialIndex: _tab,
          onChanged: (i) => _tab = i,
          tabs: [
            PxDsTab(label: context.tr('Datos', 'Data'), content: tabContent('data', _data(context))),
            PxDsTab(label: context.tr('Contenido', 'Content'), content: tabContent('content', _content(context))),
            PxDsTab(label: context.tr('Estructura', 'Layout'), content: tabContent('layout', _layout(context))),
          ],
        ),
      );

  List<Widget> _data(BuildContext context) => [
        Demo(id: 'DSP-01', name: 'Card', children: [
          PxDsCard(title: context.tr('Resumen semanal', 'Weekly summary'), body: context.tr('Cinco registros, todos inventados.', 'Five entries, all made up.')),
          gap,
          PxDsArticleCard(
            title: context.tr('Precio según el grado', 'Pricing by degree'),
            dateLabel: context.tr('25 dic 2026', '25 Dec 2026'),
            meta: context.tr('4 min de lectura', '4 min read'),
            excerpt: context.tr('Por qué el precio sigue la forma del trabajo.', 'Why the price follows the shape of the work.'),
            tone: PxDsTone.primary,
            onTap: () => setState(() => _opened = 'article'),
          ),
          gap,
          Text('${context.tr('Abierto', 'Opened')}: ${_opened ?? context.tr('nada', 'nothing')}', style: bodyStyle(context)),
        ]),
        Demo(id: 'DSP-02', name: 'Data table', children: [
          PxDsTable(
            caption: context.tr('Registros de la semana, inventados', 'Entries this week, made up'),
            rowHeaders: true,
            columns: [PxDsTableColumn(context.tr('Día', 'Day')), PxDsTableColumn(context.tr('Zona', 'Area')), PxDsTableColumn(context.tr('Máximo', 'Highest'), numeric: true)],
            rows: [
              [context.tr('Lunes', 'Monday'), context.tr('Rodilla izquierda', 'Left knee'), context.tr('6,25', '6.25')],
              [context.tr('Martes', 'Tuesday'), context.tr('Espalda baja', 'Lower back'), context.tr('4,00', '4.00')],
            ],
          ),
        ]),
        Demo(id: 'DSP-03', name: 'List row', children: [
          PxDsListRow(title: context.tr('Un registro', 'An entry'), subtitle: context.tr('Inventado. Tócalo.', 'Made up. Tap it.'), value: '6.25', leading: const PxDsIcon(PxDsIcons.calendarBlank), onTap: () => setState(() => _opened = 'entry')),
          const PxDsDivider(),
          PxDsListRow(title: context.tr('Registros del mes', 'Entries this month'), value: '10'),
        ]),
        Demo(id: 'DSP-09', name: 'Stat', children: [
          PxDsStatGroup(stats: [PxDsStat(value: context.tr('5,42', '5.42'), label: context.tr('Promedio, 0\u00A0a\u00A010', 'Average, 0\u00A0to\u00A010')), PxDsStat(value: '10', label: context.tr('Registros del mes', 'Entries this month'))]),
        ]),
        Demo(id: 'DSP-12', name: 'Calendar', children: [
          PxDsCalendar(
            selected: _day,
            onChanged: (day) => setState(() => _day = day),
            last: DateTime.now(),
            firstDayOfWeek: DateTime.monday,
            dayValue: _value,
            dayLabel: (day) => '${MaterialLocalizations.of(context).formatFullDate(day)}, ${_value(day) == null ? context.tr('sin registros', 'no entries') : '${context.tr('máximo', 'highest')} ${_value(day)}'}',
            strings: PxDsCalendarStrings(today: context.tr('hoy', 'today'), notAvailable: context.tr('no disponible', 'not available'), previousMonth: context.tr('Mes anterior', 'Previous month'), nextMonth: context.tr('Mes siguiente', 'Next month')),
          ),
        ]),
      ];

  List<Widget> _content(BuildContext context) => [
        Demo(id: 'CNT-01', name: 'Prose', children: [
          PxDsProse(
            onLinkTap: (target) => setState(() => _opened = target),
            blocks: [
              PxDsProseHeading(context.tr('Cómo se fija el precio', 'How the price is set')),
              PxDsProseParagraph([
                PxDsProseText(context.tr('El precio sigue la ', 'The price follows the ')),
                PxDsProseStrong(context.tr('forma del trabajo', 'shape of the work')),
                PxDsProseText(context.tr(', no las horas. Lee las ', ', not the hours. Read the ')),
                PxDsProseLink(context.tr('condiciones de uso', 'terms of use'), target: 'terms'),
                PxDsProseText('.'),
              ]),
              PxDsProseList(items: [
                PxDsProseListItem([PxDsProseText(context.tr('Un alcance fijo tiene un precio fijo.', 'A fixed scope has a fixed price.'))]),
                PxDsProseListItem([PxDsProseText(context.tr('Un cambio se cotiza antes de empezar.', 'A change is quoted before it starts.'))]),
              ]),
              PxDsProseQuote([PxDsProseText(context.tr('Primero acordar el alcance.', 'Agree on the scope first.'))], source: context.tr('Guía de proyecto', 'Project guide')),
              PxDsProseHeading(context.tr('Un ejemplo', 'An example'), depth: 1),
              PxDsProseCode(context.tr('precio = alcance * grado', 'price = scope * degree')),
            ],
          ),
        ]),
        Demo(id: 'CNT-02', name: 'Icon', children: [
          Wrap(spacing: PxDsTokens.space4, runSpacing: PxDsTokens.space4, children: [
            PxDsIcon(PxDsIcons.house, semanticLabel: context.tr('Casa', 'House')),
            PxDsIcon(PxDsIcons.calendarBlank, semanticLabel: context.tr('Calendario', 'Calendar')),
            PxDsIcon(PxDsIcons.bell, semanticLabel: context.tr('Campana', 'Bell')),
            PxDsIcon(PxDsIcons.gear, semanticLabel: context.tr('Engranaje', 'Gear')),
            PxDsIcon(PxDsIcons.trash, semanticLabel: context.tr('Papelera', 'Trash')),
          ]),
        ]),
        Demo(id: 'CNT-09', name: 'Flag', children: [
          Wrap(spacing: PxDsTokens.space2, runSpacing: PxDsTokens.space2, crossAxisAlignment: WrapCrossAlignment.center, children: [
            for (final size in [16.0, 24.0]) ...[
              PxDsFlag(PxDsFlags.cl, size: size),
              Text('ES', style: bodyStyle(context)),
              PxDsFlag(PxDsFlags.gb, size: size),
              Text('EN', style: bodyStyle(context)),
            ],
          ]),
        ]),
      ];

  List<Widget> _layout(BuildContext context) {
    Widget block(String label) => PxDsBox(padding: PxDsSpace.s3, surface: PxDsSurface.sunken, bordered: true, radius: PxDsRadius.md, child: Text(label, style: bodyStyle(context)));
    return [
      Demo(id: 'LAY-01', name: 'Box', children: [block(context.tr('Relleno, superficie, borde y radio', 'Padding, surface, border and radius'))]),
      Demo(id: 'LAY-02', name: 'Stack', children: [
        PxDsStack(children: [block(context.tr('Primero', 'First')), block(context.tr('Segundo', 'Second'))]),
        gap,
        PxDsStack.horizontal(wrap: true, children: [block(context.tr('Izquierda', 'Left')), block(context.tr('Derecha', 'Right'))]),
      ]),
      Demo(id: 'LAY-03', name: 'Grid', children: [
        PxDsGrid(children: [for (var i = 1; i <= 4; i++) PxDsGridItem(span: 6, child: block('${context.tr('Celda', 'Cell')} $i'))]),
      ]),
      Demo(id: 'LAY-04', name: 'Container', children: [PxDsContainer(size: PxDsContainerSize.sm, child: block(context.tr('Mantiene un ancho de lectura, centrado', 'Keeps a reading width, centred')))]),
      Demo(id: 'LAY-05', name: 'Divider', children: [const PxDsDivider(), gap, PxDsDivider(label: context.tr('o', 'or'))]),
      Demo(id: 'LAY-08', name: 'Visually hidden', children: [
        Text(context.tr('Un lector de pantalla lee una frase más después de esta.', 'A screen reader reads one more sentence after this one.'), style: bodyStyle(context)),
        PxDsVisuallyHidden(context.tr('Esta frase es solo para lectores de pantalla.', 'This sentence is only for screen readers.')),
      ]),
    ];
  }
}
