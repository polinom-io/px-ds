import 'package:material_ui/material_ui.dart';

import 'dialog_panel.dart';
import 'theme_access.dart';

/// Shows a [PxDsDialog] as a modal route over a color-scrim backdrop and returns what it was
/// closed with: the value an action passes to `Navigator.pop`, or null when dismissed.
///
/// * Dismissible by the close button, the system back gesture, Esc and a tap on the backdrop,
///   except with [alert], which only closes through its actions.
/// * Focus moves into the dialog and returns to what opened it when it closes; the page behind is
///   hidden from screen readers.
Future<T?> showPxDsDialog<T>({
  required BuildContext context,
  required String title,
  Widget? body,
  String? message,
  List<Widget> actions = const [],
  bool alert = false,
}) {
  final c = PxDsThemeData.of(context).colors;
  return showDialog<T>(
    context: context,
    barrierColor: c.colorScrim,
    barrierDismissible: !alert,
    barrierLabel: MaterialLocalizations.of(context).modalBarrierDismissLabel,
    builder: (context) => PxDsDialog(title: title, message: message, actions: actions, alert: alert, child: body),
  );
}

/// Modal / Dialog (OVL-01), including the Alert dialog variant. Usually shown with
/// [showPxDsDialog]; the widget itself is the panel only.
///
/// * [title] is phrased as the question or the task ("Delete this entry?") and names the dialog
///   for screen readers.
/// * [actions] are buttons, the safe one first; they sit at the end and stack when there is no
///   room. Each action pops the route with its result.
/// * [alert]: a decision that needs an answer (destructive or irreversible). No close button,
///   no backdrop dismiss, and screen readers announce it as an alert dialog.
/// * Panel: color-surface-overlay, hairline color-border-subtle, radius-xl, shadow-4; at most
///   560 wide with a space-4 margin to the screen edge. The body scrolls when it is too tall.
class PxDsDialog extends StatelessWidget {
  const PxDsDialog({super.key, required this.title, this.message, this.child, this.actions = const [], this.alert = false});

  final String title;

  /// Plain body text. Use [child] for anything richer.
  final String? message;
  final Widget? child;
  final List<Widget> actions;
  final bool alert;

  @override
  Widget build(BuildContext context) => DialogPanel(title: title, alert: alert, actions: actions, child: child ?? Text(message ?? ''));
}
