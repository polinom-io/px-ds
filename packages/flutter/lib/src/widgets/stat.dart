import 'package:flutter/widgets.dart';

import '../tokens/tokens.g.dart';
import 'text_width.dart';
import 'theme_access.dart';

/// Stat (DSP-09): one figure with its label under it, such as "5.42" over "Average, 0 to 10".
///
/// * Screen readers hear one phrase, "[label]: [value]", or [semanticLabel] instead.
/// * It has no action, padding or background. Put it in a `PxDsCard` or directly on a surface.
/// * A [value] too wide for one line gets a smaller type size. If it still does not fit, words wrap
///   and a number shrinks to the width, because a number split over two lines can be misread. A
///   no-break space (U+00A0) keeps a number and its unit together.
///   With large text, arrange several stats in one column so that their figures keep one size.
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
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final large = ds.type.textHeadingLg.copyWith(color: c.colorTextDefault);
    final small = ds.type.textHeadingSm.copyWith(color: c.colorTextDefault);
    return Semantics(
      container: true,
      excludeSemantics: true,
      label: semanticLabel ?? '$label: $value',
      child: Column(mainAxisSize: MainAxisSize.min, crossAxisAlignment: CrossAxisAlignment.start, children: [
        LayoutBuilder(builder: (context, constraints) {
          bool fits(TextStyle style) => pxDsTextWidth(context, value, style) <= constraints.maxWidth;
          if (fits(large)) return Text(value, style: large);
          // Words wrap. A number split over two lines ("10.0" and "0") reads as another number.
          if (fits(small) || value.contains(' ')) return Text(value, style: small);
          return FittedBox(fit: BoxFit.scaleDown, alignment: AlignmentDirectional.centerStart, child: Text(value, style: small, softWrap: false));
        }),
        const SizedBox(height: PxDsTokens.space1),
        Text(label, style: ds.type.textBodyMd.copyWith(color: c.colorTextMuted)),
      ]),
    );
  }
}
