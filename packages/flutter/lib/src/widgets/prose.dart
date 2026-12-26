import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/rendering.dart';
import 'package:flutter/widgets.dart';

import '../tokens/tokens.g.dart';
import 'divider.dart';
import 'layout_tokens.dart';
import 'text_width.dart';
import 'theme_access.dart';

/// The text size and spacing of a [PxDsProse].
enum PxDsProseVariant {
  /// Articles and help pages: `text-body-lg`.
  standard,

  /// Legal pages and long lists of clauses: `text-body-md`, with tighter spacing.
  compact,
}

/// A part of a [PxDsProse], from top to bottom.
sealed class PxDsProseBlock {
  const PxDsProseBlock();
}

/// A heading. [depth] 0 has the level of [PxDsProse.headingStart], 1 the next one, and so on.
/// Don't skip a depth on the way down. Past level 6 it stays at 6.
class PxDsProseHeading extends PxDsProseBlock {
  const PxDsProseHeading(this.text, {this.depth = 0}) : assert(depth >= 0, 'depth cannot be negative');
  final String text;
  final int depth;
}

/// A paragraph.
class PxDsProseParagraph extends PxDsProseBlock {
  const PxDsProseParagraph(this.spans);
  final List<PxDsProseSpan> spans;
}

/// A list, numbered when [ordered].
class PxDsProseList extends PxDsProseBlock {
  const PxDsProseList({required this.items, this.ordered = false});
  final List<PxDsProseListItem> items;
  final bool ordered;
}

/// An item of a [PxDsProseList]. Its [children] is a list inside it; lists nest once.
class PxDsProseListItem {
  const PxDsProseListItem(this.spans, {this.children});
  final List<PxDsProseSpan> spans;
  final PxDsProseList? children;
}

/// A quote, with an optional [source] below it.
class PxDsProseQuote extends PxDsProseBlock {
  const PxDsProseQuote(this.spans, {this.source});
  final List<PxDsProseSpan> spans;
  final String? source;
}

/// A block of code. Long lines wrap, so nothing needs a sideways scroll.
class PxDsProseCode extends PxDsProseBlock {
  const PxDsProseCode(this.code);
  final String code;
}

/// A thematic break between parts.
class PxDsProseDivider extends PxDsProseBlock {
  const PxDsProseDivider();
}

/// A run of text inside a paragraph, a list item or a quote.
sealed class PxDsProseSpan {
  const PxDsProseSpan(this.text);
  final String text;
}

/// Plain text.
class PxDsProseText extends PxDsProseSpan {
  const PxDsProseText(super.text);
}

/// Emphasis, in italics.
class PxDsProseEmphasis extends PxDsProseSpan {
  const PxDsProseEmphasis(super.text);
}

/// Strong text, in bold.
class PxDsProseStrong extends PxDsProseSpan {
  const PxDsProseStrong(super.text);
}

/// Code inside a sentence.
class PxDsProseInlineCode extends PxDsProseSpan {
  const PxDsProseInlineCode(super.text);
}

/// A link. [target] goes to [PxDsProse.onLinkTap] as it is. The text says where the link goes.
class PxDsProseLink extends PxDsProseSpan {
  const PxDsProseLink(super.text, {required this.target});
  final String target;
}

/// Prose (CNT-01): long text people read top to bottom, such as an article or terms of use.
///
/// Give it typed [blocks]; there is no HTML or Markdown parser. The lines stay within the reading
/// measure, which grows with the reader's text size. It does not scroll: put it in a scroll view.
///
/// The page title stays outside, so headings start at level 2 ([headingStart]). The app opens the
/// links in [onLinkTap], which is required when there is a link.
class PxDsProse extends StatelessWidget {
  const PxDsProse({super.key, required this.blocks, this.variant = PxDsProseVariant.standard, this.headingStart = 2, this.onLinkTap})
      : assert(headingStart >= 2 && headingStart <= 6, 'headingStart goes from 2 to 6: level 1 is the page title');

  final List<PxDsProseBlock> blocks;
  final PxDsProseVariant variant;

  /// The level of a heading of depth 0.
  final int headingStart;
  final void Function(String target)? onLinkTap;

  int _level(PxDsProseHeading heading) => (headingStart + heading.depth).clamp(2, 6);

