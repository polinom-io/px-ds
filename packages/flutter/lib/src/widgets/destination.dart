// What Side navigation (NAV-02) and Bottom navigation (NAV-07) share: the destination model, one
// destination's widget and the roving focus. Only [PxDsDestination] is exported.
import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'icon.dart';
import 'theme_access.dart';

/// One destination of a [PxDsBottomNavigation] or a [PxDsSideNavigation]: a place in the app.
/// Give the same list to both and the app keeps its places when the window changes size.
class PxDsDestination {
  const PxDsDestination({this.key, required this.label, required this.icon, this.selectedIcon, this.badge, this.badgeLabel})
      : assert((badge == null) == (badgeLabel == null), 'A badge needs badgeLabel, and badgeLabel needs a badge');

  /// Passed to the destination's widget, for tests and for finding it in the tree.
  final Key? key;

  /// Visible text, always shown. One or two words naming a place ("Log", "History").
  final String label;
  final PxDsIconData icon;

  /// Drawn instead of [icon] while this destination is selected. Defaults to [icon]; the bar and
  /// the bold label mark the selection either way.
  final PxDsIconData? selectedIcon;

  /// Drawn at the top end corner of the icon, for a count or a dot. The consumer draws it and keeps
  /// it to the floors: 3:1 against the surface, and text of at least 16 pt if it has any.
  final Widget? badge;

  /// What [badge] means, read after [label] ("2 new").
  final String? badgeLabel;
}

/// The side of the screen a menu is on, in reading order: [end] is the right in left-to-right text.
enum PxDsSide { start, end }

/// Where the selected mark sits on a destination.
enum DestinationMark { start, top }

/// Focus of a list of destinations: one Tab stop, at the selected one; keys move between them
/// without selecting.
class DestinationFocus {
  DestinationFocus(this.debugName);

  final String debugName;
  var _nodes = <FocusNode>[];

  FocusNode operator [](int i) => _nodes[i];

  /// Call from build: keeps one node per destination and only the selected one in Tab order.
  void sync(int count, int selectedIndex) {
    if (_nodes.length != count) {
      dispose();
      _nodes = [for (var i = 0; i < count; i++) FocusNode(debugLabel: '$debugName item $i')];
    }
    for (var i = 0; i < count; i++) {
      _nodes[i].skipTraversal = i != selectedIndex;
    }
  }

  KeyEventResult onKey(KeyEvent event, {required LogicalKeyboardKey previous, required LogicalKeyboardKey next, required int selectedIndex}) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final n = _nodes.length;
    final focused = _nodes.indexWhere((x) => x.hasFocus);
    final from = focused < 0 ? selectedIndex : focused;
    final key = event.logicalKey;
    final int target;
    if (key == next) {
      target = (from + 1) % n;
    } else if (key == previous) {
      target = (from - 1 + n) % n;
    } else if (key == LogicalKeyboardKey.home) {
      target = 0;
    } else if (key == LogicalKeyboardKey.end) {
      target = n - 1;
    } else {
      return KeyEventResult.ignored;
    }
    _nodes[target].requestFocus();
    return KeyEventResult.handled;
  }

  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    _nodes = [];
  }
}

/// Moves focus to [target] once the screen for the new selection is built.
void focusAfterSelection(FocusNode? target) {
  if (target == null) return;
  WidgetsBinding.instance.addPostFrameCallback((_) {
    if (target.context != null) target.requestFocus();
  });
}

/// The label style of a selected destination, the widest form a label takes.
TextStyle destinationLabelStyle(BuildContext context, {required bool selected}) {
  // body-md, not label-md: text is at least 16 pt.
  final base = PxDsThemeData.of(context).type.textBodyMd;
  return selected ? base.copyWith(fontWeight: FontWeight.w700) : base;
}

/// An icon over a visible label, at least 48 tall, as one semantics node.
class DestinationItem extends StatefulWidget {
  const DestinationItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.focusNode,
    required this.onSelect,
    required this.mark,
    required this.markKey,
    this.inList = true,
    this.extended = false,
    this.side = PxDsSide.start,
  });

  final PxDsDestination destination;
  final bool selected;
  final FocusNode focusNode;
  final VoidCallback onSelect;
  final DestinationMark mark;
  final Key markKey;

  /// Whether it is one of a list of destinations.
  final bool inList;

  /// The label beside the icon instead of under it.
  final bool extended;

  /// The side its menu is on: at the end, the extended form and the mark mirror.
  final PxDsSide side;

  @override
  State<DestinationItem> createState() => _DestinationItemState();
}

