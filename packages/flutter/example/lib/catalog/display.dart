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

  String? _value(DateTime day) => day.day % 3 == 0 ? context.number(const [0, 4.5, 6.25, 10][day.day % 4]) : null;

  @override
  Widget build(BuildContext context) => CatalogPage(
        title: context.l10n.display,
        child: PxDsTabs(
          label: context.l10n.displayCategories,
          initialIndex: _tab,
          onChanged: (i) => _tab = i,
          tabs: [
            PxDsTab(label: context.l10n.data, content: tabContent('data', _data(context))),
            PxDsTab(label: context.l10n.content, content: tabContent('content', _content(context))),
            PxDsTab(label: context.l10n.layout, content: tabContent('layout', _layout(context))),
          ],
        ),
      );

  List<Widget> _data(BuildContext context) => [
        Demo(id: 'DSP-01', name: 'Card', children: [
          PxDsCard(title: context.l10n.weeklySummary, body: context.l10n.fiveEntriesAllMadeUp),
          gap,
          PxDsArticleCard(
            title: context.l10n.pricingByDegree,
            dateLabel: context.date(DateTime(2026, 12, 25)),
            meta: context.l10n.readingTime,
            excerpt: context.l10n.whyThePriceFollowsTheShape,
            tone: PxDsTone.primary,
            onTap: () => setState(() => _opened = 'article'),
          ),
          gap,
          Text(context.l10n.opened(_opened ?? context.l10n.nothing), style: bodyStyle(context)),
        ]),
        Demo(id: 'DSP-02', name: 'Data table', children: [
          PxDsTable(
            caption: context.l10n.entriesThisWeekMadeUp,
            rowHeaders: true,
            columns: [PxDsTableColumn(context.l10n.day), PxDsTableColumn(context.l10n.area), PxDsTableColumn(context.l10n.highest, numeric: true)],
            rows: [
              [context.l10n.monday, context.l10n.leftKnee, context.number(6.25)],
              [context.l10n.tuesday, context.l10n.lowerBack, context.number(4, decimals: 2)],
            ],
          ),
        ]),
        Demo(id: 'DSP-03', name: 'List row', children: [
          PxDsListRow(title: context.l10n.anEntry, subtitle: context.l10n.madeUpTapIt, value: context.number(6.25), leading: const PxDsIcon(PxDsIcons.calendarBlank), onTap: () => setState(() => _opened = 'entry')),
          const PxDsDivider(),
          PxDsListRow(title: context.l10n.entriesThisMonth, value: context.number(10)),
        ]),
        Demo(id: 'DSP-09', name: 'Stat', children: [
          PxDsStatGroup(stats: [PxDsStat(value: context.number(5.42), label: context.l10n.average0To10), PxDsStat(value: context.number(10), label: context.l10n.entriesThisMonth)]),
        ]),
        Demo(id: 'DSP-12', name: 'Calendar', children: [
          PxDsCalendar(
            selected: _day,
            onChanged: (day) => setState(() => _day = day),
            last: DateTime.now(),
            firstDayOfWeek: DateTime.monday,
            dayValue: _value,
            dayLabel: (day) => '${MaterialLocalizations.of(context).formatFullDate(day)}, ${_value(day) == null ? context.l10n.noEntries : context.l10n.highestValue(_value(day)!)}',
            strings: PxDsCalendarStrings(today: context.l10n.today, notAvailable: context.l10n.notAvailable, previousMonth: context.l10n.previousMonth, nextMonth: context.l10n.nextMonth),
          ),
        ]),
      ];

  List<Widget> _content(BuildContext context) => [
        Demo(id: 'CNT-01', name: 'Prose', children: [
          PxDsProse(
            onLinkTap: (target) => setState(() => _opened = target),
            blocks: [
              PxDsProseHeading(context.l10n.howThePriceIsSet),
              PxDsProseParagraph([
                PxDsProseText(context.l10n.thePriceFollowsThe),
                PxDsProseStrong(context.l10n.shapeOfTheWork),
                PxDsProseText(context.l10n.notTheHoursReadThe),
                PxDsProseLink(context.l10n.termsOfUse, target: 'terms'),
                PxDsProseText('.'),
              ]),
              PxDsProseList(items: [
                PxDsProseListItem([PxDsProseText(context.l10n.aFixedScopeHasAFixed)]),
                PxDsProseListItem([PxDsProseText(context.l10n.aChangeIsQuotedBeforeIt)]),
              ]),
              PxDsProseQuote([PxDsProseText(context.l10n.agreeOnTheScopeFirst)], source: context.l10n.projectGuide),
              PxDsProseHeading(context.l10n.anExample, depth: 1),
              PxDsProseCode(context.l10n.priceScopeDegree),
            ],
          ),
        ]),
        Demo(id: 'CNT-02', name: 'Icon', children: [
          Wrap(spacing: PxDsTokens.space4, runSpacing: PxDsTokens.space4, children: [
            PxDsIcon(PxDsIcons.house, semanticLabel: context.l10n.house),
            PxDsIcon(PxDsIcons.calendarBlank, semanticLabel: context.l10n.calendar),
            PxDsIcon(PxDsIcons.bell, semanticLabel: context.l10n.bell),
            PxDsIcon(PxDsIcons.gear, semanticLabel: context.l10n.gear),
            PxDsIcon(PxDsIcons.trash, semanticLabel: context.l10n.trash),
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
      Demo(id: 'LAY-01', name: 'Box', children: [block(context.l10n.paddingSurfaceBorderAndRadius)]),
      Demo(id: 'LAY-02', name: 'Stack', children: [
        PxDsStack(children: [block(context.l10n.first), block(context.l10n.second)]),
        gap,
        PxDsStack.horizontal(wrap: true, children: [block(context.l10n.stackLeft), block(context.l10n.stackRight)]),
      ]),
      Demo(id: 'LAY-03', name: 'Grid', children: [
        PxDsGrid(children: [for (var i = 1; i <= 4; i++) PxDsGridItem(span: 6, child: block(context.l10n.cell(i)))]),
      ]),
      Demo(id: 'LAY-04', name: 'Container', children: [PxDsContainer(size: PxDsContainerSize.sm, child: block(context.l10n.keepsAReadingWidthCentred))]),
      Demo(id: 'LAY-05', name: 'Divider', children: [const PxDsDivider(), gap, PxDsDivider(label: context.l10n.orWord)]),
      Demo(id: 'LAY-08', name: 'Visually hidden', children: [
        Text(context.l10n.aScreenReaderReadsOneMore, style: bodyStyle(context)),
        PxDsVisuallyHidden(context.l10n.thisSentenceIsOnlyForScreen),
      ]),
    ];
  }
}
