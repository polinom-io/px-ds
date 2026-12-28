// Actions (ACT) and Inputs (INP). The values live here, so they survive a change of tab.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';

class ControlsPage extends StatefulWidget {
  const ControlsPage({super.key});

  @override
  State<ControlsPage> createState() => _ControlsPageState();
}

class _ControlsPageState extends State<ControlsPage> {
  var _tab = 0;
  var _saving = false;
  Timer? _timer;
  final _name = TextEditingController();
  String? _nameError;
  String? _frequency;
  var _remind = false;
  String? _side;
  var _sound = false;
  double? _score;
  DateTime _moment = DateTime.now().subtract(const Duration(hours: 2));
  var _regions = <PxDsBodyRegion>{};
  var _face = PxDsBodyFace.front;
  double? _pain;

  PxDsPainScaleStrings get _painStrings => PxDsPainScaleStrings(
    noPain: context.tr('Sin dolor', 'No pain'),
    moderate: context.tr('Moderado', 'Moderate'),
    worstPain: context.tr('El peor dolor', 'Worst pain'),
    faces: context.isSpanish
        ? const ['No duele', 'Duele un poco', 'Duele un poco más', 'Duele aún más', 'Duele mucho', 'El peor dolor']
        : const ['No hurt', 'Hurts a little', 'Hurts a bit more', 'Hurts even more', 'Hurts a lot', 'Hurts worst'],
    announce: (value, word) => '${value.round()} ${context.tr('de', 'of')} 10, $word',
    decreaseLabel: context.tr('Disminuir', 'Decrease'),
    increaseLabel: context.tr('Aumentar', 'Increase'),
  );

  @override
  void dispose() {
    _timer?.cancel();
    _name.dispose();
    super.dispose();
  }

