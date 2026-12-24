import 'package:flutter/widgets.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'icon.dart';
import 'press_target.dart';
import 'selection_row.dart';
import 'theme_access.dart';

/// List row (DSP-03): one entry of a list, with a title and optional details. The whole row is one
/// button.
///
/// * [onTap] null makes it static text. [enabled] false keeps it a button that cannot be used now.
/// * One action per row: put no button, switch or link inside it.
/// * Screen readers hear [title], [subtitle] and [value] as one name, or [semanticLabel] instead.
///   [leading] is decoration and is not read.
/// * Text wraps and is never cut. A [value] that needs more than half of the space for text goes
///   under the title and subtitle.
/// * It draws no divider. Put a `PxDsDivider` between rows, for example with `ListView.separated`.
class PxDsListRow extends StatefulWidget {
  const PxDsListRow({
    super.key,
    required this.title,
    this.subtitle,
    this.value,
    this.leading,
    this.onTap,
    this.enabled = true,
    this.showCaret = true,
    this.semanticLabel,
  });

  final String title;
  final String? subtitle;

  /// A short text at the end, already formatted: "6.25", "On".
  final String? value;

  /// A small picture before the text, such as an icon or a flag.
  final Widget? leading;
  final VoidCallback? onTap;
  final bool enabled;

  /// The arrow that says the row opens something. Hide it when the row does something else. A
  /// static row never has one.
  final bool showCaret;
  final String? semanticLabel;

  @override
  State<PxDsListRow> createState() => _PxDsListRowState();
}

class _PxDsListRowState extends State<PxDsListRow> {
  final _focus = FocusNode(debugLabel: 'PxDsListRow');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final button = widget.onTap != null;
    final onTap = widget.enabled ? widget.onTap : null;
    final subtitle = widget.subtitle;
    final value = widget.value;
    final valueStyle = ds.type.textBodyMd.copyWith(color: c.colorTextDefault);

    Widget text(Color muted) => LayoutBuilder(builder: (context, constraints) {
      final valueBelow = value != null && _width(context, value, valueStyle) > constraints.maxWidth / 2;
      final column = Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        Text(widget.title, style: ds.type.textTitleSm.copyWith(color: c.colorTextDefault)),
        if (subtitle != null) Text(subtitle, style: ds.type.textBodyMd.copyWith(color: muted)),
        if (valueBelow) Text(value, style: valueStyle),
      ]);
      if (value == null || valueBelow) return column;
      return Row(children: [
        Expanded(child: column),
        const SizedBox(width: PxDsTokens.space3),
        Text(value, style: valueStyle),
      ]);
    });

    Widget content(Color muted) => ConstrainedBox(
          constraints: const BoxConstraints(minHeight: PxDsTokens.sizeControlLg),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space4, vertical: PxDsTokens.space3),
            child: Row(children: [
              if (widget.leading != null) ...[
                IconTheme.merge(data: IconThemeData(color: c.colorTextDefault, size: PxDsTokens.sizeIconLg), child: widget.leading!),
                const SizedBox(width: PxDsTokens.space3),
              ],
              Expanded(child: text(muted)),
              if (button && widget.showCaret) ...[
                const SizedBox(width: PxDsTokens.space3),
                PxDsIcon(
                  Directionality.of(context) == TextDirection.rtl ? PxDsIcons.caretLeft : PxDsIcons.caretRight,
                  key: const Key('px-list-row-caret'),
                  size: PxDsTokens.sizeIconMd,
                  color: muted,
                ),
              ],
            ]),
          ),
        );

    final label = widget.semanticLabel ?? [widget.title, subtitle, value].whereType<String>().join(', ');
    if (!button) return Semantics(container: true, excludeSemantics: true, label: label, child: content(c.colorTextMuted));

    const shape = BorderRadius.all(Radius.circular(PxDsTokens.radiusMd));
    final row = PressTarget(
      onTap: onTap,
      focusNode: _focus,
      builder: (states) {
        // Muted text is below 7:1 over a state layer, so it takes the main colour there.
        final layered = states.contains(WidgetState.hovered) || states.contains(WidgetState.pressed);
        return Stack(children: [
          DecoratedBox(
            decoration: BoxDecoration(borderRadius: shape, color: pxDsStateLayer(states, c.colorTextDefault)),
            child: content(layered ? c.colorTextDefault : c.colorTextMuted),
          ),
          // Inside the row, so the edge of a scrolling list does not cut it.
          if (states.contains(WidgetState.focused))
            Positioned.fill(
              child: IgnorePointer(
                child: DecoratedBox(
                  key: const Key('px-list-row-focus'),
                  decoration: BoxDecoration(borderRadius: shape, border: Border.all(color: c.colorFocusRing, width: PxDsTokens.borderWidthFocus)),
                ),
              ),
            ),
        ]);
      },
    );
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, child) => Semantics(
        container: true,
        excludeSemantics: true,
        button: true,
        enabled: widget.enabled,
        focusable: widget.enabled,
        focused: widget.enabled ? _focus.hasFocus : null,
        label: label,
        onTap: onTap,
        onFocus: widget.enabled ? _focus.requestFocus : null,
        child: child,
      ),
      child: widget.enabled ? row : Opacity(opacity: PxDsTokens.opacityDisabled, child: row),
    );
  }

  static double _width(BuildContext context, String text, TextStyle style) {
    final painter = TextPainter(
      text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
      textDirection: Directionality.of(context),
      textScaler: MediaQuery.textScalerOf(context),
    )..layout();
    final width = painter.width;
    painter.dispose();
    return width;
  }
}