  double _spaceBetween(PxDsProseBlock above, PxDsProseBlock below) {
    final compact = variant == PxDsProseVariant.compact;
    if (above is PxDsProseHeading) return (compact ? PxDsSpace.s2 : PxDsSpace.s3).value;
    if (below is! PxDsProseHeading) return (compact ? PxDsSpace.s4 : PxDsSpace.s5).value;
    return switch (_level(below)) {
      2 => compact ? PxDsSpace.s8 : PxDsSpace.s10,
      3 => compact ? PxDsSpace.s6 : PxDsSpace.s8,
      _ => compact ? PxDsSpace.s5 : PxDsSpace.s6,
    }
        .value;
  }

  @override
  Widget build(BuildContext context) {
    assert(_headingsFollow(blocks), 'A heading skips a level: each one goes at most one deeper than the heading before');
    assert(_listsNestOnce(blocks), 'Lists nest once');
    final ds = PxDsThemeData.of(context);
    final body = (variant == PxDsProseVariant.compact ? ds.type.textBodyMd : ds.type.textBodyLg).copyWith(color: ds.colors.colorTextDefault);
    // The scaler can be non-linear, so the measure takes the scale the body text gets.
    final scale = MediaQuery.textScalerOf(context).scale(body.fontSize!) / body.fontSize!;

    return Align(
      alignment: AlignmentDirectional.topStart,
      heightFactor: 1,
      child: ConstrainedBox(
        constraints: BoxConstraints(maxWidth: PxDsTokens.layoutMeasureText * scale),
        child: FocusTraversalGroup(
          // The links of a paragraph share its box, so their order comes from the text, not from positions.
          policy: WidgetOrderTraversalPolicy(),
          child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
            for (final (i, block) in blocks.indexed) ...[
              if (i > 0) SizedBox(height: _spaceBetween(blocks[i - 1], block)),
              _block(context, ds, block, body),
            ],
          ]),
        ),
      ),
    );
  }

  Widget _block(BuildContext context, PxDsThemeData ds, PxDsProseBlock block, TextStyle body) => switch (block) {
        PxDsProseHeading() => _heading(ds, block),
        PxDsProseParagraph(:final spans) => Semantics(container: true, child: _SpanText(spans, style: body, onLinkTap: onLinkTap)),
        PxDsProseList() => _list(context, block, body),
        PxDsProseQuote() => _quote(ds, block, body),
        PxDsProseCode(:final code) => Semantics(
            container: true,
            child: DecoratedBox(
              decoration: BoxDecoration(
                color: ds.colors.colorSurfaceDefault,
                border: Border.all(color: ds.colors.colorBorderSubtle, width: PxDsTokens.borderWidthHairline),
                borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)),
              ),
              child: Padding(
                padding: EdgeInsets.symmetric(vertical: PxDsSpace.s4.value, horizontal: PxDsSpace.s6.value),
                child: Text(code, style: _codeStyle(ds)),
              ),
            ),
          ),
        PxDsProseDivider() => const PxDsDivider(),
      };

  Widget _heading(PxDsThemeData ds, PxDsProseHeading heading) {
    final level = _level(heading);
    final style = switch (level) {
      2 => ds.type.textHeadingMd,
      3 => ds.type.textHeadingSm,
      _ => ds.type.textTitleMd,
    };
    return Semantics(
      container: true,
      header: true,
      headingLevel: level,
      child: Text(heading.text, style: style.copyWith(color: ds.colors.colorTextDefault)),
    );
  }

  Widget _list(BuildContext context, PxDsProseList list, TextStyle body) {
    final markers = [for (var i = 1; i <= list.items.length; i++) list.ordered ? '$i.' : '•'];
    // One width for all, so the texts line up: the digits are not all as wide.
    final markerWidth = markers.toSet().map((m) => pxDsTextWidth(context, m, body)).fold(0.0, math.max).ceilToDouble();
    return Semantics(
      container: true,
      explicitChildNodes: true,
      role: SemanticsRole.list,
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
        for (final (i, item) in list.items.indexed) ...[
          if (i > 0) SizedBox(height: PxDsSpace.s2.value),
          Semantics(
            container: true,
            role: SemanticsRole.listItem,
            child: Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
              // The number is read, because the text may refer to it; the bullet is not.
              SizedBox(width: markerWidth, child: ExcludeSemantics(excluding: !list.ordered, child: Text(markers[i], textAlign: TextAlign.end, style: body))),
              SizedBox(width: PxDsSpace.s2.value),
              Expanded(
                child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
                  _SpanText(item.spans, style: body, onLinkTap: onLinkTap),
                  if (item.children case final nested?) ...[SizedBox(height: PxDsSpace.s2.value), _list(context, nested, body)],
                ]),
              ),
            ]),
          ),
        ],
      ]),
    );
  }

  Widget _quote(PxDsThemeData ds, PxDsProseQuote quote, TextStyle body) => Semantics(
        container: true,
        child: DecoratedBox(
          decoration: BoxDecoration(
            border: BorderDirectional(start: BorderSide(color: ds.colors.colorBorderSubtle, width: PxDsTokens.borderWidthThick)),
          ),
          child: Padding(
            padding: EdgeInsetsDirectional.only(start: PxDsTokens.borderWidthThick + PxDsSpace.s4.value),
            child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, mainAxisSize: MainAxisSize.min, children: [
              _SpanText(quote.spans, style: body, onLinkTap: onLinkTap),
              if (quote.source case final source?) ...[
                SizedBox(height: PxDsSpace.s2.value),
                Text(source, style: ds.type.textBodyMd.copyWith(color: ds.colors.colorTextMuted)),
              ],
            ]),
          ),
        ),
      );
}

