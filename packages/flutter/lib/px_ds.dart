/// Polinom.io Design System for Flutter.
///
/// Add the theme extensions to your [ThemeData]:
///
/// ```dart
/// ThemeData(extensions: PxDsTheme.extensions(PxDsBrand.treatmint, Brightness.light))
/// ```
///
/// then use the widgets (`PxDsButton`, `PxDsTextField`, `PxDsCheckbox`, `PxDsRadioGroup`, `PxDsSelect`, `PxDsBodyOutline`, `PxDsSwitch`, `PxDsSlider`, `PxDsTabs`,
/// `PxDsBottomNavigation`, `PxDsSideNavigation`, `PxDsSideNavigationAction`,
/// `showPxDsDialog`, `showPxDsDrawer`, `PxDsAppBar`, `PxDsAppVersion`, `PxDsLaunch`, `PxDsCard`, `PxDsArticleCard`, `PxDsAlert`, `PxDsEmptyState`, `PxDsIcon`, `PxDsFlag`, `PxDsCalendar`,
/// `showPxDsDateTimePicker`, `PxDsListRow`, `PxDsTable`, `PxDsStat`, `PxDsProse`, `PxDsRefresh`, and the layout primitives `PxDsBox`, `PxDsStack`,
/// `PxDsGrid`, `PxDsContainer`, `PxDsDivider`, `PxDsVisuallyHidden`) or
/// read the tokens with `Theme.of(context).extension<PxDsColors>()!`.
library;

export 'body_regions.dart';
export 'src/body/body_regions.g.dart';
export 'src/flags/flags.g.dart';
export 'src/icons/icons.g.dart';
export 'src/tokens/tokens.g.dart';
export 'src/widgets/alert.dart';
export 'src/widgets/app_bar.dart';
export 'src/widgets/app_version.dart';
export 'src/widgets/article_card.dart';
export 'src/widgets/body_outline.dart';
export 'src/widgets/bottom_navigation.dart';
export 'src/widgets/box.dart';
export 'src/widgets/button.dart';
export 'src/widgets/calendar.dart';
export 'src/widgets/card.dart';
export 'src/widgets/checkbox.dart';
export 'src/widgets/container.dart';
export 'src/widgets/date_time_picker.dart';
export 'src/widgets/destination.dart' show PxDsDestination, PxDsSide;
export 'src/widgets/dialog.dart';
export 'src/widgets/divider.dart';
export 'src/widgets/drawer.dart';
export 'src/widgets/empty_state.dart';
export 'src/widgets/flag.dart';
export 'src/widgets/grid.dart';
export 'src/widgets/icon.dart';
export 'src/widgets/launch.dart';
export 'src/widgets/layout_tokens.dart';
export 'src/widgets/list_row.dart';
export 'src/widgets/pain_scale.dart';
export 'src/widgets/prose.dart';
export 'src/widgets/radio_group.dart';
export 'src/widgets/refresh.dart';
export 'src/widgets/select.dart';
export 'src/widgets/side_navigation.dart';
export 'src/widgets/slider.dart';
export 'src/widgets/stack.dart';
export 'src/widgets/stat.dart';
export 'src/widgets/switch.dart';
export 'src/widgets/table.dart';
export 'src/widgets/tabs.dart';
export 'src/widgets/text_field.dart';
export 'src/widgets/visually_hidden.dart';
export 'src/widgets/theme_access.dart' show PxDsTone, PxDsThemeData;
