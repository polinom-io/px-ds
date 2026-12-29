// What every catalog page shares (docs/reference-apps.md).
import 'package:intl/intl.dart' show DateFormat, NumberFormat;
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/l10n/app_localizations.dart';

const gap = SizedBox(height: PxDsTokens.space4);

/// The app's strings, and numbers and dates in its language (lib/l10n, UX-65 and UX-66).
extension AppLanguage on BuildContext {
  AppLocalizations get l10n => AppLocalizations.of(this);
  String get _locale => Localizations.localeOf(this).toString();
  String number(num value, {int? decimals}) =>
      (decimals == null ? NumberFormat.decimalPattern(_locale) : NumberFormat.decimalPatternDigits(locale: _locale, decimalDigits: decimals)).format(value);
  String date(DateTime day) => DateFormat.yMMMd(_locale).format(day);
}

TextStyle bodyStyle(BuildContext context) {
  final ds = PxDsThemeData.of(context);
  return ds.type.textBodyMd.copyWith(color: ds.colors.colorTextDefault);
}

/// One component under its own heading, with its inventory ID (spec 2.3).
class Demo extends StatelessWidget {
  Demo({required this.id, required this.name, required this.children}) : super(key: Key('demo-${id.toLowerCase()}'));

  final String id;
  final String name;
  final List<Widget> children;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    return Padding(
      padding: const EdgeInsets.only(bottom: PxDsTokens.space8),
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Semantics(header: true, child: Text('$name · $id', style: ds.type.textTitleMd.copyWith(color: ds.colors.colorTextDefault))),
        const SizedBox(height: PxDsTokens.space3),
        ...children,
      ]),
    );
  }
}

/// A destination: its title, and its content or one tab per category.
class CatalogPage extends StatelessWidget {
  const CatalogPage({super.key, required this.title, required this.child, this.onBack, this.backKey});

  final String title;
  final Widget child;

  /// Set on a screen that is left by going back: the control sits on the title's row.
  final VoidCallback? onBack;
  final Key? backKey;

  @override
  Widget build(BuildContext context) {
    final ds = PxDsThemeData.of(context);
    return SingleChildScrollView(
      padding: const EdgeInsets.all(PxDsTokens.space3), // 12, so the calendar fits a 360 dp phone
      child: Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
        Row(children: [
          if (onBack != null) ...[
            IconButton(
              key: backKey,
              tooltip: context.l10n.back,
              onPressed: onBack,
              constraints: const BoxConstraints(minWidth: PxDsTokens.sizeControlLg, minHeight: PxDsTokens.sizeControlLg),
              icon: PxDsIcon(
                Directionality.of(context) == TextDirection.rtl ? PxDsIcons.caretRight : PxDsIcons.caretLeft,
                size: PxDsTokens.sizeIconLg,
                color: ds.colors.colorTextDefault,
              ),
            ),
            const SizedBox(width: PxDsTokens.space2),
          ],
          Expanded(child: Semantics(header: true, child: Text(title, style: ds.type.textHeadingLg.copyWith(color: ds.colors.colorTextDefault)))),
        ]),
        gap,
        child,
      ]),
    );
  }
}

/// The content of a tab, found by `tab-<category>` (spec 6.4).
Widget tabContent(String category, List<Widget> demos) =>
    Column(key: Key('tab-$category'), crossAxisAlignment: CrossAxisAlignment.stretch, children: demos);

/// A full screen opened from a page, with its way back.
class FullScreen extends StatelessWidget {
  const FullScreen({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context) => Scaffold(
        backgroundColor: PxDsThemeData.of(context).colors.colorSurfacePage,
        body: SafeArea(child: child),
      );
}

Widget backButton(BuildContext context) => Align(
      alignment: AlignmentDirectional.centerStart,
      child: PxDsButton(
        label: context.l10n.back,
        icon: Directionality.of(context) == TextDirection.rtl ? PxDsIcons.caretRight : PxDsIcons.caretLeft,
        variant: PxDsButtonVariant.ghost, onPressed: () => Navigator.of(context).pop()),
    );
