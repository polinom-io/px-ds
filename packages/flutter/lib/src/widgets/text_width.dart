import 'package:flutter/widgets.dart';

/// The width a [Text] with [text] and [style] takes on one line here, with the reader's text
/// size, bold text and text spacing, as [Text] applies them. Internal: not exported.
double pxDsTextWidth(BuildContext context, String text, TextStyle style) => _measure(context, text, style).width;

/// The height of one line of a [Text] with [style] here. Measured, not font size times line
/// height: the layout rounds each line to whole pixels. Internal: not exported.
double pxDsLineHeight(BuildContext context, TextStyle style) => _measure(context, '0', style).height;

Size _measure(BuildContext context, String text, TextStyle style) {
  final effective = DefaultTextStyle.of(context).style.merge(style).merge(TextStyle(
        fontWeight: MediaQuery.boldTextOf(context) ? FontWeight.bold : null,
        letterSpacing: MediaQuery.maybeLetterSpacingOverrideOf(context),
        wordSpacing: MediaQuery.maybeWordSpacingOverrideOf(context),
      ));
  final painter = TextPainter(
    text: TextSpan(text: text, style: effective),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final size = painter.size;
  painter.dispose();
  return size;
}
