import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.g.dart';
import 'destination.dart';
import 'theme_access.dart';

/// Bottom navigation (NAV-07): two to five top-level destinations for compact windows.
///
/// * Place it in `Scaffold.bottomNavigationBar`. It takes the full width and stays above the
///   system area. It does not look at the window: on medium and expanded windows use
///   [PxDsSideNavigation] with the same destinations.
/// * Each destination is an icon over a visible label, at least 48 tall. The selected one has a
///   4 tall bar at its top, a bold label and its filled icon when it has one.
/// * The destinations share one row. When a label does not fit its share of the width (large text,
///   narrow window) the bar takes more rows, so no word is broken or clipped.
/// * One Tab stop for the bar, at the selected item. Left and Right move focus (wrapping, mirrored
///   in right-to-left), Home and End go to the ends; moving focus does not select. Enter and Space
///   select.
/// * The consumer owns [selectedIndex]. After a selection focus moves to [contentFocusNode] when
///   given, so a keyboard or screen reader user lands on the heading of the new content.
/// * Screen readers hear a navigation landmark named [label] and each destination as a list item,
///   selected or not, so the platform can say its place ("1 of 4").
class PxDsBottomNavigation extends StatefulWidget {
  PxDsBottomNavigation({
    super.key,
    required this.label,
    required this.destinations,
    required this.selectedIndex,
    required this.onSelected,
    this.contentFocusNode,
  })  : assert(destinations.length >= 2 && destinations.length <= 5, 'Bottom navigation takes two to five destinations'),
        assert(selectedIndex >= 0 && selectedIndex < destinations.length, 'selectedIndex is out of range');

  /// Accessible name of the bar, e.g. "Main".
  final String label;
  /// Two to five places.
  final List<PxDsDestination> destinations;
  final int selectedIndex;
  final ValueChanged<int> onSelected;

  /// Gets focus after a selection. Null: focus stays on the destination.
  final FocusNode? contentFocusNode;

  @override
  State<PxDsBottomNavigation> createState() => _PxDsBottomNavigationState();
}

class _PxDsBottomNavigationState extends State<PxDsBottomNavigation> {
  final _focus = DestinationFocus('PxDsBottomNavigation');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  void _select(int i) {
    widget.onSelected(i);
    focusAfterSelection(widget.contentFocusNode);
  }

  /// Destinations per row: all in one row when every label fits its share of [width], else the
  /// fewest rows in which they do.
  int _columns(BuildContext context, double width) {
    final style = DefaultTextStyle.of(context).style.merge(destinationLabelStyle(context, selected: true));
    var widest = 0.0;
    for (final d in widget.destinations) {
      final painter = TextPainter(
        text: TextSpan(text: d.label, style: style),
        textDirection: Directionality.of(context),
        textScaler: MediaQuery.textScalerOf(context),
      )..layout();
      if (painter.width > widest) widest = painter.width;
      painter.dispose();
    }
    final needed = widest + PxDsTokens.space1 * 2;
    final count = widget.destinations.length;
    for (var rows = 1; rows < count; rows++) {
      final columns = (count / rows).ceil();
      if (width / columns >= needed) return columns;
    }
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final c = PxDsThemeData.of(context).colors;
    final items = widget.destinations;
    _focus.sync(items.length, widget.selectedIndex);
    final rtl = Directionality.of(context) == TextDirection.rtl;
    return Semantics(
      role: SemanticsRole.navigation,
      label: widget.label,
      container: true,
      child: DecoratedBox(
        decoration: BoxDecoration(
          color: c.colorSurfaceSunken,
          border: Border(top: BorderSide(color: c.colorBorderControl, width: PxDsTokens.borderWidthHairline)),
        ),
        child: SafeArea(
          top: false,
          child: Focus(
            canRequestFocus: false,
            skipTraversal: true,
            onKeyEvent: (_, event) => _focus.onKey(
              event,
              previous: rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
              next: rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
              selectedIndex: widget.selectedIndex,
            ),
            child: Semantics(
              role: SemanticsRole.list,
              container: true,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = _columns(context, constraints.maxWidth);
                  return Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      for (var first = 0; first < items.length; first += columns)
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            for (var i = first; i < first + columns; i++)
                              Expanded(
                                child: i >= items.length
                                    ? const SizedBox.shrink()
                                    : DestinationItem(
                                        key: items[i].key,
                                        destination: items[i],
                                        selected: i == widget.selectedIndex,
                                        focusNode: _focus[i],
                                        onSelect: () => _select(i),
                                        mark: DestinationMark.top,
                                        markKey: const Key('px-bottom-nav-mark'),
                                      ),
                              ),
                          ],
                        ),
                    ],
                  );
                },
              ),
            ),
          ),
        ),
      ),
    );
  }
}
