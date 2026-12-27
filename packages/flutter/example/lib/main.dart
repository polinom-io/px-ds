// The px_ds widgets a consumer uses, in the four themes, for checks on a real device (#182).
// Every value on screen is synthetic.
import 'dart:async';

import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/more_widgets.dart';

void main() => runApp(const ExampleApp());

class ExampleApp extends StatefulWidget {
  const ExampleApp({super.key});

  @override
  State<ExampleApp> createState() => _ExampleAppState();
}

class _ExampleAppState extends State<ExampleApp> {
  var _brand = PxDsBrand.treatmint;
  var _brightness = Brightness.light;

  @override
  Widget build(BuildContext context) => MaterialApp(
        title: 'px_ds example',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(brightness: _brightness, extensions: PxDsTheme.extensions(_brand, _brightness)),
        home: ExampleHome(
          brand: _brand,
          brightness: _brightness,
          onBrand: (b) => setState(() => _brand = b),
          onBrightness: (b) => setState(() => _brightness = b),
        ),
      );
}

/// One screen per place, with the bottom navigation, so the bar is checked the way an app uses it.
class ExampleHome extends StatefulWidget {
  const ExampleHome({super.key, required this.brand, required this.brightness, required this.onBrand, required this.onBrightness});

  final PxDsBrand brand;
  final Brightness brightness;
  final ValueChanged<PxDsBrand> onBrand;
  final ValueChanged<Brightness> onBrightness;

  @override
  State<ExampleHome> createState() => _ExampleHomeState();
}

class _ExampleHomeState extends State<ExampleHome> {
  var _place = 0;
  var _fourPlaces = false;
  final _heading = FocusNode(debugLabel: 'page heading');

  @override
  void dispose() {
    _heading.dispose();
    super.dispose();
  }

  List<PxDsDestination> get _places => [
        const PxDsDestination(key: Key('place-controls'), label: 'Controls', icon: PxDsIcons.pencilSimple),
        const PxDsDestination(key: Key('place-settings'), label: 'Settings', icon: PxDsIcons.gear, selectedIcon: PxDsIcons.gearFill),
        if (_fourPlaces) ...const [
          PxDsDestination(key: Key('place-history'), label: 'History', icon: PxDsIcons.calendarBlank),
          PxDsDestination(key: Key('place-profile'), label: 'Profile', icon: PxDsIcons.user, selectedIcon: PxDsIcons.userFill),
        ],
      ];

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final places = _places;
    final place = _place.clamp(0, places.length - 1);
    final Widget body = switch (places[place].label) {
      'Controls' => const ControlsPage(),
      'History' => const CalendarPage(),
      'Settings' => SettingsPage(
          brand: widget.brand,
          brightness: widget.brightness,
          fourPlaces: _fourPlaces,
          onBrand: widget.onBrand,
          onBrightness: widget.onBrightness,
          onFourPlaces: (v) => setState(() {
            _fourPlaces = v;
            _place = 1;
          }),
        ),
      _ => Center(child: Text('Nothing here yet.', style: ds.type.textBodyMd.copyWith(color: ds.colors.colorTextDefault))),
    };
    return Scaffold(
      backgroundColor: ds.colors.colorSurfacePage,
      body: SafeArea(
        bottom: false,
        child: ListView(
          padding: const EdgeInsets.all(PxDsTokens.space3), // 12, so the calendar fits a 360 dp phone
          children: [
            Focus(
              focusNode: _heading,
              child: Semantics(
                header: true,
                child: Text(places[place].label, style: ds.type.textHeadingLg.copyWith(color: ds.colors.colorTextDefault)),
              ),
            ),
            const SizedBox(height: PxDsTokens.space4),
            body,
          ],
        ),
      ),
      bottomNavigationBar: PxDsBottomNavigation(
        label: 'Main',
        destinations: places,
        selectedIndex: place,
        contentFocusNode: _heading,
        onSelected: (i) => setState(() => _place = i),
      ),
    );
  }
}

/// The controls under check: slider, buttons with loading, alerts with an action.
class ControlsPage extends StatefulWidget {
  const ControlsPage({super.key});

  @override
  State<ControlsPage> createState() => _ControlsPageState();
}

