import 'dart:math' as math;

import 'package:flutter/widgets.dart';

import '../tokens/tokens.g.dart';
import 'card.dart';
import 'text_width.dart';
import 'theme_access.dart';

/// Stat (DSP-09): one figure with its label under it, such as "5.42" over "Average, 0 to 10".
///
/// * Screen readers hear one phrase, "[label]: [value]", or [semanticLabel] instead.
/// * It has no action, padding or background. Put it in a `PxDsCard` or directly on a surface.
/// * A [value] too wide for one line gets a smaller type size. If it still does not fit, words wrap
///   and a number shrinks to the width, because a number split over two lines can be misread. A
///   no-break space (U+00A0) keeps a number and its unit together.
/// * Put several stats in a [PxDsStatGroup], which chooses the columns and keeps one figure size.
/// * With no data, say so in words ("No entries"), not with 0 or a dash alone.
/// * It measures its width, so it cannot go inside an `IntrinsicHeight` or `IntrinsicWidth`.
class PxDsStat extends StatelessWidget {
  const PxDsStat({super.key, required this.value, required this.label, this.semanticLabel});

  /// Already formatted for the reader's language: "5.42", or "5,42" in Spanish (Chile).
  final String value;

  /// What is measured, with its scale or unit. Join a range or a number and its unit with no-break
  /// spaces: "0\u00A0to\u00A010".
  final String label;
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final figures = PxDsThemeData.of(context).type;
    return _StatLayout(
      stat: this,
      figure: LayoutBuilder(builder: (context, constraints) {
        final large = pxDsTextWidth(context, value, figures.textHeadingLg) <= constraints.maxWidth;
        return _figure(context, value, large: large, maxWidth: constraints.maxWidth);
      }),
    );
  }
}

/// The figure, at the large or the small size. At the small size, one wider than [maxWidth] wraps
/// between words, and a number shrinks: split over two lines ("10.0" and "0") it reads as another.
Widget _figure(BuildContext context, String value, {required bool large, required double maxWidth}) {
  final ds = PxDsThemeData.of(context);
  final style = (large ? ds.type.textHeadingLg : ds.type.textHeadingSm).copyWith(color: ds.colors.colorTextDefault);
  if (large || value.contains(' ') || pxDsTextWidth(context, value, style) <= maxWidth) return Text(value, style: style);
  return FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(value, style: style, softWrap: false));
}

/// [figure] over the label of [stat], read as one phrase.
class _StatLayout extends StatelessWidget {
  const _StatLayout({super.key, required this.stat, required this.figure});

  final PxDsStat stat;
  final Widget figure;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: stat.semanticLabel ?? '${stat.label}: ${stat.value}',
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        figure,
        const SizedBox(height: PxDsTokens.space1),
        Text(stat.label, style: ds.type.textBodyMd.copyWith(color: ds.colors.colorTextMuted)),
      ]),
    );
  }
}

/// Stat group (DSP-09): stats side by side, in as many columns as fit without breaking a word or a
/// number.
///
/// * It draws each stat in a `PxDsCard`; with [framed] false they sit directly on the surface.
/// * It takes columns away until every figure is on one line and every word of every label is
///   whole. Only in one column do the figures get smaller, all together.
/// * It measures with the reader's text size and bold text. The change of columns does not animate.
/// * Screen readers hear each stat as one phrase, in the order of [stats]. The group has no name:
///   put a heading over it.
/// * It needs a bounded width, and it cannot go inside an `IntrinsicHeight` or `IntrinsicWidth`.
class PxDsStatGroup extends StatelessWidget {
  const PxDsStatGroup({super.key, required this.stats, this.maxColumns = 2, this.framed = true}) : assert(maxColumns >= 1, 'maxColumns must be at least 1');

  /// In reading order. An empty list takes no space.
  final List<PxDsStat> stats;

  /// The most columns, when they fit. There are never more than [stats].
  final int maxColumns;

  /// Whether each stat has its own card.
  final bool framed;

  static const double _gap = PxDsTokens.space4;

  /// A label breaks at these only: a no-break space joins two words, so `\s` is not used.
  static final RegExp _breaks = RegExp(r'[ \n\t]+');

  @override
  Widget build(BuildContext context) {
    if (stats.isEmpty) return const SizedBox.shrink();
    return LayoutBuilder(builder: (context, constraints) {
      if (!constraints.hasBoundedWidth) {
        throw FlutterError('PxDsStatGroup needs a bounded width to choose its columns. In a Row, wrap it in an Expanded.');
      }
      final type = PxDsThemeData.of(context).type;
      double widest(Iterable<String> texts, TextStyle style) => texts.fold(0, (widest, text) => math.max(widest, pxDsTextWidth(context, text, style)));
      final figures = widest(stats.map((s) => s.value), type.textHeadingLg);
      final words = widest(stats.expand((s) => s.label.split(_breaks)), type.textBodyMd);

      // The space for text in each of [columns], inside the card when there is one.
      double inner(int columns) => math.max(0, (constraints.maxWidth - _gap * (columns - 1)) / columns - (framed ? 2 * PxDsTokens.space6 : 0));
      var columns = math.min(maxColumns, stats.length);
      while (columns > 1 && math.max(figures, words) > inner(columns)) {
        columns--;
      }

      final width = inner(columns);
      final large = figures <= width;
      Widget cell(PxDsStat stat) {
        final content = _StatLayout(key: stat.key, stat: stat, figure: _figure(context, stat.value, large: large, maxWidth: width));
        return framed ? PxDsCard(child: content) : content;
      }

      return Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        for (var first = 0; first < stats.length; first += columns) ...[
          if (first > 0) const SizedBox(height: _gap),
          if (columns == 1)
            cell(stats[first])
          else
            // Cards in one row share the height of the tallest.
            IntrinsicHeight(
              child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                for (var i = first; i < first + columns; i++) ...[
                  if (i > first) const SizedBox(width: _gap),
                  Expanded(child: i < stats.length ? cell(stats[i]) : const SizedBox.shrink()),
                ],
              ]),
            ),
        ],
      ]);
    });
  }
}
