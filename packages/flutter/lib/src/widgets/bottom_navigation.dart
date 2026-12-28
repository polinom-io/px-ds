import 'dart:math' as math;
import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.g.dart';
import 'destination.dart';
import 'text_width.dart';
import 'theme_access.dart';

/// Bottom navigation (NAV-07): two to five top-level destinations for compact windows.
///
/// * Place it in `Scaffold.bottomNavigationBar`. It takes the full width and stays above the
///   system area. It does not look at the window: on medium and expanded windows use
///   [PxDsSideNavigation] with the same destinations.
/// * Each destination is an icon over a visible label, at least 48 tall. The selected one has a
///   4 tall bar at its top, a bold label and its filled icon when it has one.
/// * The destinations share one row. When a label does not fit its share of the width (large text,
///   narrow window) the bar takes more rows, so no word is broken or clipped. When those rows would
///   take more than a third of the screen's height, it is one row that scrolls sideways instead,
///   with the selected and the focused destination brought into view.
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
  final _scroll = ScrollController();

  /// What was last brought into view, so a rebuild does not undo the user's scrolling.
  (int, double)? _revealed;

  @override
  void dispose() {
    _focus.dispose();
    _scroll.dispose();
    super.dispose();
  }

  void _select(int i) {
    widget.onSelected(i);
    focusAfterSelection(widget.contentFocusNode);
  }

  /// Brings destination [i] into view in the scrolling row. A jump, so nothing moves on its own.
  void _reveal(int i) {
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (!mounted || !_scroll.hasClients || i >= widget.destinations.length) return;
      final target = _focus[i].context?.findRenderObject();
      if (target != null) _scroll.position.ensureVisible(target, alignment: 0.5);
    });
  }

  /// The widest label and the space around it.
  double _needed(BuildContext context) {
    final style = destinationLabelStyle(context, selected: true);
    final widest = widget.destinations.fold(0.0, (widest, d) => math.max(widest, pxDsTextWidth(context, d.label, style)));
    return widest + PxDsTokens.space1 * 2;
  }

  /// Whether [rows] rows of one-line labels would take more than a third of the screen's height.
  bool _tooTall(BuildContext context, int rows) {
    final style = destinationLabelStyle(context, selected: true);
    final line = MediaQuery.textScalerOf(context).scale(style.fontSize!) * style.height!;
    final item = PxDsTokens.space2 * 2 + PxDsTokens.sizeIconLg + PxDsTokens.space1 + line;
    return rows > 1 && rows * item > MediaQuery.sizeOf(context).height / 3;
  }

  /// The list the destinations are items of; it has to be their direct semantic parent.
  Widget _list(Widget child) => Semantics(role: SemanticsRole.list, container: true, child: child);

  Widget _item(int i) => DestinationItem(
        key: widget.destinations[i].key,
        destination: widget.destinations[i],
        selected: i == widget.selectedIndex,
        focusNode: _focus[i],
        onSelect: () => _select(i),
        mark: DestinationMark.top,
        markKey: const Key('px-bottom-nav-mark'),
      );

  /// Destinations per row: all in one row when every label fits its share of [width], else the
  /// fewest rows in which they do.
  int _columns(BuildContext context, double width) {
    final needed = _needed(context);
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
            onKeyEvent: (_, event) {
              final result = _focus.onKey(
                event,
                previous: rtl ? LogicalKeyboardKey.arrowRight : LogicalKeyboardKey.arrowLeft,
                next: rtl ? LogicalKeyboardKey.arrowLeft : LogicalKeyboardKey.arrowRight,
                selectedIndex: widget.selectedIndex,
              );
              if (result == KeyEventResult.handled) {
                // The focus moves after this event, so look for it then.
                WidgetsBinding.instance.addPostFrameCallback((_) {
                  if (!mounted) return;
                  for (var i = 0; i < items.length; i++) {
                    if (_focus[i].hasFocus) _reveal(i);
                  }
                });
              }
              return result;
            },
            child: LayoutBuilder(
                builder: (context, constraints) {
                  final columns = _columns(context, constraints.maxWidth);
                  if (_tooTall(context, (items.length / columns).ceil())) {
                    final width = math.min(constraints.maxWidth, math.max(PxDsTokens.sizeControlLg, _needed(context)));
                    if (_revealed != (widget.selectedIndex, width)) {
                      _revealed = (widget.selectedIndex, width);
                      _reveal(widget.selectedIndex);
                    }
                    return RawScrollbar(
                      controller: _scroll,
                      thumbVisibility: true,
                      thumbColor: c.colorTextMuted,
                      child: SingleChildScrollView(
                        controller: _scroll,
                        scrollDirection: Axis.horizontal,
                        padding: const EdgeInsets.only(bottom: PxDsTokens.space2),
                        child: _list(Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [for (var i = 0; i < items.length; i++) SizedBox(width: width, child: _item(i))],
                        )),
                      ),
                    );
                  }
                  _revealed = null;
                  return _list(Column(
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
                                    : _item(i),
                              ),
                          ],
                        ),
                    ],
                  ));
                },
              ),
          ),
        ),
      ),
    );
  }
}
