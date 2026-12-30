# px_ds example

An Android and iOS app with the px_ds widgets a consumer uses, for checks on a real device (#182). It is not published and holds synthetic data only.

## 1. What it shows

1.1 **Catalog:** four destinations (Controls, Navigation, Feedback, Display) with a tab per category of the inventory. Each component appears once, under its name and ID. The structure is [`docs/reference-apps.md`](../../../docs/reference-apps.md).

1.2 **Settings:** only the variants of the app: brand (TreatMint or Polinom.io), appearance (System, Light or Dark) and language (Spanish, the default, or English).

1.3 **App icon:** the official Polinom.io app icon, light or dark with the system. iOS images come from `swift tool/make-app-icons.swift` (macOS); Android uses vectors in `res/`. A launcher may keep the old colours after a theme change until it reloads the icon. The mark is a trademark, not covered by the MIT licence.

1.4 **Translations:** `lib/l10n/app_es.arb` (the source) and `app_en.arb`, with `app_es_419` and `app_en_US` inheriting from them. After changing one, run `fvm flutter gen-l10n` and commit the generated files; never write user-visible text in the code.

1.5 **Id and version:** `io.polinom.flutter.pxds.dev` on Android and iOS. The version follows `px_ds` (release-please). The menu shows `x.y.z (build) sha`.

## 2. Run it on an Android phone

Run from `packages/flutter/example`, with Flutter pinned by fvm:

2.1 `fvm flutter pub get`

2.2 Turn on USB debugging on the phone, connect it and accept the prompt. `fvm flutter devices` lists it.

2.3 `fvm flutter run`, or `tool/build.sh apk --debug` and install `build/app/outputs/flutter-apk/app-debug.apk`.

Debug builds only. The release build type still uses the debug signing key that `flutter create` sets up, so never distribute a release build of this app.

2.4 Build what you install or hand to someone with `tool/build.sh apk` or `tool/build.sh ios`: the build number is the minutes since 2020-01-01 UTC, so it only grows, and the commit is added (`-dirty` with uncommitted changes).

## 3. Checks

3.1 `fvm flutter analyze` and `fvm flutter test` in this folder. The package's own analysis skips this folder.

3.2 The device checklist and its results live in issue #182, without device identifiers.

## 4. Run it on an iPhone

Needs a Mac with Xcode. Run from `packages/flutter/example`.

4.1 Simulator: start one, then `fvm flutter run`. It needs no signing.

4.2 Device: create `ios/Flutter/Signing.local.xcconfig` with one line, `DEVELOPMENT_TEAM = <your Apple team ID>`, then `fvm flutter run`. Xcode signs automatically with that team.

4.3 `Signing.local.xcconfig` is git-ignored. Never commit a team ID: `ios/Flutter/Signing.xcconfig` stays empty.

4.4 Don't pick a team in Xcode's Signing tab. Xcode writes it into `project.pbxproj`, where it overrides these files; if that happens, discard those lines before committing.