/// `text-code-md` at the size of `text-body-md`: no text is drawn under 16.
TextStyle _codeStyle(PxDsThemeData ds) =>
    ds.type.textCodeMd.copyWith(fontSize: ds.type.textBodyMd.fontSize, height: ds.type.textBodyMd.height, color: ds.colors.colorTextDefault);

bool _headingsFollow(List<PxDsProseBlock> blocks) {
  var depth = -1;
  for (final heading in blocks.whereType<PxDsProseHeading>()) {
    if (heading.depth > depth + 1) return false;
    depth = heading.depth;
  }
  return true;
}

bool _listsNestOnce(List<PxDsProseBlock> blocks) =>
    blocks.whereType<PxDsProseList>().every((list) => list.items.every((item) => item.children?.items.every((nested) => nested.children == null) ?? true));

/// Text with links. The link spans carry the tap and the semantics (a node of its own with the link
/// flag, which can go over several lines). A span cannot take focus, so each link also has an
/// invisible focus node over the text, and the ring is painted around its lines.
class _SpanText extends StatefulWidget {
  const _SpanText(this.spans, {required this.style, required this.onLinkTap});
  final List<PxDsProseSpan> spans;
  final TextStyle style;
  final void Function(String target)? onLinkTap;

  @override
  State<_SpanText> createState() => _SpanTextState();
}

class _SpanTextState extends State<_SpanText> {
  final _textKey = GlobalKey();

  /// One per link, by its place among the links.
  final _taps = <TapGestureRecognizer>[];
  int? _hovered;
  int? _ringed;

  List<PxDsProseLink> get _links => widget.spans.whereType<PxDsProseLink>().toList();

  @override
  void initState() {
    super.initState();
    _syncTaps();
  }

  @override
  void didUpdateWidget(_SpanText old) {
    super.didUpdateWidget(old);
    _syncTaps();
  }

  @override
  void dispose() {
    for (final tap in _taps) {
      tap.dispose();
    }
    super.dispose();
  }

  void _syncTaps() {
    final count = _links.length;
    assert(count == 0 || widget.onLinkTap != null, 'PxDsProse needs onLinkTap when it has links');
    while (_taps.length < count) {
      final index = _taps.length;
      _taps.add(TapGestureRecognizer()..onTap = () => _open(index));
    }
    while (_taps.length > count) {
      _taps.removeLast().dispose();
    }
    if ((_hovered ?? -1) >= count) _hovered = null;
    if ((_ringed ?? -1) >= count) _ringed = null;
  }

  void _open(int link) => widget.onLinkTap?.call(_links[link].target);

