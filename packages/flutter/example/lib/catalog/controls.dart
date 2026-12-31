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
  double? _fineScore;
  DateTime _moment = DateTime.now().subtract(const Duration(hours: 2));
  var _regions = <PxDsBodyRegion>{};
  var _face = PxDsBodyFace.front;
  double? _pain;
  double? _painFaces;
  double? _painLine;

  PxDsPainScaleStrings get _painStrings => PxDsPainScaleStrings(
    noPain: context.l10n.noPain,
    moderate: context.l10n.moderate,
    worstPain: context.l10n.worstPain,
    faces: [context.l10n.painFace0, context.l10n.painFace1, context.l10n.painFace2, context.l10n.painFace3, context.l10n.painFace4, context.l10n.painFace5],
    announce: (value, word) => context.l10n.painAnnounce(value.round(), word),
    decreaseLabel: context.l10n.decrease,
    increaseLabel: context.l10n.increase,
    noValue: context.l10n.noValue,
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
      title: context.l10n.whenDidItStart,
      initial: _moment,
      latest: DateTime.now(),
      utcOffset: _moment.toLocal().timeZoneOffset,
      firstDayOfWeek: DateTime.monday,
      strings: PxDsDateTimePickerStrings(
        calendar: PxDsCalendarStrings(today: context.l10n.today, notAvailable: context.l10n.notAvailableInTheFuture, previousMonth: context.l10n.previousMonth, nextMonth: context.l10n.nextMonth),
        done: context.l10n.done,
        cancel: context.l10n.cancel,
        hourLater: context.l10n.oneHourLater,
        hourEarlier: context.l10n.oneHourEarlier,
        minuteLater: context.l10n.oneMinuteLater,
        minuteEarlier: context.l10n.oneMinuteEarlier,
        timeAdjusted: context.l10n.timeAdjusted,
        utcOffset: (offset) => offset.isNegative ? context.l10n.utcBehind(offset.inHours.abs()) : context.l10n.utcAhead(offset.inHours.abs()),
      ),
    );
    if (picked != null && mounted) setState(() => _moment = picked);
  }

  @override
  Widget build(BuildContext context) => CatalogPage(
        title: context.l10n.controls,
        child: PxDsTabs(
          label: context.l10n.controlsCategories,
          initialIndex: _tab,
          onChanged: (i) => _tab = i,
          tabs: [
            PxDsTab(label: context.l10n.actions, content: tabContent('actions', _actions())),
            PxDsTab(label: context.l10n.inputs, content: tabContent('inputs', _inputs(context))),
          ],
        ),
      );

  List<Widget> _actions() => [
        Demo(id: 'ACT-01', name: 'Button', children: [
          Wrap(spacing: PxDsTokens.space3, runSpacing: PxDsTokens.space3, children: [
            PxDsButton(key: const Key('save'), label: context.l10n.saveEntry, loading: _saving, loadingLabel: context.l10n.saving, onPressed: _save),
            PxDsButton(label: context.l10n.cancel, variant: PxDsButtonVariant.secondary, onPressed: () {}),
            PxDsButton(label: context.l10n.skip, variant: PxDsButtonVariant.ghost, onPressed: () {}),
            PxDsButton(label: context.l10n.delete, variant: PxDsButtonVariant.danger, onPressed: () {}),
            PxDsButton(label: context.l10n.disabled, onPressed: null),
          ]),
        ]),
      ];

  List<Widget> _inputs(BuildContext context) => [
        Demo(id: 'INP-01', name: 'Text input', children: [
          PxDsTextField(label: context.l10n.name, controller: _name, required: true, error: _nameError, helper: context.l10n.useAMadeUpName),
          gap,
          PxDsButton(key: const Key('send'), label: context.l10n.send, onPressed: () => setState(() => _nameError = _name.text.trim().isEmpty ? context.l10n.writeAName : null)),
        ]),
        Demo(id: 'INP-03', name: 'Select', children: [
          PxDsSelect<String>(
            label: context.l10n.frequency,
            placeholder: context.l10n.chooseOne,
            value: _frequency,
            options: [PxDsSelectOption(value: 'daily', label: context.l10n.everyDay), PxDsSelectOption(value: 'weekly', label: context.l10n.everyWeek)],
            onChanged: (v) => setState(() => _frequency = v),
          ),
        ]),
        Demo(id: 'INP-05', name: 'Checkbox', children: [
          PxDsCheckbox(label: context.l10n.remindMe, value: _remind, onChanged: (v) => setState(() => _remind = v ?? false)),
        ]),
        Demo(id: 'INP-06', name: 'Radio', children: [
          PxDsRadioGroup<String>(
            label: context.l10n.side,
            value: _side,
            options: [
              PxDsRadioOption(value: 'left', label: context.l10n.left),
              PxDsRadioOption(value: 'right', label: context.l10n.right),
              PxDsRadioOption(value: 'both', label: context.l10n.both, description: context.l10n.theSameOnEachSide),
            ],
            onChanged: (v) => setState(() => _side = v),
          ),
        ]),
        Demo(id: 'INP-07', name: 'Switch', children: [
          PxDsSwitch(label: context.l10n.sound, description: context.l10n.playsWithEachReminder, value: _sound, onChanged: (v) => setState(() => _sound = v)),
        ]),
        Demo(id: 'INP-08', name: 'Slider', children: [
          PxDsSlider(
            label: context.l10n.score,
            intensityColors: true,
            value: _score,
            divisions: 10,
            minLabel: context.l10n.none,
            maxLabel: context.l10n.most,
            decreaseLabel: context.l10n.decrease,
            increaseLabel: context.l10n.increase,
            emptyValueLabel: context.l10n.noValue,
            semanticFormatter: (v) => context.l10n.outOfTen(v.round()),
            onChanged: (v) => setState(() => _score = v),
          ),
          Align(
            alignment: AlignmentDirectional.centerStart,
            child: PxDsButton(label: context.l10n.clearScore, variant: PxDsButtonVariant.ghost, onPressed: _score == null ? null : () => setState(() => _score = null)),
          ),
          gap,
          PxDsSlider(
            label: context.l10n.scoreWithDecimals,
            intensityColors: true,
            value: _fineScore,
            minLabel: context.l10n.none,
            maxLabel: context.l10n.most,
            decreaseLabel: context.l10n.decrease,
            increaseLabel: context.l10n.increase,
            emptyValueLabel: context.l10n.noValue,
            semanticFormatter: (v) => context.l10n.valueOutOfTen(context.number(v, decimals: 2)),
            onChanged: (v) => setState(() => _fineScore = v),
          ),
          Text(_fineScore == null ? context.l10n.noValue : context.l10n.valueOutOfTen(context.number(_fineScore!, decimals: 2)), textAlign: TextAlign.center, style: bodyStyle(context)),
        ]),
        Demo(id: 'INP-09', name: 'Date and time picker', children: [
          PxDsButton(key: const Key('pick-moment'), label: context.l10n.chooseADateAndTime, variant: PxDsButtonVariant.secondary, onPressed: _pickMoment),
          gap,
          Text(context.l10n.chosenDate(MaterialLocalizations.of(context).formatMediumDate(_moment.toLocal())), style: bodyStyle(context)),
        ]),
        Demo(id: 'INP-19', name: 'Body outline', children: [
          PxDsBodyOutline(
            label: context.l10n.whereDoesItHurt,
            strings: Localizations.localeOf(context).languageCode == 'es' ? PxDsBodyStrings.esCl : PxDsBodyStrings.en,
            selected: _regions,
            face: _face,
            onFaceChanged: (f) => setState(() => _face = f),
            onChanged: (r) => setState(() => _regions = r),
          ),
          gap,
          // Display-only, read by screen readers as one image. The record is made up.
          PxDsBodyOutline(
            key: const Key('body-record'),
            label: context.l10n.whereItWasRecorded,
            strings: Localizations.localeOf(context).languageCode == 'es' ? PxDsBodyStrings.esCl : PxDsBodyStrings.en,
            readAsImage: true,
            selected: const {PxDsBodyRegion.kneeRightFront},
            labels: const {PxDsBodyRegion.kneeLeftFront: '7/10'},
            labelSemantics: {PxDsBodyRegion.kneeLeftFront: context.l10n.valueOutOfTen(context.number(7))},
          ),
        ]),
        Demo(id: 'INP-20', name: 'Pain scale', children: [
          PxDsPainScale(label: context.l10n.painNow, value: _pain, strings: _painStrings, onChanged: (v) => setState(() => _pain = v)),
          gap,
          PxDsPainScale(
            variant: PxDsPainScaleVariant.faces,
            intensityColors: true,
            label: context.l10n.painNow,
            value: _painFaces,
            strings: _painStrings,
            onChanged: (v) => setState(() => _painFaces = v),
          ),
          gap,
          PxDsPainScale(
            variant: PxDsPainScaleVariant.visualAnalog,
            intensityColors: true,
            label: context.l10n.painNow,
            value: _painLine,
            strings: _painStrings,
            onChanged: (v) => setState(() => _painLine = v),
          ),
        ]),
      ];
}
