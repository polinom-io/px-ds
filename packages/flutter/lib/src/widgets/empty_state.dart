import 'package:flutter/widgets.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'icon.dart';
import 'text_width.dart';
import 'theme_access.dart';

/// Why there is nothing to show. It only sets the default icon of a [PxDsEmptyState].
enum PxDsEmptyStateVariant {
  /// A route or item that does not exist.
  notFound,

  /// A search or filter matched nothing.
  noResults,

  /// Empty until the person adds something.
  firstUse,

  /// The person can't see this.
  noPermission,

  /// The content failed to load. Needs an action.
  error,
}

enum PxDsEmptyStateSize {
  /// Fills the screen or the main area, centred in its height.
  page,

  /// Inside a list, card or panel.
  inline,
}

/// Empty state (FBK-08): explains why there is nothing to show and what the person can do next.
///
/// * [action] is one `PxDsButton`, required for an error; [secondaryAction] is a ghost one.
/// * The icon is decoration: the title carries the meaning.
/// * It has no padding at the sides. At page size it scrolls by itself when it does not fit, unless
///   it is already in a scroll view.
class PxDsEmptyState extends StatelessWidget {
  const PxDsEmptyState({
    super.key,
    required this.variant,
    required this.title,
    this.size = PxDsEmptyStateSize.inline,
    this.text,
    this.action,
    this.secondaryAction,
    this.icon,
    this.showIcon = true,
    this.announce = true,
  }) : assert(variant != PxDsEmptyStateVariant.error || action != null, 'An error needs an action: try again, or a way out');

  final PxDsEmptyStateVariant variant;

  /// What happened, in a few words.
  final String title;
  final PxDsEmptyStateSize size;

  /// Why, or what to try: one or two sentences.
  final String? text;
  final Widget? action;
  final Widget? secondaryAction;

  /// Replaces the variant's icon.
  final Widget? icon;
  final bool showIcon;

  /// Screen readers say the title when the state appears, because it replaced other content (a
  /// search, a failed load). Set it to false on a screen that opens with it, which is read anyway.
  final bool announce;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    final body = ds.type.textBodyMd.copyWith(color: ds.colors.colorTextMuted);
    final page = size == PxDsEmptyStateSize.page;
    final content = ConstrainedBox(
      constraints: BoxConstraints(maxWidth: pxDsReadingMeasure(context, body)),
      child: Column(mainAxisSize: MainAxisSize.min, children: [
        if (showIcon) ...[
          ExcludeSemantics(
            child: IconTheme.merge(
              data: IconThemeData(color: ds.colors.colorTextMuted, size: PxDsTokens.sizeIconLg),
              child: icon ?? PxDsIcon(_variantIcon),
            ),
          ),
          const SizedBox(height: PxDsTokens.space4),
        ],
        Semantics(
          container: true,
          header: true,
          liveRegion: announce,
          child: Text(title, textAlign: TextAlign.center, style: (page ? ds.type.textHeadingLg : ds.type.textTitleMd).copyWith(color: ds.colors.colorTextDefault)),
        ),
        if (text case final text?) ...[
          const SizedBox(height: PxDsTokens.space4),
          Semantics(container: true, child: Text(text, textAlign: TextAlign.center, style: body)),
        ],
        if (action != null || secondaryAction != null) ...[
          const SizedBox(height: PxDsTokens.space8),
          Wrap(
            alignment: WrapAlignment.center,
            crossAxisAlignment: WrapCrossAlignment.center,
            spacing: PxDsTokens.space4,
            runSpacing: PxDsTokens.space4,
            children: [?action, ?secondaryAction],
          ),
        ],
      ]),
    );
    final inline = Center(heightFactor: 1, child: content);
    if (!page) return inline;
    return LayoutBuilder(
      builder: (context, constraints) => constraints.hasBoundedHeight
          ? SingleChildScrollView(child: ConstrainedBox(constraints: BoxConstraints(minHeight: constraints.maxHeight), child: inline))
          : inline,
    );
  }

  PxDsIconData get _variantIcon => switch (variant) {
        PxDsEmptyStateVariant.notFound || PxDsEmptyStateVariant.noResults => PxDsIcons.magnifyingGlass,
        PxDsEmptyStateVariant.firstUse => PxDsIcons.info,
        PxDsEmptyStateVariant.noPermission => PxDsIcons.eyeSlash,
        PxDsEmptyStateVariant.error => PxDsIcons.warningCircle,
      };
}
