import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'icon.dart';
import 'theme_access.dart';

/// One destination of a [PxDsSideNavigation]: a place in the app.
class PxDsSideDestination {
  const PxDsSideDestination({this.key, required this.label, required this.icon, this.selectedIcon});

  /// Passed to the destination's widget, for tests and for finding it in the tree.
  final Key? key;

  /// Visible text, always shown. One or two words naming a place ("Log", "History").
  final String label;
  final PxDsIconData icon;

  /// Drawn instead of [icon] while this destination is selected. Defaults to [icon]; the bar and
  /// the bold label mark the selection either way.
  final PxDsIconData? selectedIcon;
}

/// Side navigation (NAV-02, rail): three to five top-level destinations for medium and expanded
/// windows.
///
/// * The rail is 80 wide at default text size and widens to fit its widest label at large text.
///   It does not look at the window: place it only on medium and expanded windows. On compact
///   windows use a bottom bar.
/// * Each destination is an icon over a visible label, at least 48 tall. The selected one has a
///   4 wide bar at the reading-start edge, a bold label and its filled icon when it has one.
/// * One Tab stop for the rail, at the selected item. Up and Down move focus (wrapping), Home and
///   End go to the ends; moving focus does not select. Enter and Space select.
/// * The consumer owns [selectedIndex]. After a selection focus moves to [contentFocusNode] when
///   given, so a keyboard or screen reader user lands on the heading of the new content.
/// * Screen readers hear a navigation landmark named [label] and each destination as a list item,
///   selected or not, so the platform can say its place ("1 of 4").
class PxDsSideNavigation extends StatefulWidget {
  PxDsSideNavigation({
    super.key,
    required this.label,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.contentFocusNode,
  })  : assert(destinations.length >= 3 && destinations.length <= 5, 'Side navigation takes three to five destinations'),
        assert(selectedIndex >= 0 && selectedIndex < destinations.length, 'selectedIndex is out of range');

  /// Accessible name of the rail, e.g. "Main".
  final String label;
  final List<PxDsSideDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Gets focus after a selection. Null: focus stays on the destination.
  final FocusNode? contentFocusNode;

  @override
  State<PxDsSideNavigation> createState() => _PxDsSideNavigationState();
}

class _PxDsSideNavigationState extends State<PxDsSideNavigation> {
  late List<FocusNode> _nodes = _makeNodes(widget.destinations.length);

  List<FocusNode> _makeNodes(int n) => [for (var i = 0; i < n; i++) FocusNode(debugLabel: 'PxDsSideNavigation item $i')];

  @override
  void didUpdateWidget(PxDsSideNavigation old) {
    super.didUpdateWidget(old);
    if (old.destinations.length != widget.destinations.length) {
      for (final n in _nodes) {
        n.dispose();
      }
      _nodes = _makeNodes(widget.destinations.length);
    }
  }

  @override
  void dispose() {
    for (final n in _nodes) {
      n.dispose();
    }
    super.dispose();
  }

  void _select(int i) {
    widget.onSelected(i);
    final target = widget.contentFocusNode;
    if (target != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (target.context != null) target.requestFocus();
      });
    }
  }

  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    if (event is KeyUpEvent) return KeyEventResult.ignored;
    final n = _nodes.length;
    final focused = _nodes.indexWhere((x) => x.hasFocus);
    final from = focused < 0 ? widget.selectedIndex : focused;
    final key = event.logicalKey;
    final int target;
    if (key == LogicalKeyboardKey.arrowDown) {
      target = (from + 1) % n;
    } else if (key == LogicalKeyboardKey.arrowUp) {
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

  @override
  Widget build(BuildContext context) {
    final c = PxDsThemeData.of(context).colors;
    final items = widget.destinations;
    // Roving focus: only the selected item is reached by Tab; the arrows reach the others.
    for (var i = 0; i < _nodes.length; i++) {
      _nodes[i].skipTraversal = i != widget.selectedIndex;
    }
    return Semantics(
      role: SemanticsRole.navigation,
      label: widget.label,
      container: true,
      child: Container(
        color: c.colorSurfaceSunken,
        constraints: const BoxConstraints(minWidth: 80),
        child: IntrinsicWidth(
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: _onKey,
            child: Semantics(
              role: SemanticsRole.list,
              container: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++)
                    _Item(
                      key: items[i].key,
                      destination: items[i],
                      selected: i == widget.selectedIndex,
                      focusNode: _nodes[i],
                      onSelect: () => _select(i),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _Item extends StatefulWidget {
  const _Item({super.key, required this.destination, required this.selected, required this.focusNode, required this.onSelect});

  final PxDsSideDestination destination;
  final bool selected;
  final FocusNode focusNode;
  final VoidCallback onSelect;

  @override
  State<_Item> createState() => _ItemState();
}

class _ItemState extends State<_Item> {
  var _focused = false;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final d = widget.destination;
    final selected = widget.selected;
    final color = selected ? c.colorTextDefault : c.colorTextMuted;
    // body-md, not label-md: text is at least 16 pt.
    final base = ds.type.textBodyMd;
    return Semantics(
      role: SemanticsRole.listItem,
      selected: selected,
      label: d.label,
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
          borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)),
          hoverColor: c.colorTextDefault.withValues(alpha: PxDsTokens.opacityStateHover),
          child: Stack(
            children: [
              Container(
                constraints: const BoxConstraints(minHeight: PxDsTokens.sizeControlLg),
                padding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space1, vertical: PxDsTokens.space2),
                decoration: BoxDecoration(
                  borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)),
                  border: _focused ? Border.all(color: c.colorFocusRing, width: PxDsTokens.borderWidthFocus) : null,
                ),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    PxDsIcon(selected ? (d.selectedIcon ?? d.icon) : d.icon, size: PxDsTokens.sizeIconLg, color: color),
                    const SizedBox(height: PxDsTokens.space1),
                    Text(
                      d.label,
                      textAlign: TextAlign.center,
                      style: base.copyWith(color: color, fontWeight: selected ? FontWeight.w700 : null),
                    ),
                  ],
                ),
              ),
              if (selected)
                PositionedDirectional(
                  start: 0,
                  top: PxDsTokens.space2,
                  bottom: PxDsTokens.space2,
                  width: PxDsTokens.space1,
                  child: DecoratedBox(
                    key: const Key('px-side-nav-mark'),
                    decoration: BoxDecoration(color: c.colorActionPrimaryBg, borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusFull))),
                  ),
                ),
            ],
          ),
        ),
      ),
    );
  }
}
