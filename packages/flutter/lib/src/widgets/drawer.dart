import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.g.dart';
import 'panel_close_button.dart';
import 'theme_access.dart';

/// The widest the panel gets, and the scrim it always leaves to tap; there are no tokens for them.
const double _maxWidth = 320;
const double _minScrim = 56;

/// Shows a [PxDsDrawer] as a modal route from the reading start and returns what it was closed
/// with: the value passed to `Navigator.pop`, or null when dismissed.
///
/// * Dismissed by the close button, the system back gesture, Esc and a tap on the backdrop.
/// * Focus moves into the panel and returns to what opened it when it closes.
/// * With the system's reduced motion it fades and does not move.
Future<T?> showPxDsDrawer<T>({required BuildContext context, required String title, required Widget child}) {
  final c = PxDsThemeData.of(context).colors;
  final navigator = Navigator.of(context, rootNavigator: true);
  final themes = InheritedTheme.capture(from: context, to: navigator.context);
  final still = MediaQuery.disableAnimationsOf(context);
  return navigator.push(RawDialogRoute<T>(
    barrierColor: c.colorScrim,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    transitionDuration: still ? PxDsTokens.motionDurationMedium : PxDsTokens.motionDurationSlow,
    pageBuilder: (context, _, _) => themes.wrap(Align(
      alignment: AlignmentDirectional.centerStart,
      child: PxDsDrawer(title: title, child: child),
    )),
    transitionBuilder: (context, animation, _, page) {
      final curved = CurvedAnimation(parent: animation, curve: PxDsTokens.motionEasingEnter, reverseCurve: PxDsTokens.motionEasingExit.flipped);
      if (still) return FadeTransition(opacity: curved, child: page);
      final from = Directionality.of(context) == TextDirection.rtl ? 1.0 : -1.0;
      return SlideTransition(position: Tween(begin: Offset(from * _maxWidth / MediaQuery.sizeOf(context).width, 0), end: Offset.zero).animate(curved), child: page);
    },
  ));
}

/// Drawer / Sheet (OVL-02), the side drawer variant: an app's menu. Usually shown with
/// [showPxDsDrawer]; the widget itself is the panel only.
///
/// [title] names the panel for screen readers. [child] is the menu; it scrolls when it is too tall.
class PxDsDrawer extends StatelessWidget {
  const PxDsDrawer({super.key, required this.title, required this.child});

  final String title;
  final Widget child;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final shadow = Theme.of(context).extension<PxDsElevation>()?.shadow4 ?? const <BoxShadow>[];
    final rule = BorderSide(color: c.colorBorderSubtle, width: PxDsTokens.borderWidthHairline);
    return Semantics(
      scopesRoute: true,
      namesRoute: true,
      explicitChildNodes: true,
      role: SemanticsRole.dialog,
      label: title,
      child: SizedBox(
        width: math.min(_maxWidth, MediaQuery.sizeOf(context).width - _minScrim),
        height: double.infinity,
        child: DecoratedBox(
          decoration: BoxDecoration(boxShadow: shadow),
          child: Material(
            color: c.colorSurfaceOverlay,
            shape: BorderDirectional(end: rule),
            child: SafeArea(
              child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Container(
                  decoration: BoxDecoration(border: Border(bottom: rule)),
                  padding: const EdgeInsetsDirectional.fromSTEB(PxDsTokens.space4, PxDsTokens.space2, PxDsTokens.space2, PxDsTokens.space2),
                  child: Row(children: [
                    Expanded(
                      child: Semantics(header: true, child: Text(title, style: ds.type.textTitleMd.copyWith(color: c.colorTextDefault))),
                    ),
                    const PanelCloseButton(),
                  ]),
                ),
                Expanded(
                  child: SingleChildScrollView(
                    padding: const EdgeInsets.all(PxDsTokens.space4),
                    child: DefaultTextStyle.merge(style: ds.type.textBodyMd.copyWith(color: c.colorTextDefault), child: child),
                  ),
                ),
              ]),
            ),
          ),
        ),
      ),
    );
  }
}