class _ControlsPageState extends State<ControlsPage> {
  double? _score;
  var _saving = false;
  var _failed = true;
  Timer? _timer;

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _save() {
    setState(() => _saving = true);
    _timer = Timer(const Duration(seconds: 3), () {
      if (mounted) setState(() => _saving = false);
    });
  }

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        PxDsSlider(
          key: const Key('score'),
          label: 'Score',
          value: _score,
          divisions: 10,
          minLabel: 'None',
          maxLabel: 'Most',
          semanticFormatter: (v) => '${v.round()} of 10',
          onChanged: (v) => setState(() => _score = v),
        ),
        const SizedBox(height: PxDsTokens.space2),
        Align(
          alignment: AlignmentDirectional.centerStart,
          child: PxDsButton(
            label: 'Clear score',
            variant: PxDsButtonVariant.ghost,
            onPressed: _score == null ? null : () => setState(() => _score = null),
          ),
        ),
        const SizedBox(height: PxDsTokens.space5),
        Wrap(spacing: PxDsTokens.space3, runSpacing: PxDsTokens.space3, children: [
          PxDsButton(key: const Key('save'), label: 'Save entry', loading: _saving, loadingLabel: 'Saving', onPressed: _save),
          PxDsButton(label: 'Cancel', variant: PxDsButtonVariant.secondary, onPressed: () {}),
          const PxDsButton(label: 'Disabled', onPressed: null),
        ]),
        const SizedBox(height: PxDsTokens.space5),
        if (_failed)
          PxDsAlert(
            tone: PxDsAlertTone.danger,
            title: 'Entry not saved',
            body: 'The connection dropped. Your entry is kept on this phone.',
            actionLabel: 'Try again',
            onAction: () => setState(() => _failed = false),
          )
        else
          const PxDsAlert(tone: PxDsAlertTone.success, title: 'Entry saved'),
        const SizedBox(height: PxDsTokens.space3),
        const PxDsAlert(tone: PxDsAlertTone.warning, title: 'Reminder off', body: 'Turn it on in Settings.'),
        const SizedBox(height: PxDsTokens.space3),
        const PxDsAlert(tone: PxDsAlertTone.info, title: 'Synthetic data', body: 'Nothing on this screen is real.'),
        const SizedBox(height: PxDsTokens.space5),
        Text('Score: ${_score?.round() ?? 'none'}', style: ds.type.textBodyMd.copyWith(color: ds.colors.colorTextMuted)),
      ],
    );
  }
}

/// Theme and navigation switches for the check.
class SettingsPage extends StatelessWidget {
  const SettingsPage({
    super.key,
    required this.brand,
    required this.brightness,
    required this.fourPlaces,
    required this.onBrand,
    required this.onBrightness,
    required this.onFourPlaces,
  });

  final PxDsBrand brand;
  final Brightness brightness;
  final bool fourPlaces;
  final ValueChanged<PxDsBrand> onBrand;
  final ValueChanged<Brightness> onBrightness;
  final ValueChanged<bool> onFourPlaces;

  @override
  Widget build(BuildContext context) => Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          PxDsSwitch(
            label: 'TreatMint brand',
            description: 'Off shows the Polinom.io brand.',
            value: brand == PxDsBrand.treatmint,
            onChanged: (v) => onBrand(v ? PxDsBrand.treatmint : PxDsBrand.px),
          ),
          PxDsSwitch(
            label: 'Dark mode',
            value: brightness == Brightness.dark,
            onChanged: (v) => onBrightness(v ? Brightness.dark : Brightness.light),
          ),
          PxDsSwitch(
            label: 'Four places',
            description: 'Off shows two, as the first consumer screens do.',
            value: fourPlaces,
            onChanged: onFourPlaces,
          ),
          const SizedBox(height: PxDsTokens.space5),
          PxDsButton(
            key: const Key('open-content'),
            label: 'Content widgets',
            variant: PxDsButtonVariant.secondary,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const ContentPage())),
          ),
          const SizedBox(height: PxDsTokens.space3),
          PxDsButton(
            key: const Key('open-forms'),
            label: 'Form widgets',
            variant: PxDsButtonVariant.secondary,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const FormsPage())),
          ),
          const SizedBox(height: PxDsTokens.space3),
          PxDsButton(
            key: const Key('open-layout'),
            label: 'Layout widgets',
            variant: PxDsButtonVariant.secondary,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const LayoutPage())),
          ),
          const SizedBox(height: PxDsTokens.space5),
          const _Languages(),
        ],
      );
}

/// The flags beside their language codes, at both sizes (CNT-09).
class _Languages extends StatelessWidget {
  const _Languages();

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final style = ds.type.textBodyMd.copyWith(color: ds.colors.colorTextDefault);
    return Wrap(
      spacing: PxDsTokens.space2,
      runSpacing: PxDsTokens.space2,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final size in [16.0, 24.0]) ...[
          PxDsFlag(PxDsFlags.cl, size: size),
          Text('ES', style: style),
          PxDsFlag(PxDsFlags.gb, size: size),
          Text('EN', style: style),
        ],
      ],
    );
  }
}

/// The month calendar with made-up values (DSP-12).
class CalendarPage extends StatefulWidget {
  const CalendarPage({super.key});

  @override
  State<CalendarPage> createState() => _CalendarPageState();
}

class _CalendarPageState extends State<CalendarPage> {
  DateTime? _selected;
  DateTime _moment = DateTime.now().subtract(const Duration(hours: 2));

  Future<void> _pickMoment() async {
    final picked = await showPxDsDateTimePicker(
      context: context,
      title: 'When did it start?',
      initial: _moment,
      latest: DateTime.now(),
      utcOffset: _moment.toLocal().timeZoneOffset,
      firstDayOfWeek: DateTime.monday,
      strings: PxDsDateTimePickerStrings(
        calendar: const PxDsCalendarStrings(today: 'today', notAvailable: 'not available, in the future', previousMonth: 'Previous month', nextMonth: 'Next month'),
        done: 'Done',
        cancel: 'Cancel',
        hourLater: 'One hour later',
        hourEarlier: 'One hour earlier',
        minuteLater: 'One minute later',
        minuteEarlier: 'One minute earlier',
        timeAdjusted: (time) => 'That time is in the future. Changed to $time, the current time.',
        utcOffset: (offset) => 'UTC ${offset.isNegative ? 'minus' : 'plus'} ${offset.inHours.abs()} hours',
      ),
    );
    if (picked != null && mounted) setState(() => _moment = picked);
  }