  void _save() {
    setState(() => _saving = true);
    _timer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _saving = false);
    });
  }

  Future<void> _pickMoment() async {
    final picked = await showPxDsDateTimePicker(
      context: context,
      title: context.tr('¿Cuándo empezó?', 'When did it start?'),
      initial: _moment,
      latest: DateTime.now(),
      utcOffset: _moment.toLocal().timeZoneOffset,
      firstDayOfWeek: DateTime.monday,
      strings: PxDsDateTimePickerStrings(
        calendar: PxDsCalendarStrings(today: context.tr('hoy', 'today'), notAvailable: context.tr('no disponible, es futuro', 'not available, in the future'), previousMonth: context.tr('Mes anterior', 'Previous month'), nextMonth: context.tr('Mes siguiente', 'Next month')),
        done: context.tr('Listo', 'Done'),
        cancel: context.tr('Cancelar', 'Cancel'),
        hourLater: context.tr('Una hora después', 'One hour later'),
        hourEarlier: context.tr('Una hora antes', 'One hour earlier'),
        minuteLater: context.tr('Un minuto después', 'One minute later'),
        minuteEarlier: context.tr('Un minuto antes', 'One minute earlier'),
        timeAdjusted: (time) => context.tr('Esa hora es futura. Se cambió a $time, la hora actual.', 'That time is in the future. Changed to $time, the current time.'),
        utcOffset: (offset) => context.tr('UTC ${offset.isNegative ? 'menos' : 'más'} ${offset.inHours.abs()} horas', 'UTC ${offset.isNegative ? 'minus' : 'plus'} ${offset.inHours.abs()} hours'),
      ),
    );
    if (picked != null && mounted) setState(() => _moment = picked);
  }

  @override
  Widget build(BuildContext context) => CatalogPage(
        title: context.tr('Controles', 'Controls'),
        child: PxDsTabs(
          label: context.tr('Categorías de controles', 'Controls categories'),
          initialIndex: _tab,
          onChanged: (i) => _tab = i,
          tabs: [
            PxDsTab(label: context.tr('Acciones', 'Actions'), content: tabContent('actions', _actions())),
            PxDsTab(label: context.tr('Entradas', 'Inputs'), content: tabContent('inputs', _inputs(context))),
          ],
        ),
      );

  List<Widget> _actions() => [
        Demo(id: 'ACT-01', name: 'Button', children: [
          Wrap(spacing: PxDsTokens.space3, runSpacing: PxDsTokens.space3, children: [
            PxDsButton(key: const Key('save'), label: context.tr('Guardar registro', 'Save entry'), loading: _saving, loadingLabel: context.tr('Guardando', 'Saving'), onPressed: _save),
            PxDsButton(label: context.tr('Cancelar', 'Cancel'), variant: PxDsButtonVariant.secondary, onPressed: () {}),
            PxDsButton(label: context.tr('Omitir', 'Skip'), variant: PxDsButtonVariant.ghost, onPressed: () {}),
            PxDsButton(label: context.tr('Eliminar', 'Delete'), variant: PxDsButtonVariant.danger, onPressed: () {}),
            PxDsButton(label: context.tr('Desactivado', 'Disabled'), onPressed: null),
          ]),
        ]),
      ];

  List<Widget> _inputs(BuildContext context) => [
        Demo(id: 'INP-01', name: 'Text input', children: [
          PxDsTextField(label: context.tr('Nombre', 'Name'), controller: _name, required: true, error: _nameError, helper: context.tr('Usa un nombre inventado.', 'Use a made-up name.')),
          gap,
          PxDsButton(key: const Key('send'), label: context.tr('Enviar', 'Send'), onPressed: () => setState(() => _nameError = _name.text.trim().isEmpty ? context.tr('Escribe un nombre.', 'Write a name.') : null)),
        ]),
        Demo(id: 'INP-03', name: 'Select', children: [
          PxDsSelect<String>(
            label: context.tr('Frecuencia', 'Frequency'),
            placeholder: context.tr('Elige una', 'Choose one'),
            value: _frequency,
            options: [PxDsSelectOption(value: 'daily', label: context.tr('Cada día', 'Every day')), PxDsSelectOption(value: 'weekly', label: context.tr('Cada semana', 'Every week'))],
            onChanged: (v) => setState(() => _frequency = v),
          ),
        ]),
        Demo(id: 'INP-05', name: 'Checkbox', children: [
          PxDsCheckbox(label: context.tr('Recordármelo', 'Remind me'), value: _remind, onChanged: (v) => setState(() => _remind = v ?? false)),
        ]),
        Demo(id: 'INP-06', name: 'Radio', children: [
          PxDsRadioGroup<String>(
            label: context.tr('Lado', 'Side'),
            value: _side,
            options: [
              PxDsRadioOption(value: 'left', label: context.tr('Izquierdo', 'Left')),
              PxDsRadioOption(value: 'right', label: context.tr('Derecho', 'Right')),
              PxDsRadioOption(value: 'both', label: context.tr('Ambos', 'Both'), description: context.tr('Igual en los dos lados.', 'The same on each side.')),
            ],
            onChanged: (v) => setState(() => _side = v),
          ),
        ]),
        Demo(id: 'INP-07', name: 'Switch', children: [
          PxDsSwitch(label: context.tr('Sonido', 'Sound'), description: context.tr('Suena con cada recordatorio.', 'Plays with each reminder.'), value: _sound, onChanged: (v) => setState(() => _sound = v)),
        ]),
        Demo(id: 'INP-08', name: 'Slider', children: [
          PxDsSlider(
            label: context.tr('Puntaje', 'Score'),
            value: _score,
            divisions: 10,
            minLabel: context.tr('Nada', 'None'),
            maxLabel: context.tr('Máximo', 'Most'),
            decreaseLabel: context.tr('Disminuir', 'Decrease'),
            increaseLabel: context.tr('Aumentar', 'Increase'),
            emptyValueLabel: context.tr('Sin valor', 'No value'),
            semanticFormatter: (v) => '${v.round()} ${context.tr('de', 'of')} 10',
            onChanged: (v) => setState(() => _score = v),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PxDsButton(label: context.tr('Borrar puntaje', 'Clear score'), variant: PxDsButtonVariant.ghost, onPressed: _score == null ? null : () => setState(() => _score = null)),
          ),
        ]),
        Demo(id: 'INP-09', name: 'Date and time picker', children: [
          PxDsButton(key: const Key('pick-moment'), label: context.tr('Elegir fecha y hora', 'Choose a date and time'), variant: PxDsButtonVariant.secondary, onPressed: _pickMoment),
          gap,
          Text('${context.tr('Elegido', 'Chosen')}: ${MaterialLocalizations.of(context).formatMediumDate(_moment.toLocal())}', style: bodyStyle(context)),
        ]),
        Demo(id: 'INP-19', name: 'Body outline', children: [
          PxDsBodyOutline(
            label: context.tr('¿Dónde te duele?', 'Where does it hurt?'),
            strings: context.isSpanish ? PxDsBodyStrings.esCl : PxDsBodyStrings.en,
            selected: _regions,
            face: _face,
            onFaceChanged: (f) => setState(() => _face = f),
            onChanged: (r) => setState(() => _regions = r),
          ),
        ]),
        Demo(id: 'INP-20', name: 'Pain scale', children: [
          PxDsPainScale(label: context.tr('Dolor ahora', 'Pain now'), value: _pain, strings: _painStrings, onChanged: (v) => setState(() => _pain = v)),
        ]),
      ];
}
