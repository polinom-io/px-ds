import 'dart:ui' show SemanticsRole;

import 'package:flutter/services.dart';
import 'package:flutter/widgets.dart';

import '../tokens/tokens.g.dart';
import 'theme_access.dart';

/// The widest a column of wrapping text grows.
const double _maxColumnWidth = 240;

/// How far one arrow key press scrolls.
const double _keyStep = 48;

/// One column of a [PxDsTable]: its header, and whether its values are numbers.
@immutable
class PxDsTableColumn {
  const PxDsTableColumn(this.label, {this.numeric = false});

  final String label;

  /// Aligns the header and the cells to the end.
  final bool numeric;
}

/// Data table, Basic (DSP-02): rows a person compares by column. It shows; it does not sort or
/// select. With no rows, show a `PxDsEmptyState` instead.
///
/// * A table wider than its space scrolls sideways inside its frame, never the page. It is then one
///   Tab stop, and the Left and Right arrows scroll it.
/// * Screen readers hear each cell with its column header, and with [rowHeaders] also with the
///   first cell of its row.
/// * Values arrive formatted for the reader's locale. Write "No data", not a dash.
class PxDsTable extends StatefulWidget {
  PxDsTable({super.key, required this.caption, required this.columns, required this.rows, this.rowHeaders = false})
      : assert(columns.isNotEmpty),
        assert(rows.every((r) => r.length == columns.length), 'every row needs one value per column');

  /// Names the table. Always shown.
  final String caption;
  final List<PxDsTableColumn> columns;
  final List<List<String>> rows;

  /// The first cell of each row is its header.
  final bool rowHeaders;

  @override
  State<PxDsTable> createState() => _PxDsTableState();
}

class _PxDsTableState extends State<PxDsTable> {
  final _scroll = ScrollController();
  bool _scrolls = false;
  bool _focused = false;

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  bool _onMetrics(ScrollMetricsNotification n) {
    final scrolls = n.metrics.maxScrollExtent > 0;
    if (scrolls != _scrolls) setState(() => _scrolls = scrolls);
    return false;
  }

  // A jump, not an animation: nothing moves on its own under reduced motion.
  KeyEventResult _onKey(FocusNode node, KeyEvent event) {
    final step = event.logicalKey == LogicalKeyboardKey.arrowRight
        ? _keyStep
        : event.logicalKey == LogicalKeyboardKey.arrowLeft
            ? -_keyStep
            : null;
    if (step == null || event is KeyUpEvent || !_scroll.hasClients) return KeyEventResult.ignored;
    final forward = Directionality.of(context) == TextDirection.ltr ? step : -step;
    _scroll.jumpTo((_scroll.offset + forward).clamp(0, _scroll.position.maxScrollExtent));
    return KeyEventResult.handled;
  }

  @override
  Widget build(BuildContext context) {
    final theme = PxDsThemeData.of(context);
    final c = theme.colors;
    final head = theme.type.textTitleSm.copyWith(color: c.colorTextDefault);
    final body = theme.type.textBodyMd.copyWith(color: c.colorTextDefault);
    final line = BorderSide(color: c.colorBorderSubtle, width: PxDsTokens.borderWidthHairline);
    final shape = BorderRadius.circular(PxDsTokens.radiusLg);

    Widget cell(String text, PxDsTableColumn column, TextStyle style, {required String label, SemanticsRole? role}) => Semantics(
          container: true,
          role: role,
          label: label,
          excludeSemantics: true,
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space4, vertical: PxDsTokens.space3),
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: _maxColumnWidth),
              child: Text(text, style: style, textAlign: column.numeric ? TextAlign.end : TextAlign.start),
            ),
          ),
        );

    final table = Table(
      defaultColumnWidth: const IntrinsicColumnWidth(),
      defaultVerticalAlignment: TableCellVerticalAlignment.top,
      children: [
        TableRow(
          decoration: BoxDecoration(color: c.colorSurfaceSunken, border: Border(top: line)),
          children: [for (final column in widget.columns) cell(column.label, column, head, label: column.label, role: SemanticsRole.columnHeader)],
        ),
        for (final row in widget.rows)
          TableRow(
            decoration: BoxDecoration(border: Border(top: line)),
            children: [
              for (final (i, column) in widget.columns.indexed)
                widget.rowHeaders && i == 0
                    ? cell(row[i], column, head, label: row[i])
                    : cell(row[i], column, body, label: '${widget.rowHeaders ? '${row[0]}, ' : ''}${column.label}: ${row[i]}'),
            ],
          ),
      ],
    );

    return Semantics(
      container: true,
      explicitChildNodes: true,
      label: widget.caption,
      child: Stack(children: [
        DecoratedBox(
          decoration: BoxDecoration(border: Border.fromBorderSide(line), borderRadius: shape),
          child: ClipRRect(
            borderRadius: shape,
            child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
              ExcludeSemantics(
                child: Padding(
                  padding: const EdgeInsets.symmetric(horizontal: PxDsTokens.space4, vertical: PxDsTokens.space3),
                  child: Text(widget.caption, style: head),
                ),
              ),
              // A stop of the keyboard needs a name of its own, only while there is one.
              Semantics(
                container: _scrolls,
                label: _scrolls ? widget.caption : null,
                child: Focus(
                canRequestFocus: _scrolls,
                skipTraversal: !_scrolls,
                onKeyEvent: _onKey,
                onFocusChange: (focused) => setState(() => _focused = focused),
                child: NotificationListener<ScrollMetricsNotification>(
                  onNotification: _onMetrics,
                  child: LayoutBuilder(
                    builder: (context, constraints) => RawScrollbar(
                      controller: _scroll,
                      thumbVisibility: _scrolls,
                      thumbColor: c.colorTextMuted,
                      child: SingleChildScrollView(
                        controller: _scroll,
                        scrollDirection: Axis.horizontal,
                        child: ConstrainedBox(constraints: BoxConstraints(minWidth: constraints.maxWidth), child: table),
                      ),
                    ),
                  ),
                ),
              ),
              ),
            ]),
          ),
        ),
        // Over the content, so a full-width row does not hide it.
        if (_focused && _scrolls)
          Positioned.fill(
            child: IgnorePointer(
              child: DecoratedBox(
                key: const Key('px-table-focus'),
                decoration: BoxDecoration(borderRadius: shape, border: Border.all(color: c.colorFocusRing, width: PxDsTokens.borderWidthFocus)),
              ),
            ),
          ),
      ]),
    );
  }
}
