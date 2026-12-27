// Pages with the rest of the widgets, for checks on a real device (#182). Values are made up.
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';

Widget _back(BuildContext context) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: PxDsButton(label: 'Back', variant: PxDsButtonVariant.ghost, onPressed: () => Navigator.of(context).pop()),
    );

const _gap = SizedBox(height: PxDsTokens.space5);

/// Text field, select, radio group, checkbox, pain scale and body outline
/// (INP-01, INP-02, INP-03, INP-04 and the health inputs).
class FormsPage extends StatefulWidget {
  const FormsPage({super.key});

  @override
  State<FormsPage> createState() => _FormsPageState();
}

class _FormsPageState extends State<FormsPage> {
  final _name = TextEditingController();
  String? _nameError;
  String? _frequency;
  String? _side;
  var _remind = false;
  double? _pain;
  var _regions = <PxDsBodyRegion>{};
  var _face = PxDsBodyFace.front;

  static final _painStrings = PxDsPainScaleStrings(
    noPain: 'No pain',
    moderate: 'Moderate',
    worstPain: 'Worst pain',
    faces: ['No hurt', 'Hurts a little', 'Hurts a bit more', 'Hurts even more', 'Hurts a lot', 'Hurts worst'],
    announce: _announce,
  );

  static String _announce(double value, String word) => '${value.round()} of 10, $word';

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: PxDsThemeData.of(context).colors.colorSurfacePage,
        body: SafeArea(
          child: ListView(
            padding: const EdgeInsets.all(PxDsTokens.space4),
            children: [
              _back(context),
              _gap,
              PxDsTextField(label: 'Name', controller: _name, required: true, error: _nameError, helper: 'Use a made-up name.'),
              _gap,
              PxDsSelect<String>(
                label: 'Frequency',
                placeholder: 'Choose one',
                value: _frequency,
                options: const [
                  PxDsSelectOption(value: 'daily', label: 'Every day'),
                  PxDsSelectOption(value: 'weekly', label: 'Every week'),
                ],
                onChanged: (v) => setState(() => _frequency = v),
              ),
              _gap,
              PxDsRadioGroup<String>(
                label: 'Side',
                value: _side,
                options: const [
                  PxDsRadioOption(value: 'left', label: 'Left'),
                  PxDsRadioOption(value: 'right', label: 'Right'),
                  PxDsRadioOption(value: 'both', label: 'Both', description: 'The same on each side.'),
                ],
                onChanged: (v) => setState(() => _side = v),
              ),
              _gap,
              PxDsCheckbox(label: 'Remind me', value: _remind, onChanged: (v) => setState(() => _remind = v ?? false)),
              _gap,
              PxDsPainScale(label: 'Pain now', value: _pain, strings: _painStrings, onChanged: (v) => setState(() => _pain = v)),
              _gap,
              PxDsBodyOutline(
                label: 'Where does it hurt?',
                selected: _regions,
                face: _face,
                onFaceChanged: (f) => setState(() => _face = f),
                onChanged: (r) => setState(() => _regions = r),
              ),
              _gap,
              PxDsButton(
                key: const Key('send'),
                label: 'Send',
                onPressed: () => setState(() => _nameError = _name.text.trim().isEmpty ? 'Write a name.' : null),
              ),
            ],
          ),
        ),
      );
}

/// Side navigation as an app uses it, with tabs in one place and a card with a dialog in the other.
class LayoutPage extends StatefulWidget {
  const LayoutPage({super.key});

  @override
  State<LayoutPage> createState() => _LayoutPageState();
}

class _LayoutPageState extends State<LayoutPage> {
  var _place = 0;
  String? _answer;

  Future<void> _askToDelete() async {
    final answer = await showPxDsDialog<String>(
      context: context,
      title: 'Delete this entry?',
      message: 'It is made up, and nothing is deleted.',
      alert: true,
      actions: [
        Builder(builder: (context) => PxDsButton(label: 'Keep', variant: PxDsButtonVariant.secondary, onPressed: () => Navigator.of(context).pop('kept'))),
        Builder(builder: (context) => PxDsButton(label: 'Delete', onPressed: () => Navigator.of(context).pop('deleted'))),
      ],
    );
    if (mounted) setState(() => _answer = answer);
  }

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final text = ds.type.textBodyMd.copyWith(color: ds.colors.colorTextDefault);
    return Scaffold(
      backgroundColor: ds.colors.colorSurfacePage,
      body: SafeArea(
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            PxDsSideNavigation(
              label: 'Sections',
              selectedIndex: _place,
              onSelected: (i) => setState(() => _place = i),
              destinations: const [
                PxDsDestination(key: Key('side-tabs'), label: 'Tabs', icon: PxDsIcons.pencilSimple),
                PxDsDestination(key: Key('side-card'), label: 'Card', icon: PxDsIcons.calendarBlank),
              ],
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.all(PxDsTokens.space3),
                children: [
                  _back(context),
                  _gap,
                  if (_place == 0)
                    PxDsTabs(label: 'Entry details', tabs: [
                      PxDsTab(label: 'Notes', content: Text('A made-up note.', style: text)),
                      PxDsTab(label: 'History', content: Text('No changes yet.', style: text)),
                      PxDsTab(label: 'Files', enabled: false, content: Text('None.', style: text)),
                    ])
                  else ...[
                    const PxDsCard(title: 'Weekly summary', body: 'Five entries, all made up.'),
                    _gap,
                    PxDsButton(key: const Key('open-dialog'), label: 'Delete entry', variant: PxDsButtonVariant.secondary, onPressed: _askToDelete),
                    _gap,
                    Text('Answer: ${_answer ?? 'none'}', style: text),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
