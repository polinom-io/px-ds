// The app's side menu, the same in the wide window, the drawer's entries and the NAV-02 demo (PAT-10).
import 'package:material_ui/material_ui.dart';
import 'package:px_ds/px_ds.dart';
import 'package:px_ds_example/catalog/common.dart';

/// The side menu of a wide window; the menu button goes through these in order (PAT-10).
enum SideMenu { compact, full, hidden }

/// What Flutter gives a build; the fallback is the version of this app's pubspec.
const appVersion = String.fromEnvironment('FLUTTER_BUILD_NAME', defaultValue: '1.18.0'); // x-release-please-version
const buildNumber = String.fromEnvironment('FLUTTER_BUILD_NUMBER');

/// The short commit of the build, given by `tool/build.sh`.
const buildSha = String.fromEnvironment('BUILD_SHA');

/// "1.2.3 (build) sha", leaving out what the build does not have.
String versionLabel(String version, {String number = buildNumber, String sha = buildSha}) =>
    [version, if (number.isNotEmpty) '($number)', if (sha.isNotEmpty) sha].join(' ');

/// Destinations at the top, Settings and the version at the foot.
class AppSideMenu extends StatelessWidget {
  const AppSideMenu({super.key, required this.destinations, required this.selectedIndex, required this.onSelected, required this.extended, required this.side, required this.settingsSelected, required this.onSettings, this.settingsKey});

  final List<PxDsDestination> destinations;
  final int? selectedIndex;
  final ValueChanged<int> onSelected;
  final bool extended;
  final PxDsSide side;
  final bool settingsSelected;
  final VoidCallback onSettings;
  final Key? settingsKey;

  @override
  Widget build(BuildContext context) => IntrinsicWidth(
        child: Column(mainAxisAlignment: MainAxisAlignment.spaceBetween, crossAxisAlignment: CrossAxisAlignment.stretch, children: [
          PxDsSideNavigation(label: context.l10n.main, extended: extended, side: side, destinations: destinations, selectedIndex: selectedIndex, onSelected: onSelected),
          Column(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
            PxDsSideNavigationAction(
              key: settingsKey,
              extended: extended,
              side: side,
              destination: PxDsDestination(label: context.l10n.settings, icon: PxDsIcons.gear, selectedIcon: PxDsIcons.gearFill),
              selected: settingsSelected,
              onPressed: onSettings,
            ),
            // The compact rail is too narrow for the word.
            PxDsAppVersion(label: extended ? context.l10n.version(versionLabel(appVersion)) : 'v$appVersion', side: side),
          ]),
        ]),
      );
}
