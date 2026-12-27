import 'dart:async';

import 'package:flutter/semantics.dart';
import 'package:material_ui/material_ui.dart';

import '../tokens/tokens.g.dart';
import '../icons/icons.g.dart';
import 'icon.dart';
import 'theme_access.dart';

enum PxDsButtonVariant { primary, secondary, ghost, danger }

enum PxDsButtonSize { sm, md, lg }

/// Button (ACT-01). Built on Material's [TextButton] for focus, keyboard, semantics and touch
/// target; every colour, size and shape comes from the tokens.
///
/// * `primary`: the one main action per view. `secondary`: outlined. `ghost`: no fill until
///   hover or press. `danger`: destructive, behind a confirmation.
/// * Size defaults to `lg` (48, the touch default on mobile). `sm` keeps a 48 hit area.
/// * Hover and press add a state layer of the label colour (opacity-state-hover / -pressed);
///   focus draws the 2px focus ring; disabled uses opacity-disabled.
/// * `loading` shows that the action is running: taps are ignored, the label stays, and a spinner
///   shows before it after one second (a quick action never flashes one). The spinner's space is
///   kept from the start, so the button does not resize when it appears. With reduced motion the
///   spinner holds still. `loadingLabel` is read as the button's value and announced once.
///   Screen readers get a disabled button with no tap action until it ends; it keeps keyboard
///   focus and its look, so nothing loses contrast.
class PxDsButton extends StatefulWidget {
  const PxDsButton({
    super.key,
    required this.label,
    required this.onPressed,
    this.variant = PxDsButtonVariant.primary,
    this.size = PxDsButtonSize.lg,
    this.loading = false,
    this.loadingLabel,
    this.icon,
  });

  /// A verb in sentence case: "Save changes", not "OK".
  final String label;

  /// Null disables the button.
  final VoidCallback? onPressed;
  final PxDsButtonVariant variant;
  final PxDsButtonSize size;

  /// Shows the loading state: taps are ignored until it is false again.
  final bool loading;

  /// Screen reader text for the loading state ("Saving"). Announced once when loading starts.
  final String? loadingLabel;

  /// Decorative icon before the label; the label still says what the button does. Pass the one that
  /// matches the reading direction, such as a caret for going back. The loading spinner takes its place.
  final PxDsIconData? icon;

  @override
  State<PxDsButton> createState() => _PxDsButtonState();
}

class _PxDsButtonState extends State<PxDsButton> with SingleTickerProviderStateMixin {
  static const _spinnerDelay = Duration(seconds: 1);
  static const double _spinnerSize = 16;

  late final AnimationController _spin = AnimationController(vsync: this, duration: const Duration(seconds: 1));
  final _focusNode = FocusNode(debugLabel: 'PxDsButton');
  Timer? _timer;
  bool _focused = false;
  bool _showSpinner = false;
  bool _reduceMotion = false;

  @override
  void initState() {
    super.initState();
    if (widget.loading) _startLoading();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _reduceMotion = MediaQuery.maybeDisableAnimationsOf(context) ?? false;
    _syncSpin();
  }

  @override
  void didUpdateWidget(PxDsButton old) {
    super.didUpdateWidget(old);
    if (widget.loading && !old.loading) _startLoading();
    if (!widget.loading && old.loading) _stopLoading();
  }

  @override
  void dispose() {
    _timer?.cancel();
    _spin.dispose();
    _focusNode.dispose();
    super.dispose();
  }

