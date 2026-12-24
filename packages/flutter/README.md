# px_ds

Polinom.io Design System for Flutter: the design tokens as `ThemeExtension`s, and the brand fonts.

> **Status: in build (0.x).** Tokens and fonts only; widgets come next, in the order TreatMint's screens need them.

## Install

`px_ds` is not on pub.dev. Depend on a release tag of the repository:

```yaml
dependencies:
  px_ds:
    git:
      url: https://github.com/polinom-io/px-ds.git
      path: packages/flutter
      ref: v1.10.0 # x-release-please-version
```

## Use

```dart
import 'package:px_ds/px_ds.dart';

MaterialApp(
  theme: ThemeData(extensions: PxDsTheme.extensions(PxDsBrand.treatmint, Brightness.light)),
  darkTheme: ThemeData(brightness: Brightness.dark, extensions: PxDsTheme.extensions(PxDsBrand.treatmint, Brightness.dark)),
);

// In a widget:
final colors = Theme.of(context).extension<PxDsColors>()!;
final type = Theme.of(context).extension<PxDsTypography>()!;
Text('Hello', style: type.textBodyMd.copyWith(color: colors.colorTextDefault));
```

| Type | Holds |
| --- | --- |
| `PxDsColors` | Semantic colours (`colorActionPrimaryBg`, `colorTextDefault`…), one set per brand and mode |
| `PxDsElevation` | `shadow1`–`shadow4` as `List<BoxShadow>`, blur converted to render like the web |
| `PxDsTypography` | Text roles (`textHeadingLg`, `textBodyMd`…) as `TextStyle`, with the bundled fonts |
| `PxDsTokens` | Values shared by every theme: spacing, radius, sizes, opacity, breakpoints, motion durations and curves |
| `PxDsPrimitives` | The raw palette per brand. Widgets use the semantic colours, never these |
| `PxDsTheme` | `extensions(brand, brightness)` and one accessor per extension |

The extensions interpolate, so switching brightness animates like the rest of `ThemeData`. Apply `MediaQuery.textScalerOf(context)` as usual; the text roles are sized in logical pixels (1rem = 16).

## Fonts

Atkinson Hyperlegible Next (variable, 200–800, roman and italic) and Hack (regular, bold) are bundled in `assets/fonts/` and declared in `pubspec.yaml`. The text roles already point at them (`packages/px_ds/…`), so apps need no font setup. Licences are next to the files.

## Logos

The Polinom.io logo files (SVG and PNG) are bundled in `assets/logos/` and declared in `pubspec.yaml`, unchanged. Load one with `SvgPicture` or `Image.asset('packages/px_ds/assets/logos/polinom/png/polinom-profile-512.png')`, or copy the file you need from the pinned package version.

1. **Trademark, not MIT:** the logos are trademarks of Polinom.io SpA and are not covered by this package's MIT licence. Do not use them to suggest endorsement or affiliation without permission. `assets/logos/NOTICE.txt` says the same.
2. **Do not edit them:** never recolour, redraw or strip the metadata. Each SVG carries a C2PA manifest in `<metadata>`.
3. **Which file:** see [`assets/logos/README.md`](https://github.com/polinom-io/px-ds/blob/main/assets/logos/README.md).

## Generated files

`lib/src/tokens/tokens.g.dart` and `assets/fonts/` are written by `node tools/build.mjs` at the repo root from `tokens/` and `assets/fonts/`. Never edit them here; CI fails when they don't match the sources.

## Develop

```sh
fvm install          # the Flutter version in .fvmrc
fvm flutter pub get
fvm flutter analyze
fvm flutter test
```

## Example app

`example/` is an Android app with the widgets a consumer uses, for checks on a real device (#182). See [example/README.md](example/README.md).
