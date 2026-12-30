// Feedback and status (FBK) and Overlays (OVL).
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';
import 'package:px_ds_example/catalog/refresh_demo.dart';

class FeedbackPage extends StatefulWidget {
  const FeedbackPage({super.key, required this.onReplayLaunch});

  /// Runs the app's launch animation again.
  final VoidCallback onReplayLaunch;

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
      title: context.l10n.deleteThisEntry,
      message: context.l10n.itIsMadeUpAndNothing,
      alert: true,
      actions: [
        Builder(builder: (context) => PxDsButton(label: context.l10n.keep, variant: PxDsButtonVariant.secondary, onPressed: () => Navigator.of(context).pop('kept'))),
        Builder(builder: (context) => PxDsButton(label: context.l10n.delete, variant: PxDsButtonVariant.danger, onPressed: () => Navigator.of(context).pop('deleted'))),
      ],
    );
    if (mounted) setState(() => _answer = answer);
  }

  @override
  Widget build(BuildContext context) => CatalogPage(
        title: context.l10n.feedback,
        child: PxDsTabs(
          label: context.l10n.feedbackCategories,
          initialIndex: _tab,
          onChanged: (i) => _tab = i,
          tabs: [
            PxDsTab(label: context.l10n.status, content: tabContent('status', _status())),
            PxDsTab(label: context.l10n.overlays, content: tabContent('overlays', _overlays(context))),
          ],
        ),
      );

  List<Widget> _status() => [
        Demo(id: 'FBK-01', name: 'Alert', children: [
          if (_failed)
            PxDsAlert(tone: PxDsAlertTone.danger, toneLabel: context.l10n.error, title: context.l10n.entryNotSaved, body: context.l10n.theConnectionDroppedYourEntryIs, actionLabel: context.l10n.tryAgain, onAction: () => setState(() => _failed = false))
          else
            PxDsAlert(tone: PxDsAlertTone.success, toneLabel: context.l10n.success, title: context.l10n.entrySaved),
          gap,
          PxDsAlert(tone: PxDsAlertTone.warning, toneLabel: context.l10n.warning, title: context.l10n.reminderOff, body: context.l10n.turnItOnInYourReminders),
          gap,
          PxDsAlert(tone: PxDsAlertTone.info, toneLabel: context.l10n.information, title: context.l10n.syntheticData, body: context.l10n.nothingOnThisScreenIsReal),
        ]),
        Demo(id: 'FBK-08', name: 'Empty state', children: [
          PxDsEmptyState(
            variant: PxDsEmptyStateVariant.noResults,
            title: _cleared ? context.l10n.searchCleared : context.l10n.noArticlesMatch,
            text: context.l10n.tryFewerWords,
            action: PxDsButton(label: context.l10n.clearTheSearch, variant: PxDsButtonVariant.secondary, onPressed: () => setState(() => _cleared = !_cleared)),
          ),
        ]),
        Demo(id: 'FBK-09', name: 'Launch animation', children: [
          PxDsButton(key: const Key('replay-launch'), label: context.l10n.replayLaunch, variant: PxDsButtonVariant.secondary, onPressed: widget.onReplayLaunch),
        ]),
        Demo(id: 'PAT-09', name: 'Pull to refresh', children: [
          PxDsButton(
            key: const Key('open-refresh-demo'),
            label: context.l10n.openRefreshDemo,
            variant: PxDsButtonVariant.secondary,
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const RefreshDemo())),
          ),
        ]),
      ];

  List<Widget> _overlays(BuildContext context) => [
        Demo(id: 'OVL-01', name: 'Dialog', children: [
          PxDsButton(key: const Key('open-dialog'), label: context.l10n.deleteEntry, variant: PxDsButtonVariant.secondary, onPressed: _ask),
          gap,
          Text(context.l10n.answer(_answer ?? 'none'), style: bodyStyle(context)),
        ]),
        Demo(id: 'OVL-02', name: 'Side drawer', children: [
          Builder(
            builder: (context) => PxDsButton(
              key: const Key('open-drawer'),
              label: context.l10n.showADrawer,
              variant: PxDsButtonVariant.secondary,
              onPressed: () => showPxDsDrawer<void>(
                context: context,
                title: context.l10n.demo,
                child: Padding(padding: const EdgeInsets.all(PxDsTokens.space4), child: Text(context.l10n.aMadeUpNote, style: bodyStyle(context))),
              ),
            ),
          ),
        ]),
      ];
}
