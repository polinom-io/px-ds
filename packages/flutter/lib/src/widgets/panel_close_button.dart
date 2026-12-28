import 'package:material_ui/material_ui.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'icon.dart';
import 'theme_access.dart';

/// The close button of a modal panel: the dialog and the side drawer. Internal.
class PanelCloseButton extends StatelessWidget {
  const PanelCloseButton({super.key});

  @override
  Widget build(BuildContext context) {
    final c = PxDsThemeData.of(context).colors;
    return IconButton(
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
    );
  }
}
