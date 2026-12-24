import 'package:flutter/widgets.dart';

import 'theme_access.dart';

/// The visible label above a control, with a red asterisk when [required]. Internal. Excluded from
/// semantics: the control itself carries the label and the word "required".
///
/// The style sits on the paragraph, not on inner spans, so tools and tests that read the
/// paragraph's own style see the 16 pt that is drawn (#226).
class FieldLabel extends StatelessWidget {
  const FieldLabel(this.label, {super.key, this.required = false});

  final String label;
  final bool required;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    return ExcludeSemantics(
      child: Text.rich(
        TextSpan(text: label, children: [
          if (required) TextSpan(text: ' *', style: TextStyle(color: ds.colors.colorFeedbackDangerFg)),
        ]),
        style: ds.type.textTitleSm.copyWith(color: ds.colors.colorTextDefault),
      ),
    );
  }
}
