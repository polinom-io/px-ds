import 'dart:ui' show SemanticsRole;

import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';

import '../tokens/tokens.g.dart';
import 'destination.dart';

/// The narrowest the extended form gets; there is no token for it.
const double _extendedWidth = 200;

/// Side navigation (NAV-02, rail): two to five top-level destinations for medium and expanded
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
    this.extended = false,
    this.side = PxDsSide.start,
  }) : assert(
         destinations.length >= 2 && destinations.length <= 5,
         'Side navigation takes two to five destinations',
       ),
       assert(
         selectedIndex == null ||
             (selectedIndex >= 0 && selectedIndex < destinations.length),
         'selectedIndex is out of range',
       );

  /// Accessible name of the rail, e.g. "Main".
  final String label;
  final List<PxDsDestination> destinations;

  /// Null while the screen shown is none of them, such as settings; Tab then enters at the first.
  final int? selectedIndex;
  final ValueChanged<int> onSelected;

  /// Gets focus after a selection. Null: focus stays on the destination.
  final FocusNode? contentFocusNode;

  /// The full form: each label beside its icon, as blocks, in a panel at least 200 wide.
  final bool extended;

  /// The side of the screen it is on.
  final PxDsSide side;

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

  /// Space around a block, so two never touch.
  Widget _spaced(Widget item) => Padding(
    padding: const EdgeInsets.symmetric(
      horizontal: PxDsTokens.space1,
      vertical: PxDsTokens.space1 / 2,
    ),
    child: item,
  );

  @override
  Widget build(BuildContext context) {
    final items = widget.destinations;
    _focus.sync(items.length, widget.selectedIndex ?? 0);
    return Semantics(
      role: SemanticsRole.navigation,
      label: widget.label,
      container: true,
      // No background of its own: it takes the screen's, or the drawer panel's.
      child: ConstrainedBox(
        constraints: BoxConstraints(
          minWidth: widget.extended ? _extendedWidth : 80,
        ),
        child: IntrinsicWidth(
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) => _focus.onKey(
              event,
              previous: LogicalKeyboardKey.arrowUp,
              next: LogicalKeyboardKey.arrowDown,
              selectedIndex: widget.selectedIndex ?? 0,
            ),
            child: Semantics(
              role: SemanticsRole.list,
              container: true,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  for (var i = 0; i < items.length; i++)
                    _spaced(
                      DestinationItem(
                        key: items[i].key,
                        destination: items[i],
                        selected: i == widget.selectedIndex,
                        focusNode: _focus[i],
                        onSelect: () => _select(i),
                        extended: widget.extended,
                        mark: DestinationMark.start,
                        markKey: const Key('px-side-nav-mark'),
                        side: widget.side,
                      ),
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

/// An action at the foot of a side navigation, drawn like a destination: Settings (PAT-10).
///
/// It is not one of the destinations, so it has a Tab stop of its own. [selected] marks it while
/// its screen is the one shown.
class PxDsSideNavigationAction extends StatefulWidget {
  const PxDsSideNavigationAction({
    super.key,
    required this.destination,
    required this.onPressed,
    this.selected = false,
    this.extended = false,
    this.side = PxDsSide.start,
  });

  final PxDsDestination destination;
  final VoidCallback onPressed;
  final bool selected;

  /// As [PxDsSideNavigation.extended].
  final bool extended;

  /// As [PxDsSideNavigation.side].
  final PxDsSide side;

  @override
  State<PxDsSideNavigationAction> createState() =>
      _PxDsSideNavigationActionState();
}

class _PxDsSideNavigationActionState extends State<PxDsSideNavigationAction> {
  final _focus = FocusNode(debugLabel: 'PxDsSideNavigationAction');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) => ConstrainedBox(
    constraints: BoxConstraints(
      minWidth: widget.extended ? _extendedWidth : 80,
    ),
    child: IntrinsicWidth(
      child: Padding(
        padding: const EdgeInsets.symmetric(
          horizontal: PxDsTokens.space1,
          vertical: PxDsTokens.space1 / 2,
        ),
        child: DestinationItem(
          side: widget.side,
          extended: widget.extended,
          inList: false,
          destination: widget.destination,
          selected: widget.selected,
          focusNode: _focus,
          onSelect: widget.onPressed,
          mark: DestinationMark.start,
          markKey: const Key('px-side-nav-mark'),
        ),
      ),
    ),
  );
}
