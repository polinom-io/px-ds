import 'package:flutter/widgets.dart';

/// The width a [Text] with [text] and [style] takes on one line here, with the reader's text
/// size. Internal: not exported.
double pxDsTextWidth(BuildContext context, String text, TextStyle style) {
  final painter = TextPainter(
    text: TextSpan(text: text, style: DefaultTextStyle.of(context).style.merge(style)),
    textDirection: Directionality.of(context),
    textScaler: MediaQuery.textScalerOf(context),
  )..layout();
  final width = painter.width;
  painter.dispose();
  return width;
}
