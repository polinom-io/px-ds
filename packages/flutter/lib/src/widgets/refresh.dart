import 'package:flutter/semantics.dart';
import 'package:flutter/widgets.dart';
import 'package:material_ui/material_ui.dart' show RefreshIndicator, RefreshIndicatorState, RefreshIndicatorStatus, Theme;

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'icon.dart';
import 'theme_access.dart';

/// Pull to refresh (PAT-09): dragging [child] down from its top asks for its newest content.
///
/// The gesture is never the only way: give the screen a visible "Refresh" control that calls
/// [PxDsRefreshState.show] through a `GlobalKey<PxDsRefreshState>`. A short list needs
/// `AlwaysScrollableScrollPhysics` to be pulled.
class PxDsRefresh extends StatefulWidget {
  const PxDsRefresh({super.key, required this.onRefresh, required this.label, required this.doneLabel, required this.child});

  /// Ends when the new content is in. On failure, keep the content, show an alert and let the future fail.
  final Future<void> Function() onRefresh;

  /// Announced when the refresh starts, and the name of the indicator.
  final String label;

  /// Announced when [onRefresh] ends without an error.
  final String doneLabel;

  /// The scrolling list.
  final Widget child;

  @override
  State<PxDsRefresh> createState() => PxDsRefreshState();
}

class PxDsRefreshState extends State<PxDsRefresh> with SingleTickerProviderStateMixin {
  final _indicator = GlobalKey<RefreshIndicatorState>();
  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 1));
  bool _visible = false;

  /// Refreshes as a pull does. Does nothing while a refresh is running.
  Future<void> show() => _indicator.currentState!.show();

  @override
  void dispose() {
    _spin.dispose();
    super.dispose();
  }

  void _announce(String message) {
    if (!mounted || !MediaQuery.supportsAnnounceOf(context)) return;
    SemanticsService.sendAnnouncement(View.of(context), message, Directionality.of(context));
  }

  void _onStatus(RefreshIndicatorStatus? status) {
    final visible = status == RefreshIndicatorStatus.armed || status == RefreshIndicatorStatus.snap;
    if (status == RefreshIndicatorStatus.snap) _announce(widget.label);
    if (visible == _visible) return;
    setState(() => _visible = visible);
    if (visible && !MediaQuery.disableAnimationsOf(context)) {
      _spin.repeat();
    } else {
      _spin.stop();
    }
  }

  Future<void> _refresh() async {
    await widget.onRefresh();
    _announce(widget.doneLabel);
  }

  @override
  Widget build(BuildContext context) {
    final colors = PxDsThemeData.of(context).colors;
    final elevation = Theme.of(context).extension<PxDsElevation>()!;
    final still = MediaQuery.disableAnimationsOf(context);
    Widget icon = PxDsIcon(PxDsIcons.circleNotch, color: colors.colorActionPrimaryBg);
    if (!still) icon = RotationTransition(turns: _spin, child: icon);

    return Stack(children: [
      RefreshIndicator.noSpinner(key: _indicator, onRefresh: _refresh, onStatusChange: _onStatus, child: widget.child),
      Positioned(
        top: PxDsTokens.space3,
        left: 0,
        right: 0,
        child: AnimatedSwitcher(
          duration: still ? Duration.zero : PxDsTokens.motionDurationFast,
          transitionBuilder: (child, animation) => SlideTransition(
            position: Tween(begin: const Offset(0, -1), end: Offset.zero).animate(animation),
            child: FadeTransition(opacity: animation, child: child),
          ),
          child: !_visible
              ? const SizedBox.shrink()
              : Center(
                  key: const ValueKey('px-ds-refresh-indicator'),
                  child: Semantics(
                    label: widget.label,
                    child: DecoratedBox(
                      decoration: BoxDecoration(color: colors.colorSurfaceOverlay, shape: BoxShape.circle, boxShadow: elevation.shadow2),
                      child: Padding(padding: const EdgeInsets.all(PxDsTokens.space2), child: icon),
                    ),
                  ),
                ),
        ),
      ),
    ]);
  }
}
