import 'dart:math' as math;

import 'package:flutter/services.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.g.dart';
import 'theme_access.dart';

/// The still background before anything moves, so the start is not lost behind the system's splash
/// screen, and the time the finished picture stays. There are no tokens for them.
const Duration _lead = Duration(milliseconds: 200);
const Duration _hold = Duration(milliseconds: 600);

/// Launch animation (FBK-09): the app's icon over a brand background, shown once, then the app.
///
/// * [child] is built from the start, so the animation delays no loading. Until the end it takes no
///   focus, taps or screen reader reading.
/// * After a short pause a circle grows from the centre, [icon] grows into place, [wordmark] comes
///   up below it, they hold and the layer fades out: about 1.8 s. A tap, Enter or Esc skips it.
/// * A new [replay] value runs it again, over the app as it is.
/// * With the system's reduced motion icon and wordmark only fade; nothing moves or scales.
/// * With [animate] false, for an app setting, the app shows at once.
/// * Put it above the app's first screen, so it runs once per cold start.
class PxDsLaunch extends StatefulWidget {
  const PxDsLaunch({super.key, required this.icon, required this.label, required this.child, this.wordmark, this.animate = true, this.replay, this.color});

  /// The app's own icon, unchanged.
  final Widget icon;

  /// The app's name, read by screen readers.
  final String label;
  final Widget child;
  final bool animate;

  /// The brand's name below the icon. Its default text colour is the one for this background.
  final Widget? wordmark;

  /// Change it to run the animation again.
  final Object? replay;

  /// The circle's colour, when the logo needs its brand's own ground: give the theme's
  /// `colorSurfacePage`, and the logo variant for that light or dark ground. The circle then grows
  /// over `color-surface-sunken`. Null: the primary action fill over the page colour.
  final Color? color;

  @override
  State<PxDsLaunch> createState() => _PxDsLaunchState();
}

class _PxDsLaunchState extends State<PxDsLaunch> with SingleTickerProviderStateMixin {
  static final Duration _total = _lead + PxDsTokens.motionDurationSlow * 3 + _hold + PxDsTokens.motionDurationMedium;

  late final AnimationController _controller;
  final _app = FocusScopeNode(debugLabel: 'PxDsLaunch app');
  late var _showing = widget.animate;

  @override
  void initState() {
    super.initState();
    // Preserve: with reduced motion the fades keep their time; the widget itself stops the movement.
    _controller = AnimationController(vsync: this, duration: _total, animationBehavior: AnimationBehavior.preserve);
    _controller.addStatusListener((status) {
      if (status == AnimationStatus.completed) _finish();
    });
    if (_showing) _controller.forward();
  }

  @override
  void didUpdateWidget(PxDsLaunch old) {
    super.didUpdateWidget(old);
    if (widget.replay == old.replay || !widget.animate) return;
    _showing = true;
    _controller.forward(from: 0);
  }

  @override
  void dispose() {
    _controller.dispose();
    _app.dispose();
    super.dispose();
  }

  void _finish() {
    if (!_showing) return;
    _controller.stop();
    setState(() => _showing = false);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _app.requestFocus();
    });
  }

  /// How far [time] is through the part that starts at [from] and lasts [length].
  double _part(Duration time, Duration from, Duration length, Curve curve) =>
      curve.transform(((time - from).inMicroseconds / length.inMicroseconds).clamp(0, 1));

  @override
  Widget build(BuildContext context) => Stack(
        fit: StackFit.passthrough,
        children: [
          ExcludeSemantics(
            excluding: _showing,
            child: ExcludeFocus(
              excluding: _showing,
              child: FocusScope(node: _app, child: widget.child),
            ),
          ),
          if (_showing) Positioned.fill(child: _layer(context)),
        ],
      );

  Widget _layer(BuildContext context) {
    final c = PxDsThemeData.of(context).colors;
    final still = MediaQuery.disableAnimationsOf(context);
    const slow = PxDsTokens.motionDurationSlow;
    final grow = _lead;
    final enter = grow + slow;
    final name = enter + slow;
    final leave = name + slow + _hold;
    final ds = PxDsThemeData.of(context);
    return Focus(
      autofocus: true,
      onKeyEvent: (_, event) {
        final skip = event.logicalKey == LogicalKeyboardKey.enter || event.logicalKey == LogicalKeyboardKey.escape;
        if (!skip || event is! KeyDownEvent) return KeyEventResult.ignored;
        _finish();
        return KeyEventResult.handled;
      },
      child: Semantics(
        container: true,
        liveRegion: true,
        label: widget.label,
        onTap: _finish,
        excludeSemantics: true,
        child: GestureDetector(
          key: const Key('px-launch'),
          behavior: HitTestBehavior.opaque,
          onTap: _finish,
          child: LayoutBuilder(builder: (context, box) {
            // Wide enough to cover the corners.
            final diameter = math.sqrt(box.maxWidth * box.maxWidth + box.maxHeight * box.maxHeight);
            return AnimatedBuilder(
              animation: _controller,
              builder: (context, _) {
                final time = _total * _controller.value;
                final grown = still ? 1.0 : _part(time, grow, slow, PxDsTokens.motionEasingEnter);
                final entered = _part(time, enter, slow, PxDsTokens.motionEasingEnter);
                final named = _part(time, name, slow, PxDsTokens.motionEasingEnter);
                final left = _part(time, leave, PxDsTokens.motionDurationMedium, PxDsTokens.motionEasingExit);
                return Opacity(
                  opacity: 1 - left,
                  child: ColoredBox(
                    color: widget.color == null ? c.colorSurfacePage : c.colorSurfaceSunken,
                    child: Stack(alignment: Alignment.center, children: [
                      Positioned(
                        left: (box.maxWidth - diameter) / 2,
                        top: (box.maxHeight - diameter) / 2,
                        width: diameter,
                        height: diameter,
                        child: Transform.scale(
                          key: const Key('px-launch-circle'),
                          scale: grown,
                          child: DecoratedBox(decoration: BoxDecoration(color: widget.color ?? c.colorActionPrimaryBg, shape: BoxShape.circle)),
                        ),
                      ),
                      Column(mainAxisSize: MainAxisSize.min, children: [
                        Opacity(
                          opacity: entered,
                          child: Transform.scale(key: const Key('px-launch-icon'), scale: still ? 1 : 0.5 + 0.5 * entered, child: widget.icon),
                        ),
                        if (widget.wordmark != null) ...[
                          const SizedBox(height: PxDsTokens.space4),
                          Opacity(
                            key: const Key('px-launch-wordmark'),
                            opacity: named,
                            child: Transform.translate(
                              offset: Offset(0, still ? 0 : PxDsTokens.space4 * (1 - named)),
                              child: DefaultTextStyle(style: ds.type.textHeadingMd.copyWith(color: widget.color == null ? c.colorActionPrimaryFg : c.colorTextDefault), textAlign: TextAlign.center, child: widget.wordmark!),
                            ),
                          ),
                        ],
                      ]),
                    ]),
                  ),
                );
              },
            );
          }),
        ),
      ),
    );
  }
}
