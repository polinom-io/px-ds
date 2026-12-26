import 'package:flutter/widgets.dart';

import '../tokens/tokens.g.dart';
import 'press_target.dart';
import 'theme_access.dart';

/// Article card (DSP-01, Article): a preview that opens an article. The whole card is one button.
///
/// * Put no button, switch or link inside it. For content with no destination use `PxDsCard`.
/// * Screen readers hear [title], [dateLabel], [meta] and [excerpt] as one name. [image] is
///   decoration and is not read.
/// * The title wraps; the excerpt stops at three lines.
/// * The focus ring is drawn just outside the card, so leave some padding around a scrolling list.
class PxDsArticleCard extends StatefulWidget {
  const PxDsArticleCard({super.key, required this.title, required this.onTap, this.dateLabel, this.excerpt, this.meta, this.image, this.tone});

  final String title;

  /// Opens the article.
  final VoidCallback onTap;

  /// The date, already in the reader's language and format.
  final String? dateLabel;

  /// One or two sentences.
  final String? excerpt;

  /// Category or reading time, after the date.
  final String? meta;

  /// Fills a 16:9 box above the text; give an `Image` `fit: BoxFit.cover`.
  final Widget? image;

  /// Accent on the top edge: decoration, never a meaning. None by default.
  final PxDsTone? tone;

  @override
  State<PxDsArticleCard> createState() => _PxDsArticleCardState();
}

class _PxDsArticleCardState extends State<PxDsArticleCard> {
  final _focus = FocusNode(debugLabel: 'PxDsArticleCard');

  @override
  void dispose() {
    _focus.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final card = PressTarget(
      onTap: widget.onTap,
      focusNode: _focus,
      builder: (states) => OutsideFocusRing(
        focused: states.contains(WidgetState.focused),
        radius: PxDsTokens.radiusLg,
        fit: StackFit.passthrough,
        child: _card(context, strong: states.contains(WidgetState.hovered) || states.contains(WidgetState.pressed)),
      ),
    );
    return ListenableBuilder(
      listenable: _focus,
      builder: (context, child) => Semantics(
        container: true,
        excludeSemantics: true,
        button: true,
        enabled: true,
        focusable: true,
        focused: _focus.hasFocus,
        label: [widget.title, widget.dateLabel, widget.meta, widget.excerpt].whereType<String>().join(', '),
        onTap: widget.onTap,
        onFocus: _focus.requestFocus,
        child: child,
      ),
      child: card,
    );
  }

  Widget _card(BuildContext context, {required bool strong}) {
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final t = ds.type;
    final tone = widget.tone;
    const line = PxDsTokens.borderWidthHairline;
    return DecoratedBox(
      key: const Key('px-article-card'),
      decoration: BoxDecoration(
        color: c.colorSurfaceDefault,
        borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusLg)),
        border: Border.all(color: strong ? c.colorBorderStrong : c.colorBorderSubtle, width: line),
      ),
      child: ClipRRect(
        borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusLg)),
        child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
          // As in Card: the accent covers the border.
          SizedBox(height: tone == null ? line : 3, child: tone == null ? null : ColoredBox(key: const Key('px-article-card-tone'), color: ds.tone(tone))),
          if (widget.image case final image?)
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: line),
              child: ClipRRect(
                borderRadius: BorderRadius.vertical(top: tone == null ? const Radius.circular(PxDsTokens.radiusLg - line) : Radius.zero),
                child: AspectRatio(aspectRatio: 16 / 9, child: image),
              ),
            ),
          Padding(
            padding: const EdgeInsets.all(PxDsTokens.space6),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              if (widget.dateLabel != null || widget.meta != null) ...[
                _meta(t.textBodyMd.copyWith(color: c.colorTextMuted)),
                const SizedBox(height: PxDsTokens.space2),
              ],
              Text(widget.title, style: t.textHeadingSm.copyWith(color: c.colorTextDefault)),
              if (widget.excerpt case final excerpt?) ...[
                const SizedBox(height: PxDsTokens.space2),
                Text(excerpt, maxLines: 3, overflow: TextOverflow.ellipsis, style: t.textBodyMd.copyWith(color: c.colorTextMuted)),
              ],
            ]),
          ),
        ]),
      ),
    );
  }

  /// The date and the meta on one row, or each on its own when they don't fit.
  Widget _meta(TextStyle style) {
    final meta = widget.meta;
    return Wrap(spacing: PxDsTokens.space1, children: [
      if (widget.dateLabel case final date?) Text(meta == null ? date : '$date ·', style: style),
      if (meta != null) Text(meta, style: style),
    ]);
  }
}
