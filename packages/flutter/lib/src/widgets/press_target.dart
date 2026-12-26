import 'package:flutter/widgets.dart';

import '../icons/icons.g.dart';
import '../tokens/tokens.g.dart';
import 'icon.dart';
import 'selection_row.dart';
import 'theme_access.dart';

/// Hover, press, focus and activation for a custom control. Internal. It adds no semantics: the
/// control writes its own.
class PressTarget extends StatefulWidget {
  const PressTarget({super.key, required this.onTap, required this.builder, this.focusNode});
  final VoidCallback? onTap;
  final FocusNode? focusNode;
  final Widget Function(Set<WidgetState> states) builder;

  @override
  State<PressTarget> createState() => _PressTargetState();
}

class _PressTargetState extends State<PressTarget> {
  final _states = <WidgetState>{};

  void _set(WidgetState s, bool on) {
    if (on == _states.contains(s)) return;
    setState(() => on ? _states.add(s) : _states.remove(s));
  }

  @override
  Widget build(BuildContext context) {
    final enabled = widget.onTap != null;
    Object? activate(Intent _) {
      widget.onTap?.call();
      return null;
    }

    return FocusableActionDetector(
      enabled: enabled,
      focusNode: widget.focusNode,
      mouseCursor: enabled ? SystemMouseCursors.click : SystemMouseCursors.basic,
      onShowFocusHighlight: (v) => _set(WidgetState.focused, v),
      onShowHoverHighlight: (v) => _set(WidgetState.hovered, v),
      actions: {
        ActivateIntent: CallbackAction<ActivateIntent>(onInvoke: activate),
        ButtonActivateIntent: CallbackAction<ButtonActivateIntent>(onInvoke: activate),
      },
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        excludeFromSemantics: true,
        onTap: widget.onTap,
        onTapDown: enabled ? (_) => _set(WidgetState.pressed, true) : null,
        onTapUp: enabled ? (_) => _set(WidgetState.pressed, false) : null,
        onTapCancel: enabled ? () => _set(WidgetState.pressed, false) : null,
        child: widget.builder({..._states, if (!enabled) WidgetState.disabled}),
      ),
    );
  }
}

/// Internal. The focus ring just outside [child], over whatever is next to it, so no mark is covered.
class OutsideFocusRing extends StatelessWidget {
  const OutsideFocusRing({super.key, required this.focused, required this.child, this.radius = PxDsTokens.radiusMd, this.fit = StackFit.expand});
  final bool focused;

  /// The corner radius of [child].
  final double radius;

  /// [StackFit.passthrough] when the height comes from [child].
  final StackFit fit;
  final Widget child;

  @override
  Widget build(BuildContext context) => Stack(clipBehavior: Clip.none, fit: fit, children: [
        child,
        if (focused)
          Positioned.fill(
            left: -PxDsTokens.borderWidthFocus,
            top: -PxDsTokens.borderWidthFocus,
            right: -PxDsTokens.borderWidthFocus,
            bottom: -PxDsTokens.borderWidthFocus,
            child: IgnorePointer(
              child: DecoratedBox(
                key: const Key('px-focus-ring'),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.all(Radius.circular(radius + PxDsTokens.borderWidthFocus)),
                  border: Border.all(color: PxDsThemeData.of(context).colors.colorFocusRing, width: PxDsTokens.borderWidthFocus),
                ),
              ),
            ),
          ),
      ]);
}

/// A 48 dp button with an icon and a spoken name. Internal.
class SquareIconButton extends StatelessWidget {
  const SquareIconButton({super.key, required this.label, required this.icon, required this.onTap});
  final String label;
  final PxDsIconData icon;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final c = PxDsThemeData.of(context).colors;
    final button = SizedBox.square(
      dimension: PxDsTokens.sizeControlLg,
      child: PressTarget(
        onTap: onTap,
        builder: (states) => OutsideFocusRing(
          focused: states.contains(WidgetState.focused),
          child: Container(
            alignment: Alignment.center,
            decoration: BoxDecoration(borderRadius: const BorderRadius.all(Radius.circular(PxDsTokens.radiusMd)), color: pxDsStateLayer(states, c.colorTextDefault)),
            child: PxDsIcon(icon, color: c.colorTextDefault),
          ),
        ),
      ),
    );
    return Semantics(
      container: true,
      excludeSemantics: true,
      button: true,
      enabled: onTap != null,
      label: label,
      onTap: onTap,
      child: onTap == null ? Opacity(opacity: PxDsTokens.opacityDisabled, child: button) : button,
    );
  }
}
