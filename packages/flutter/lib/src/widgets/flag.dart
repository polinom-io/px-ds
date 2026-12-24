import 'package:flutter/widgets.dart';

import '../flags/flags.g.dart';
import '../tokens/tokens.g.dart';
import 'theme_access.dart';

/// Draws a country flag from [PxDsFlags] for a language control (CNT-09).
///
/// Decorative by default (excluded from semantics): always show the language code or name beside it,
/// because a flag names a country, not a language. The colours are artwork, the same in every theme;
/// a neutral edge keeps white and dark areas visible on any surface.
class PxDsFlag extends StatelessWidget {
  const PxDsFlag(this.flag, {super.key, this.size = 16, this.semanticLabel});

  final PxDsFlagData flag;

  /// Height in logical pixels; the width is 1.5 times this. It does not grow with the text size.
  final double size;

  /// Set only when no visible text names the flag. Translated by the consumer.
  final String? semanticLabel;

  @override
  Widget build(BuildContext context) {
    final edge = PxDsThemeData.of(context).colors.colorBorderControl;
    final painted = SizedBox(
      width: size * PxDsFlagData.viewBox.aspectRatio,
      height: size,
      child: CustomPaint(painter: _FlagPainter(flag, edge)),
    );
    return semanticLabel == null ? ExcludeSemantics(child: painted) : Semantics(label: semanticLabel, image: true, child: ExcludeSemantics(child: painted));
  }
}

class _FlagPainter extends CustomPainter {
  _FlagPainter(this.flag, this.edge);
  final PxDsFlagData flag;
  final Color edge;

  @override
  void paint(Canvas canvas, Size size) {
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    canvas.scale(size.width / PxDsFlagData.viewBox.width, size.height / PxDsFlagData.viewBox.height);
    for (final (color, path) in flag.shapes) {
      canvas.drawPath(path, Paint()..color = color);
    }
    canvas.restore();
    const width = PxDsTokens.borderWidthHairline;
    canvas.drawRect(
      (Offset.zero & size).deflate(width / 2),
      Paint()
        ..color = edge
        ..style = PaintingStyle.stroke
        ..strokeWidth = width,
    );
  }

  @override
  bool shouldRepaint(_FlagPainter old) => old.flag != flag || old.edge != edge;
}