class _DestinationItemState extends State<DestinationItem> {
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final c = PxDsThemeData.of(context).colors;
    final d = widget.destination;
    final selected = widget.selected;
    final color = selected ? c.colorActionPrimaryFg : c.colorTextMuted;
    final icon = PxDsIcon(
      selected ? (d.selectedIcon ?? d.icon) : d.icon,
      size: PxDsTokens.sizeIconLg,
      color: color,
    );
    final bar = DecoratedBox(
      key: widget.markKey,
      decoration: BoxDecoration(
        color: c.colorActionPrimaryFg,
        borderRadius: const BorderRadius.all(
          Radius.circular(PxDsTokens.radiusFull),
        ),
      ),
    );
    return Semantics(
      role: widget.inList ? SemanticsRole.listItem : SemanticsRole.none,
      selected: selected,
      container: !widget.inList,
      label: d.badgeLabel == null ? d.label : '${d.label}, ${d.badgeLabel}',
      // One node for the item: its label, state and tap, so screen readers read it once.
      excludeSemantics: true,
      focusable: true,
      focused: _focused,
      onTap: widget.onSelect,
      onFocus: widget.focusNode.requestFocus,
      child: Material(
        type: MaterialType.transparency,
        child: InkWell(
          focusNode: widget.focusNode,
          onFocusChange: (f) => setState(() => _focused = f),
          onTap: widget.onSelect,
          borderRadius: const BorderRadius.all(
            Radius.circular(PxDsTokens.radiusMd),
          ),
          hoverColor: c.colorTextDefault.withValues(
            alpha: PxDsTokens.opacityStateHover,
          ),
          focusColor: Colors.transparent,
          splashFactory: MediaQuery.disableAnimationsOf(context)
              ? NoSplash.splashFactory
              : null,
          child: Stack(
            children: [
              Container(
                width: double.infinity,
                constraints: const BoxConstraints(
                  minHeight: PxDsTokens.sizeControlLg,
                ),
                padding: EdgeInsets.symmetric(
                  horizontal: widget.extended
                      ? PxDsTokens.space3
                      : (widget.mark == DestinationMark.start
                            ? 0
                            : PxDsTokens.space1),
                  vertical: PxDsTokens.space2,
                ),
                decoration: BoxDecoration(
                  color: selected ? c.colorActionPrimaryBg : null,
                  borderRadius: const BorderRadius.all(
                    Radius.circular(PxDsTokens.radiusMd),
                  ),
                  border: _focused
                      // On the filled item the ring takes the text's colour, which reads on the fill.
                      ? Border.all(
                          color: selected
                              ? c.colorActionPrimaryFg
                              : c.colorFocusRing,
                          width: PxDsTokens.borderWidthFocus,
                        )
                      : null,
                ),
                child: Flex(
                  direction: widget.extended ? Axis.horizontal : Axis.vertical,
                  // At the end side the row runs the other way: icon at the outer edge.
                  textDirection: widget.extended && widget.side == PxDsSide.end
                      ? (Directionality.of(context) == TextDirection.ltr
                            ? TextDirection.rtl
                            : TextDirection.ltr)
                      : null,
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: widget.extended
                      ? MainAxisAlignment.start
                      : MainAxisAlignment.center,
                  children: [
                    if (d.badge == null)
                      icon
                    else
                      Stack(
                        clipBehavior: Clip.none,
                        children: [
                          icon,
                          PositionedDirectional(top: -PxDsTokens.space1, start: PxDsTokens.sizeIconLg - PxDsTokens.space2, child: d.badge!),
                        ],
                      ),
                    SizedBox(
                      width: widget.extended ? PxDsTokens.space3 : 0,
                      height: widget.extended ? 0 : PxDsTokens.space1,
                    ),
                    Flexible(
                      fit: FlexFit.loose,
                      child: Text(
                        d.label,
                        textAlign: !widget.extended
                            ? TextAlign.center
                            : widget.side == PxDsSide.end
                            ? TextAlign.end
                            : TextAlign.start,
                        style: destinationLabelStyle(
                          context,
                          selected: selected,
                        ).copyWith(color: color),
                      ),
                    ),
                  ],
                ),
              ),
              if (selected)
                switch (widget.mark) {
                  DestinationMark.start => PositionedDirectional(
                    start: widget.side == PxDsSide.start ? 0 : null,
                    end: widget.side == PxDsSide.end ? 0 : null,
                    top: PxDsTokens.space2,
                    bottom: PxDsTokens.space2,
                    width: PxDsTokens.space1,
                    child: bar,
                  ),
                  DestinationMark.top => Positioned(
                    top: 0,
                    left: PxDsTokens.space2,
                    right: PxDsTokens.space2,
                    height: PxDsTokens.space1,
                    child: bar,
                  ),
                },
            ],
          ),
        ),
      ),
    );
  }
}
