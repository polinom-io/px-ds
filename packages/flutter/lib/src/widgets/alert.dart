import 'package:flutter/widgets.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'button.dart';
import 'icon.dart';
import 'theme_access.dart';

enum PxDsAlertTone { info, success, warning, danger }

/// Alert (FBK-01): an inline status message. Every tone has its icon and a title, so colour never
/// carries the status alone. Screen readers hear the tone's name first ([toneLabel]), then the title
/// and body. Warning and danger are a live region, so screen readers announce them when they appear.
///
/// An alert can offer one action ([actionLabel] with [onAction]), such as "Try again". It is a
/// secondary button under the text, its own screen reader node and Tab stop. Nothing animates.
class PxDsAlert extends StatelessWidget {
  const PxDsAlert({super.key, this.tone = PxDsAlertTone.info, this.toneLabel, this.title, this.body, this.actionLabel, this.onAction})
      : assert((actionLabel == null) == (onAction == null), 'actionLabel and onAction come together');

  final PxDsAlertTone tone;

  /// The tone's name, translated by the consumer: said first by screen readers, and shown as the
  /// title when [title] is null. Defaults to "Info", "Success", "Warning" or "Error".
  final String? toneLabel;

  /// What happened. Defaults to the tone's name ([toneLabel]).
  final String? title;

  /// What to do next.
  final String? body;

  /// A verb in sentence case ("Try again"). Give it together with [onAction].
  final String? actionLabel;
  final VoidCallback? onAction;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final t = ds.type;
    final (Color fg, Color bg, PxDsIconData icon, String defaultName) = switch (tone) {
      PxDsAlertTone.info => (c.colorFeedbackInfoFg, c.colorFeedbackInfoBg, PxDsIcons.info, 'Info'),
      PxDsAlertTone.success => (c.colorFeedbackSuccessFg, c.colorFeedbackSuccessBg, PxDsIcons.checkCircle, 'Success'),
      PxDsAlertTone.warning => (c.colorFeedbackWarningFg, c.colorFeedbackWarningBg, PxDsIcons.warning, 'Warning'),
      PxDsAlertTone.danger => (c.colorFeedbackDangerFg, c.colorFeedbackDangerBg, PxDsIcons.xCircle, 'Error'),
    };
    final name = toneLabel ?? defaultName;
    final urgent = tone == PxDsAlertTone.warning || tone == PxDsAlertTone.danger;
    return Semantics(
      container: true,
      liveRegion: urgent,
      child: DecoratedBox(
        decoration: BoxDecoration(color: bg, borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd))),
        child: Padding(
          padding: const EdgeInsets.all(PxDsTokens.space4),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // The icon shows the tone; with a title, its name is read first so screen readers get it too.
              Semantics(
                label: title == null ? null : name,
                child: PxDsIcon(icon, size: PxDsTokens.sizeIconLg, color: fg),
              ),
              const SizedBox(width: PxDsTokens.space3),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(title ?? name, style: t.textTitleSm.copyWith(color: fg)),
                    if (body != null) ...[
                      const SizedBox(height: PxDsTokens.space1),
                      Text(body!, style: t.textBodyMd.copyWith(color: c.colorTextDefault)),
                    ],
                    if (actionLabel != null) ...[
                      const SizedBox(height: PxDsTokens.space3),
                      PxDsButton(label: actionLabel!, variant: PxDsButtonVariant.secondary, onPressed: onAction),
                    ],
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
