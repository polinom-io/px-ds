import 'package:material_ui/material_ui.dart';

import '../flags/flags.g.dart';
import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'destination.dart';
import 'flag.dart';
import 'icon.dart';
import 'text_width.dart';
import 'theme_access.dart';

/// The language a [PxDsAppBar] offers to change to.
class PxDsAppBarLanguage {
  const PxDsAppBarLanguage({required this.code, required this.name, required this.onPressed, this.flag});

  /// Visible short code ("EN").
  final String code;

  /// The language's own name ("English"), read after the code.
  final String name;
  final VoidCallback onPressed;

  /// Decorative, beside the code.
  final PxDsFlagData? flag;
}

/// Top bar / Header (NAV-01), the app bar variant: a menu button, the app's name, and the language
/// and dark mode controls.
///
/// * Each control appears only when its callback is given. The app owns the mode and the language.
/// * When the name does not fit beside the controls (large text), it takes its own row.
/// * Put it first in the screen's body: its height grows with the text, so it is not a
///   `PreferredSizeWidget` for `Scaffold.appBar`. It keeps clear of the system area itself.
class PxDsAppBar extends StatelessWidget {
  const PxDsAppBar({
    super.key,
    required this.title,
    this.onMenu,
    this.menuLabel,
    this.language,
    this.darkMode = false,
    this.onDarkModeChanged,
    this.darkModeLabel,
    this.menuSide = PxDsSide.start,
  })  : assert((onMenu == null) == (menuLabel == null), 'onMenu and menuLabel go together'),
        assert((onDarkModeChanged == null) == (darkModeLabel == null), 'onDarkModeChanged and darkModeLabel go together');

  final String title;
  final VoidCallback? onMenu;
  final String? menuLabel;
  final PxDsAppBarLanguage? language;
  final bool darkMode;
  final ValueChanged<bool>? onDarkModeChanged;
  final String? darkModeLabel;

  /// Where the menu button is: the side the menu opens on.
  final PxDsSide menuSide;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final titleStyle = ds.type.textTitleMd.copyWith(color: c.colorTextDefault);
    final codeStyle = ds.type.textLabelMd.copyWith(color: c.colorTextDefault);
    final lang = language;
    final toggle = onDarkModeChanged;

    final menu = onMenu == null
        ? null
        : _BarButton(key: const Key('px-app-bar-menu'), label: menuLabel!, onPressed: onMenu!, child: PxDsIcon(PxDsIcons.list, size: PxDsTokens.sizeIconLg, color: c.colorTextDefault));
    final controls = [
      if (lang != null)
        _BarButton(
          key: const Key('px-app-bar-language'),
          label: '${lang.code}, ${lang.name}',
          onPressed: lang.onPressed,
          child: Row(mainAxisSize: MainAxisSize.min, children: [
            if (lang.flag != null) ...[PxDsFlag(lang.flag!), const SizedBox(width: PxDsTokens.space2)],
            Text(lang.code, style: codeStyle),
          ]),
        ),
      if (toggle != null)
        _BarButton(
          key: const Key('px-app-bar-dark'),
          label: darkModeLabel!,
          toggled: darkMode,
          onPressed: () => toggle(!darkMode),
          child: PxDsIcon(darkMode ? PxDsIcons.sun : PxDsIcons.moon, size: PxDsTokens.sizeIconLg, color: c.colorTextDefault),
        ),
    ];
    final name = Semantics(header: true, child: Text(title, style: titleStyle));

    return DecoratedBox(
      decoration: BoxDecoration(
        color: c.colorSurfaceSunken,
        border: Border(bottom: BorderSide(color: c.colorBorderControl, width: PxDsTokens.borderWidthHairline)),
      ),
      child: Material(
        type: MaterialType.transparency,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: const EdgeInsets.all(PxDsTokens.space1),
            child: LayoutBuilder(builder: (context, box) {
              // What the buttons take: each at least 48, the language one as wide as its content.
              var taken = (menu == null ? 0.0 : PxDsTokens.sizeControlLg) + (toggle == null ? 0.0 : PxDsTokens.sizeControlLg);
              if (lang != null) {
                final flag = lang.flag == null ? 0.0 : 16 * PxDsFlagData.viewBox.aspectRatio + PxDsTokens.space2;
                final content = pxDsTextWidth(context, lang.code, codeStyle) + flag + PxDsTokens.space2 * 2;
                taken += content > PxDsTokens.sizeControlLg ? content : PxDsTokens.sizeControlLg;
              }
              final atStart = menuSide == PxDsSide.start;
              final lead = menu == null || !atStart ? PxDsTokens.space3 : PxDsTokens.space2;
              final fits = pxDsTextWidth(context, title, titleStyle) + lead + taken <= box.maxWidth;
              if (fits) {
                return Row(children: [
                  if (menu != null && atStart) menu,
                  Expanded(child: Padding(padding: EdgeInsetsDirectional.only(start: lead), child: name)),
                  ...controls,
                  if (menu != null && !atStart) menu,
                ]);
              }
              return Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                Row(children: [if (menu != null && atStart) menu, const Spacer(), ...controls, if (menu != null && !atStart) menu]),
                Padding(padding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space3, vertical: PxDsTokens.space2), child: name),
              ]);
            }),
          ),
        ),
      ),
    );
  }
}

/// A button of the bar: at least 48 by 48, one semantics node, a ring when focused.
class _BarButton extends StatefulWidget {
  const _BarButton({super.key, required this.label, required this.onPressed, required this.child, this.toggled});

  final String label;
  final VoidCallback onPressed;
  final Widget child;

  /// Set on a toggle: whether it is on.
  final bool? toggled;

  @override
  State<_BarButton> createState() => _BarButtonState();
}

class _BarButtonState extends State<_BarButton> {
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = PxDsThemeData.of(context).colors;
    const radius = BorderRadius.all(Radius.circular(PxDsTokens.radiusMd));
    return Semantics(
      container: true,
      button: true,
      toggled: widget.toggled,
      label: widget.label,
      excludeSemantics: true,
      focusable: true,
      focused: _focused,
      onTap: widget.onPressed,
      child: InkWell(
        onTap: widget.onPressed,
        onFocusChange: (f) => setState(() => _focused = f),
        borderRadius: radius,
        hoverColor: c.colorTextDefault.withValues(alpha: PxDsTokens.opacityStateHover),
        splashFactory: MediaQuery.disableAnimationsOf(context) ? NoSplash.splashFactory : null,
        child: Container(
          constraints: const BoxConstraints(minWidth: PxDsTokens.sizeControlLg, minHeight: PxDsTokens.sizeControlLg),
          padding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space2),
          decoration: BoxDecoration(borderRadius: radius, border: _focused ? Border.all(color: c.colorFocusRing, width: PxDsTokens.borderWidthFocus) : null),
          child: Center(widthFactor: 1, heightFactor: 1, child: widget.child),
        ),
      ),
    );
  }
}