  RenderParagraph? _paragraph() {
    RenderParagraph? found;
    void visit(RenderObject node) {
      if (node is RenderParagraph) {
        found = node;
      } else {
        node.visitChildren(visit);
      }
    }

    final root = _textKey.currentContext?.findRenderObject();
    if (root != null) visit(root);
    return found;
  }

  /// The boxes of a link, one per line.
  List<Rect> _boxes(int link) {
    var offset = 0;
    var index = 0;
    for (final span in widget.spans) {
      if (span is PxDsProseLink && index++ == link) {
        final selection = TextSelection(baseOffset: offset, extentOffset: offset + span.text.length);
        return [for (final box in _paragraph()?.getBoxesForSelection(selection) ?? const <TextBox>[]) box.toRect()];
      }
      offset += span.text.length;
    }
    return const [];
  }

  void _onFocus(int link, bool focused) {
    if (!focused) return;
    final boxes = _boxes(link);
    // Focus scrolled to the whole text; in a long one the link can still be off screen.
    if (boxes.isNotEmpty) _paragraph()?.showOnScreen(rect: boxes.first.inflate(PxDsSpace.s2.value));
  }

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    // Text applies the bold text setting to its own style only, so a span that sets a weight repeats it.
    final bold = MediaQuery.boldTextOf(context);
    var link = 0;
    final spans = [
      for (final span in widget.spans)
        switch (span) {
          PxDsProseText() => TextSpan(text: span.text),
          PxDsProseEmphasis() => TextSpan(text: span.text, style: const TextStyle(fontStyle: FontStyle.italic)),
          PxDsProseStrong() => TextSpan(text: span.text, style: const TextStyle(fontWeight: FontWeight.w700)),
          PxDsProseInlineCode() =>
            TextSpan(text: span.text, style: _codeStyle(ds).copyWith(backgroundColor: ds.colors.colorSurfaceSunken, fontWeight: bold ? FontWeight.bold : null)),
          PxDsProseLink() => _linkSpan(ds, span, link++),
        },
    ];
    final text = Text.rich(TextSpan(children: spans), key: _textKey, style: widget.style);
    if (link == 0) return text;
    final ringed = _ringed;

    return Stack(clipBehavior: Clip.none, children: [
      CustomPaint(
        key: ringed == null ? null : const Key('px-focus-ring'),
        foregroundPainter: ringed == null ? null : _RingPainter(boxes: () => _boxes(ringed), color: ds.colors.colorFocusRing),
        child: text,
      ),
      for (var i = 0; i < link; i++)
        Positioned.fill(
          child: IgnorePointer(
            child: FocusableActionDetector(
              includeFocusSemantics: false,
              onFocusChange: (focused) => _onFocus(i, focused),
              onShowFocusHighlight: (show) => setState(() => _ringed = show ? i : (_ringed == i ? null : _ringed)),
              actions: {
                ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: (_) => _open(i)),
                ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: (_) => _open(i)),
              },
              child: const SizedBox.expand(),
            ),
          ),
        ),
    ]);
  }

  TextSpan _linkSpan(PxDsThemeData ds, PxDsProseLink span, int index) {
    final color = _hovered == index ? ds.colors.colorTextLinkHover : ds.colors.colorTextLink;
    return TextSpan(
      text: span.text,
      style: TextStyle(color: color, decoration: TextDecoration.underline, decorationColor: color),
      recognizer: _taps[index],
      onEnter: (_) => setState(() => _hovered = index),
      onExit: (_) {
        // Also called when the text goes away under the pointer.
        if (mounted && _hovered == index) setState(() => _hovered = null);
      },
    );
  }
}

class _RingPainter extends CustomPainter {
  const _RingPainter({required this.boxes, required this.color});

  /// Read when painting: the lines are known only after layout.
  final List<Rect> Function() boxes;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final ring = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = PxDsTokens.borderWidthFocus
      ..color = color;
    for (final box in boxes()) {
      canvas.drawRRect(RRect.fromRectAndRadius(box.inflate(PxDsTokens.borderWidthFocus), const Radius.circular(PxDsTokens.radiusSm)), ring);
    }
  }

  // The text can change its lines without a new link or colour.
  @override
  bool shouldRepaint(_RingPainter old) => true;

  // Under the pointer there is only the text.
  @override
  bool? hitTest(Offset position) => false;
}
