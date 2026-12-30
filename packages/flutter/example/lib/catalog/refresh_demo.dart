// PAT-09 on a whole screen, so the pull can be tried as in an app.
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';

class RefreshDemo extends StatefulWidget {
  const RefreshDemo({super.key});

  @override
  State<RefreshDemo> createState() => _RefreshDemoState();
}

class _RefreshDemoState extends State<RefreshDemo> {
  final _refresh = GlobalKey<PxDsRefreshState>();
  var _entries = 20;

  /// Adds a made-up entry, so the refresh is visible.
  Future<void> _load() async {
    await Future<void>.delayed(const Duration(seconds: 2));
    if (mounted) setState(() => _entries++);
  }

  @override
  Widget build(BuildContext context) => FullScreen(
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          Padding(
            padding: const EdgeInsets.all(PxDsTokens.space3),
            child: Wrap(alignment: WrapAlignment.spaceBetween, spacing: PxDsTokens.space3, runSpacing: PxDsTokens.space2, children: [
              IntrinsicWidth(child: backButton(context)),
              // The alternative to the gesture, for those who cannot drag (PAT-09).
              PxDsButton(key: const Key('refresh-action'), label: context.l10n.refresh, variant: PxDsButtonVariant.ghost, onPressed: () => _refresh.currentState!.show()),
            ]),
          ),
          Expanded(
            child: PxDsRefresh(
              key: _refresh,
              label: context.l10n.refreshing,
              doneLabel: context.l10n.listUpdated,
              onRefresh: _load,
              child: ListView.builder(
                physics: const AlwaysScrollableScrollPhysics(),
                padding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space3),
                itemCount: _entries,
                itemBuilder: (context, i) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: PxDsTokens.space3),
                  child: Text(context.l10n.madeUpEntry(_entries - i), style: bodyStyle(context)),
                ),
              ),
            ),
          ),
        ]),
      );
}
