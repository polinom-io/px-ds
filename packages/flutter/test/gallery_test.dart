@Tags(['gallery'])
library;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:px_ds/px_ds.dart';

import 'support.dart';

/// Renders every widget in the four themes with the real fonts, for visual review.
/// CI runs it with --update-goldens and uploads test/goldens/ as an artifact; it is not a
/// pass/fail comparison until baselines are approved and committed.
final _painStrings = PxDsPainScaleStrings(
  noPain: 'No pain',
  moderate: 'Moderate',
  worstPain: 'Worst pain',
  faces: const ['None', 'Mild', 'Moderate', 'Severe', 'Very severe', 'Worst'],
  announce: (value, word) => '$value of 10, $word',
);

void main() {
  setUpAll(loadBundledFonts);

  Widget column(PxDsBrand brand, Brightness b) => Theme(
        data: ThemeData(brightness: b, extensions: PxDsTheme.extensions(brand, b)),
        child: Builder(builder: (context) {
          final c = Theme.of(context).extension<PxDsColors>()!;
          final t = Theme.of(context).extension<PxDsTypography>()!;
          return Container(
            width: 400,
            color: c.colorSurfacePage,
            padding: const EdgeInsets.all(16),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              Text('${brand.name} · ${b.name}', style: t.textLabelMd.copyWith(color: c.colorTextMuted)),
              const SizedBox(height: 12),
              Wrap(spacing: 8, runSpacing: 8, children: [
                PxDsButton(label: 'Start a project', onPressed: () {}),
                PxDsButton(label: 'See our approach', variant: PxDsButtonVariant.secondary, onPressed: () {}),
                PxDsButton(label: 'Cancel', variant: PxDsButtonVariant.ghost, onPressed: () {}),
                PxDsButton(label: 'Delete', variant: PxDsButtonVariant.danger, onPressed: () {}),
                const PxDsButton(label: 'Disabled', onPressed: null),
                PxDsButton(label: 'Small', size: PxDsButtonSize.sm, onPressed: () {}),
                PxDsButton(label: 'Save entry', loading: true, loadingLabel: 'Saving', onPressed: () {}),
              ]),
              const SizedBox(height: 16),
              const PxDsTextField(label: 'Work email', required: true, helper: 'We reply within one business day.'),
              const SizedBox(height: 12),
              const PxDsTextField(label: 'Company', error: 'Enter your company name.'),
              const SizedBox(height: 12),
              PxDsSlider(label: 'Intensity', value: 6.25, minLabel: 'No pain', maxLabel: 'Worst pain', semanticFormatter: (v) => '$v of 10', onChanged: (_) {}),
              const SizedBox(height: 12),
              PxDsPainScale(label: 'How strong is the pain right now?', value: 6, strings: _painStrings, onChanged: (_) {}),
              const SizedBox(height: 12),
              PxDsPainScale(variant: PxDsPainScaleVariant.faces, label: 'Faces', value: 4, strings: _painStrings, onChanged: (_) {}),
              const SizedBox(height: 12),
              PxDsTextField(label: 'Note', maxLength: 150, remainingLabel: (n) => '$n characters left', controller: TextEditingController(text: 'x' * 142), helper: 'Short and factual.'),
              const SizedBox(height: 12),
              PxDsSelect<String>(
                label: 'Intensity',
                placeholder: 'Choose one',
                value: 'mid',
                onChanged: (_) {},
                options: const [PxDsSelectOption(value: 'low', label: 'Low'), PxDsSelectOption(value: 'mid', label: 'Medium')],
                helper: 'How strong it is right now.',
              ),
              const SizedBox(height: 12),
              PxDsSelect<String>(label: 'Area', onChanged: (_) {}, options: const [], error: 'Choose an area.'),
              const SizedBox(height: 16),
              const PxDsAlert(tone: PxDsAlertTone.warning, title: 'Spanish copy needs review', body: 'First-pass translation.'),
              const SizedBox(height: 8),
              const PxDsAlert(tone: PxDsAlertTone.success, title: 'Saved'),
              const SizedBox(height: 8),
              const PxDsAlert(tone: PxDsAlertTone.info, title: 'Heads up'),
              const SizedBox(height: 8),
              PxDsAlert(tone: PxDsAlertTone.danger, title: 'Payment failed', body: 'Check your connection.', actionLabel: 'Try again', onAction: () {}),
              const SizedBox(height: 16),
              PxDsSwitch(label: 'Reminders', description: 'Daily at 9:00', value: true, onChanged: (_) {}),
              PxDsSwitch(label: 'Share with my clinic', value: false, onChanged: (_) {}),
              const PxDsSwitch(label: 'Disabled', value: true, onChanged: null),
              PxDsCheckbox(label: 'I agree to the privacy policy', value: true, onChanged: (_) {}),
              PxDsCheckbox(label: 'Select all', value: null, tristate: true, onChanged: (_) {}),
              PxDsCheckbox(label: 'Accept the terms', value: false, error: 'Accept the terms to continue.', onChanged: (_) {}),
              const SizedBox(height: 8),
              PxDsRadioGroup<String>(
                label: 'How often?',
                required: true,
                value: 'daily',
                onChanged: (_) {},
                options: const [
                  PxDsRadioOption(value: 'daily', label: 'Every day'),
                  PxDsRadioOption(value: 'weekly', label: 'Every week', description: 'On Mondays'),
                  PxDsRadioOption(value: 'never', label: 'Never', enabled: false),
                ],
              ),
              const SizedBox(height: 16),
              PxDsDialog(
                title: 'Delete this entry?',
                message: "This removes the pain entry from your history. You can't undo this.",
                alert: true,
                actions: [
                  PxDsButton(label: 'Keep entry', variant: PxDsButtonVariant.ghost, onPressed: () {}),
                  PxDsButton(label: 'Delete entry', variant: PxDsButtonVariant.danger, onPressed: () {}),
                ],
              ),
              const SizedBox(height: 8),
              PxDsDialog(title: 'Reminder time', message: 'Choose when we remind you to log pain.', actions: [PxDsButton(label: 'Save', onPressed: () {})]),
              const SizedBox(height: 16),
              const PxDsCard(tone: PxDsTone.secondary, exponent: 'x³', title: 'Strategy', body: 'The highest-degree term.'),
              const SizedBox(height: 16),
              PxDsArticleCard(title: 'Pricing by degree', dateLabel: '25 Dec 2026', meta: '4 min read', excerpt: 'Why the price follows the shape of the work.', tone: PxDsTone.tertiary, onTap: () {}),
              const SizedBox(height: 16),
              const PxDsBox(
                padding: PxDsSpace.s4,
                surface: PxDsSurface.sunken,
                bordered: true,
                radius: PxDsRadius.md,
                child: PxDsStack(gap: PxDsSpace.s3, align: CrossAxisAlignment.stretch, children: [
                  Text('Box, Stack and Divider'),
                  PxDsDivider(label: 'or'),
                  SizedBox(
                    height: 24,
                    child: PxDsStack.horizontal(gap: PxDsSpace.s2, align: CrossAxisAlignment.stretch, children: [Text('One'), PxDsDivider(axis: Axis.vertical), Text('Two')]),
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              const PxDsTabs(label: 'Views', tabs: [
                PxDsTab(label: 'List', content: Text('Entries, newest first.')),
                PxDsTab(label: 'Chart', content: Text('Intensity over time.')),
                PxDsTab(label: 'Body', content: Text('Where it hurts.'), enabled: false),
              ]),
              const SizedBox(height: 16),
              SizedBox(
                height: 300,
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  PxDsSideNavigation(
                    label: 'Main',
                    selectedIndex: 0,
                    onSelected: (_) {},
                    destinations: const [
                      PxDsDestination(label: 'Log', icon: PxDsIcons.bell, selectedIcon: PxDsIcons.bellFill),
                      PxDsDestination(label: 'History', icon: PxDsIcons.checkCircle, selectedIcon: PxDsIcons.checkCircleFill),
                      PxDsDestination(label: 'Settings', icon: PxDsIcons.gear, selectedIcon: PxDsIcons.gearFill),
                    ],
                  ),
                ]),
              ),
              const SizedBox(height: 16),
              PxDsBottomNavigation(
                label: 'Main',
                selectedIndex: 0,
                onSelected: (_) {},
                destinations: [
                  const PxDsDestination(label: 'Log', icon: PxDsIcons.bell, selectedIcon: PxDsIcons.bellFill),
                  PxDsDestination(
                    label: 'History',
                    icon: PxDsIcons.checkCircle,
                    badge: Container(width: 10, height: 10, decoration: BoxDecoration(color: c.colorTextDefault, shape: BoxShape.circle)),
                    badgeLabel: '2 new',
                  ),
                  const PxDsDestination(label: 'Body', icon: PxDsIcons.gear),
                  const PxDsDestination(label: 'Settings', icon: PxDsIcons.gear),
                ],
              ),
              const SizedBox(height: 16),
              Wrap(spacing: 8, crossAxisAlignment: WrapCrossAlignment.center, children: [
                for (final size in [16.0, 24.0]) ...[
                  PxDsFlag(PxDsFlags.cl, size: size),
                  Text('ES', style: t.textLabelMd.copyWith(color: c.colorTextDefault)),
                  PxDsFlag(PxDsFlags.gb, size: size),
                  Text('EN', style: t.textLabelMd.copyWith(color: c.colorTextDefault)),
                ],
              ]),
              const SizedBox(height: 16),
              PxDsCalendar(
                selected: DateTime(2026, 12, 9),
                onChanged: (_) {},
                today: DateTime(2026, 12, 24),
                last: DateTime(2026, 12, 24),
                firstDayOfWeek: DateTime.monday,
                dayValue: (d) => const {3: '6.25', 9: '4.5', 24: '0'}[d.day],
                dayLabel: (d) => 'December ${d.day}',
                strings: const PxDsCalendarStrings(today: 'today', notAvailable: 'not available', previousMonth: 'Previous month', nextMonth: 'Next month'),
              ),
              const SizedBox(height: 16),
              PxDsListRow(title: 'Tuesday 22, 14:30', subtitle: 'Left knee, front', value: '6.25', leading: const PxDsIcon(PxDsIcons.calendarBlank), onTap: () {}),
              const PxDsDivider(),
              PxDsListRow(title: 'Not available now', onTap: () {}, enabled: false),
              const PxDsDivider(),
              const PxDsListRow(title: 'Version', value: '1.0'),
              const SizedBox(height: 16),
              const PxDsStatGroup(stats: [
                PxDsStat(value: '5.42', label: 'Average, 0\u00A0to\u00A010'),
                PxDsStat(value: '12', label: 'Entries'),
              ]),
              const SizedBox(height: 16),
              const PxDsBodyOutline(
                label: 'Where it hurt',
                size: PxDsBodySize.medium,
                layout: PxDsBodyLayout.sideBySide,
                selected: {PxDsBodyRegion.kneeLeftFront, PxDsBodyRegion.lowerBackLeftBack},
                labels: {PxDsBodyRegion.kneeLeftFront: '7/10', PxDsBodyRegion.lowerBackLeftBack: '4/10'},
              ),
              const SizedBox(height: 16),
              Wrap(spacing: 12, runSpacing: 12, children: [
                for (final icon in PxDsIcons.all) PxDsIcon(icon, size: 24, color: c.colorTextDefault),
              ]),
              const SizedBox(height: 16),
              PxDsEmptyState(variant: PxDsEmptyStateVariant.noResults, title: 'No results', text: 'Try fewer words.', action: PxDsButton(label: 'Clear the search', onPressed: () {})),
              const SizedBox(height: 16),
              PxDsProse(variant: PxDsProseVariant.compact, onLinkTap: (_) {}, blocks: const [
                PxDsProseHeading('What we collect'),
                PxDsProseParagraph([PxDsProseText('Only what the service needs. Read the '), PxDsProseLink('terms of use', target: '/terms'), PxDsProseText('.')]),
                PxDsProseList(ordered: true, items: [PxDsProseListItem([PxDsProseText('Account data')]), PxDsProseListItem([PxDsProseText('Usage data')])]),
                PxDsProseQuote([PxDsProseText('Keep it short.')], source: 'Data policy'),
              ]),
              const SizedBox(height: 16),
              for (final role in [('Display', t.textDisplayMd), ('Heading', t.textHeadingLg), ('Title', t.textTitleMd), ('Body text, regular', t.textBodyMd), ('Label 500', t.textLabelMd), ('code_md()', t.textCodeMd)])
                Text(role.$1, style: role.$2.copyWith(color: c.colorTextDefault)),
            ]),
          );
        }),
      );

  testWidgets('gallery: all widgets in the four themes', (tester) async {
    tester.view.physicalSize = const Size(1600, 3300);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    await tester.pumpWidget(MaterialApp(
      debugShowCheckedModeBanner: false,
      theme: ThemeData(extensions: PxDsTheme.extensions(PxDsBrand.px, Brightness.light)),
      home: Material(
        child: SingleChildScrollView(
          child: RepaintBoundary(
            key: const Key('gallery'),
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              column(PxDsBrand.px, Brightness.light),
              column(PxDsBrand.px, Brightness.dark),
              column(PxDsBrand.treatmint, Brightness.light),
              column(PxDsBrand.treatmint, Brightness.dark),
            ]),
          ),
        ),
      ),
    ));
    await tester.pumpAndSettle();
    // The loading button shows its spinner after one second.
    await tester.pump(const Duration(seconds: 2));
    await expectLater(find.byKey(const Key('gallery')), matchesGoldenFile('goldens/gallery.png'));
  });
}
