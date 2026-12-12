import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import 'destination.dart';
import 'theme_access.dart';

/// Side navigation (NAV-02, rail): three to five top-level destinations for medium and expanded
/// windows.
///
/// * The rail is 80 wide at default text size and widens to fit its widest label at large text.
///   It does not look at the window: place it only on medium and expanded windows. On compact
///   windows use [PxDsBottomNavigation] with the same destinations.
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
  final List<PxDsDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Gets focus after a selection. Null: focus stays on the destination.
  final FocusNode? contentFocusNode;

  @override
  State<PxDsSideNavigation> createState() => _PxDsSideNavigationState();
}

class _PxDsSideNavigationState extends State<PxDsSideNavigation> {
  final _focus = DestinationFocus('PxDsSideNavigation');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _select(int i) {
    widget.onSelected(i);
    focusAfterSelection(widget.contentFocusNode);
  }

  @override
  Widget build(BuildContext context) {
    final c = PxDsThemeData.of(context).colors;
    final items = widget.destinations;
    _focus.sync(items.length, widget.selectedIndex);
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
            onKeyEvent: (_, event) => _focus.onKey(event, previous: LogicalKeyboardKey.arrowUp, next: LogicalKeyboardKey.arrowDown, selectedIndex: widget.selectedIndex),
            child: Semantics(
              role: SemanticsRole.list,
              container: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++)
                    DestinationItem(
                      key: items[i].key,
                      destination: items[i],
                      selected: i == widget.selectedIndex,
                      focusNode: _focus[i],
                      onSelect: () => _select(i),
                      mark: DestinationMark.start,
                      markKey: const Key('px-side-nav-mark'),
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