  String? _value(DateTime day) => day.day % 3 == 0 ? const ['0', '4.5', '6.25', '10'][day.day % 4] : null;

  @override
  Widget build(BuildContext context) => Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
      PxDsCalendar(
        selected: _selected,
        onChanged: (day) => setState(() => _selected = day),
        last: DateTime.now(),
        firstDayOfWeek: DateTime.monday,
        dayValue: _value,
        dayLabel: (day) => '${MaterialLocalizations.of(context).formatFullDate(day)}, ${_value(day) == null ? 'no entries' : 'highest ${_value(day)}'}',
        strings: const PxDsCalendarStrings(today: 'today', notAvailable: 'not available', previousMonth: 'Previous month', nextMonth: 'Next month'),
      ),
      const SizedBox(height: PxDsTokens.space4),
      PxDsButton(key: const Key('pick-moment'), label: 'Choose a date and time', variant: PxDsButtonVariant.secondary, onPressed: _pickMoment),
      const SizedBox(height: PxDsTokens.space4),
      PxDsListRow(
        key: const Key('entry-row'),
        title: MaterialLocalizations.of(context).formatMediumDate(_moment.toLocal()),
        subtitle: 'A made-up entry. Tap to change its date.',
        value: '6.25',
        leading: const PxDsIcon(PxDsIcons.calendarBlank),
        onTap: _pickMoment,
      ),
      const PxDsDivider(),
      const PxDsListRow(title: 'Entries this month', value: '10'),
      const SizedBox(height: PxDsTokens.space4),
      const PxDsStatGroup(stats: [
        PxDsStat(key: Key('average-stat'), value: '5.42', label: 'Average, 0\u00A0to\u00A010'),
        PxDsStat(value: '10', label: 'Entries this month'),
      ]),
    ]);
}

/// Long text, an article card and an empty state that replaces the card (CNT-01, DSP-01, FBK-08).
class ContentPage extends StatefulWidget {
  const ContentPage({super.key});

  @override
  State<ContentPage> createState() => _ContentPageState();
}

class _ContentPageState extends State<ContentPage> {
  var _empty = false;
  String? _opened;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final note = ds.type.textBodyMd.copyWith(color: ds.colors.colorTextMuted);
    return Scaffold(
      backgroundColor: ds.colors.colorSurfacePage,
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(PxDsTokens.space4),
          children: [
            Align(
              alignment: AlignmentDirectional.centerStart,
              child: PxDsButton(label: 'Back', variant: PxDsButtonVariant.ghost, onPressed: () => Navigator.of(context).pop()),
            ),
            const SizedBox(height: PxDsTokens.space4),
            PxDsSwitch(label: 'No articles', description: 'Replaces the card with the empty state.', value: _empty, onChanged: (v) => setState(() => _empty = v)),
            const SizedBox(height: PxDsTokens.space4),
            if (_empty)
              PxDsEmptyState(
                variant: PxDsEmptyStateVariant.noResults,
                title: 'No articles match',
                text: 'Try fewer words.',
                action: PxDsButton(label: 'Clear the search', variant: PxDsButtonVariant.secondary, onPressed: () => setState(() => _empty = false)),
              )
            else
              PxDsArticleCard(
                title: 'Pricing by degree',
                dateLabel: '25 Dec 2026',
                meta: '4 min read',
                excerpt: 'Why the price follows the shape of the work.',
                tone: PxDsTone.primary,
                onTap: () => setState(() => _opened = 'article'),
              ),
            const SizedBox(height: PxDsTokens.space6),
            PxDsProse(
              onLinkTap: (target) => setState(() => _opened = target),
              blocks: const [
                PxDsProseHeading('How the price is set'),
                PxDsProseParagraph([
                  PxDsProseText('The price follows the '),
                  PxDsProseStrong('shape of the work'),
                  PxDsProseText(', not the hours. Read the '),
                  PxDsProseLink('terms of use', target: 'terms'),
                  PxDsProseText('.'),
                ]),
                PxDsProseList(items: [
                  PxDsProseListItem([PxDsProseText('A fixed scope has a fixed price.')]),
                  PxDsProseListItem([PxDsProseText('A change is quoted before it starts.')]),
                ]),
                PxDsProseQuote([PxDsProseText('Agree on the scope first.')], source: 'Project guide'),
                PxDsProseHeading('An example', depth: 1),
                PxDsProseCode('price = scope * degree'),
              ],
            ),
            const SizedBox(height: PxDsTokens.space4),
            Text('Opened: ${_opened ?? 'nothing'}', style: note),
          ],
        ),
      ),
    );
  }
}
