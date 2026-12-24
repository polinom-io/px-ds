import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'icon.dart';
import 'theme_access.dart';

/// The panel behind [PxDsDialog] and the date and time picker: a title with a close button, a body
/// that scrolls and the actions, which stay in view. Internal.
///
/// [fullScreen] fills the window inside the safe areas, with no edge, radius or shadow, and side
/// margins of space-3 instead of space-6.
class DialogPanel extends StatelessWidget {
  const DialogPanel({super.key, required this.title, required this.child, this.actions = const [], this.alert = false, this.fullScreen = false});

  final String title;
  final Widget child;
  final List<Widget> actions;
  final bool alert;
  final bool fullScreen;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final shadow = Theme.of(context).extension<PxDsElevation>()?.shadow4 ?? const <BoxShadow>[];
    const divider = BorderSide(width: PxDsTokens.borderWidthHairline);
    final rule = divider.copyWith(color: c.colorBorderSubtle);

    final side = fullScreen ? PxDsTokens.space3 : PxDsTokens.space6;

    final head = Container(
      decoration: BoxDecoration(border: Border(bottom: rule)),
      padding: EdgeInsets.fromLTRB(side, PxDsTokens.space4, alert ? side : PxDsTokens.space2, PxDsTokens.space4),
      child: Row(children: [
        Expanded(
          child: Semantics(
            header: true,
            child: Text(title, style: ds.type.textTitleMd.copyWith(color: c.colorTextDefault)),
          ),
        ),
        if (!alert)
          IconButton(
            tooltip: MaterialLocalizations.of(context).closeButtonTooltip,
            onPressed: () => Navigator.maybePop(context),
            style: IconButton.styleFrom(
              foregroundColor: c.colorTextDefault,
              minimumSize: const Size.square(PxDsTokens.sizeControlLg),
              shape: const RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(PxDsTokens.radiusMd))),
            ).copyWith(
              side: WidgetStateProperty.resolveWith((s) => s.contains(WidgetState.focused) ? BorderSide(color: c.colorFocusRing, width: PxDsTokens.borderWidthFocus) : BorderSide.none),
              overlayColor: WidgetStateProperty.resolveWith((s) {
                if (s.contains(WidgetState.pressed)) return c.colorTextDefault.withValues(alpha: PxDsTokens.opacityStatePressed);
                if (s.contains(WidgetState.hovered)) return c.colorTextDefault.withValues(alpha: PxDsTokens.opacityStateHover);
                return null;
              }),
            ),
            icon: PxDsIcon(PxDsIcons.x, size: PxDsTokens.sizeIconMd, color: c.colorTextDefault),
          ),
      ]),
    );

    final content = Flexible(
      fit: fullScreen ? FlexFit.tight : FlexFit.loose,
      child: SingleChildScrollView(
        padding: EdgeInsets.symmetric(horizontal: side, vertical: fullScreen ? PxDsTokens.space4 : PxDsTokens.space6),
        child: DefaultTextStyle.merge(
          style: ds.type.textBodyMd.copyWith(color: c.colorTextDefault),
          child: child,
        ),
      ),
    );

    final foot = actions.isEmpty
        ? null
        : Container(
            decoration: BoxDecoration(border: Border(top: rule)),
            padding: EdgeInsets.symmetric(horizontal: side, vertical: PxDsTokens.space4),
            child: OverflowBar(
              alignment: MainAxisAlignment.end,
              overflowAlignment: OverflowBarAlignment.end,
              spacing: PxDsTokens.space3,
              overflowSpacing: PxDsTokens.space2,
              children: actions,
            ),
          );

    final column = Column(
      mainAxisSize: fullScreen ? MainAxisSize.max : MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [head, content, if (foot != null) foot],
    );

    Widget named(Widget child) => Semantics(
          scopesRoute: true,
          namesRoute: true,
          explicitChildNodes: true,
          role: alert ? SemanticsRole.alertDialog : SemanticsRole.dialog,
          label: title,
          child: child,
        );

    if (fullScreen) {
      return named(Material(
        color: c.colorSurfaceOverlay,
        child: Padding(
          // Above the keyboard, so the actions stay in view while typing.
          padding: EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
          child: SafeArea(child: column),
        ),
      ));
    }

    return Dialog(
      backgroundColor: const Color(0x00000000),
      surfaceTintColor: const Color(0x00000000),
      shadowColor: const Color(0x00000000),
      elevation: 0,
      insetPadding: const EdgeInsets.all(PxDsTokens.space4),
      child: named(ConstrainedBox(
        // 560, as on the web package; there is no dialog-width token yet.
        constraints: const BoxConstraints(maxWidth: 560),
        child: DecoratedBox(
          decoration: BoxDecoration(
            color: c.colorSurfaceOverlay,
            borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusXl)),
            border: Border.all(color: c.colorBorderSubtle, width: PxDsTokens.borderWidthHairline),
            boxShadow: shadow,
          ),
          child: ClipRRect(borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusXl)), child: column),
        ),
      )),
    );
  }
}