  void _startLoading() {
    _timer?.cancel();
    _timer = Timer(_spinnerDelay, () {
      if (!mounted) return;
      setState(() => _showSpinner = true);
      _syncSpin();
    });
    final message = widget.loadingLabel;
    if (message != null) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (!mounted || !widget.loading) return;
        SemanticsService.sendAnnouncement(View.of(context), message, Directionality.of(context));
      });
    }
  }

  void _stopLoading() {
    _timer?.cancel();
    _showSpinner = false;
    _spin.stop();
  }

  /// Spins only while the spinner shows and motion is allowed.
  void _syncSpin() {
    if (_showSpinner && !_reduceMotion) {
      if (!_spin.isAnimating) _spin.repeat();
    } else {
      _spin.stop();
    }
  }

  @override
  Widget build(BuildContext context) {
    final variant = widget.variant;
    final size = widget.size;
    final label = widget.label;
    final loading = widget.loading;
    final ds = PxDsThemeData.of(context);
    final c = ds.colors;
    final (Color bg, Color fg) = switch (variant) {
      PxDsButtonVariant.primary => (c.colorActionPrimaryBg, c.colorActionPrimaryFg),
      PxDsButtonVariant.secondary => (c.colorActionSecondaryBg, c.colorActionSecondaryFg),
      PxDsButtonVariant.ghost => (const Color(0x00000000), c.colorActionSecondaryFg),
      PxDsButtonVariant.danger => (c.colorActionDestructiveBg, c.colorActionDestructiveFg),
    };
    final (double height, double padding, TextStyle text) = switch (size) {
      PxDsButtonSize.sm => (PxDsTokens.sizeControlSm, PxDsTokens.space3, ds.type.textTitleSm),
      PxDsButtonSize.md => (PxDsTokens.sizeControlMd, PxDsTokens.space4, ds.type.textTitleSm),
      PxDsButtonSize.lg => (PxDsTokens.sizeControlLg, PxDsTokens.space5, ds.type.textTitleSm),
    };
    final style = ButtonStyle(
      backgroundColor: WidgetStatePropertyAll(bg),
      foregroundColor: WidgetStatePropertyAll(fg),
      overlayColor: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.pressed)) return fg.withValues(alpha: PxDsTokens.opacityStatePressed);
        if (s.contains(WidgetState.hovered)) return fg.withValues(alpha: PxDsTokens.opacityStateHover);
        return null;
      }),
      side: WidgetStateProperty.resolveWith((s) {
        if (s.contains(WidgetState.focused)) return BorderSide(color: c.colorFocusRing, width: PxDsTokens.borderWidthFocus);
        if (variant == PxDsButtonVariant.secondary) {
          return BorderSide(color: s.contains(WidgetState.hovered) ? c.colorBorderStrong : c.colorBorderControl, width: PxDsTokens.borderWidthHairline);
        }
        return BorderSide.none;
      }),
      shape: const WidgetStatePropertyAll(RoundedRectangleBorder(borderRadius: BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)))),
      minimumSize: WidgetStatePropertyAll(Size(height, height)),
      padding: WidgetStatePropertyAll(EdgeInsets.symmetric(horizontal: padding)),
      textStyle: WidgetStatePropertyAll(text),
      elevation: const WidgetStatePropertyAll(0),
      tapTargetSize: MaterialTapTargetSize.padded,
      animationDuration: PxDsTokens.motionDurationFast,
    );
    Widget content = Text(label);
    final icon = widget.icon;
    if (icon != null && !loading) {
      content = Row(mainAxisSize: MainAxisSize.min, children: [
        PxDsIcon(icon, size: _spinnerSize, color: fg),
        const SizedBox(width: PxDsTokens.space2),
        Flexible(child: content),
      ]);
    }
    if (loading) {
      Widget spinner = PxDsIcon(PxDsIcons.circleNotch, size: _spinnerSize, color: fg);
      if (!_reduceMotion) spinner = RotationTransition(turns: _spin, child: spinner);
      content = Row(mainAxisSize: MainAxisSize.min, children: [
        SizedBox.square(dimension: _spinnerSize, child: _showSpinner ? spinner : null),
        const SizedBox(width: PxDsTokens.space2),
        Flexible(child: content),
      ]);
    }
    // While loading the button stays enabled-looking and focusable; the tap does nothing.
    final VoidCallback? onPressed = loading ? () {} : widget.onPressed;
    final enabled = !loading && widget.onPressed != null;
    final focusable = onPressed != null;
    Widget button = TextButton(
      focusNode: _focusNode,
      onFocusChange: (f) => setState(() => _focused = f),
      onPressed: onPressed,
      style: style,
      child: content,
    );
    if (widget.onPressed == null && !loading) button = Opacity(opacity: PxDsTokens.opacityDisabled, child: button);
    // The button's semantics are written here, in every state, so that the node a screen reader is
    // on stays the same when loading starts: TextButton would report it as enabled and tappable.
    return Semantics(
      container: true,
      button: true,
      enabled: enabled,
      label: label,
      value: loading ? widget.loadingLabel : null,
      onTap: enabled ? widget.onPressed : null,
      focusable: focusable,
      focused: focusable ? _focused : null,
      onFocus: focusable ? _focusNode.requestFocus : null,
      excludeSemantics: true,
      child: button,
    );
  }
}
