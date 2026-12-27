# px_ds example

An Android and iOS app with the px_ds widgets a consumer uses, for checks on a real device (#182). It is not published and holds synthetic data only.

## 1. What it shows

1.1 **Controls:** the slider (empty at start, with a button to clear it), buttons with the loading state, and alerts with an action.

1.2 **Settings:** switches for the brand (TreatMint or Polinom.io), dark mode, and two or four places in the bottom navigation.

1.3 **Content widgets** (button in Settings): Prose, an article card and an empty state that replaces the card.

1.4 **App icon:** the official Polinom.io app icon, light or dark with the system. iOS images come from `swift tool/make-app-icons.swift` (macOS); Android uses vectors in `res/`. A launcher may keep the old colours after a theme change until it reloads the icon. The mark is a trademark, not covered by the MIT licence.

1.5 **Form widgets** (button in Settings): text field, select, radio group, checkbox, pain scale and body outline.

1.6 **Layout widgets** (button in Settings): side navigation with tabs, and a card with a dialog.

## 2. Run it on an Android phone

Run from `packages/flutter/example`, with Flutter pinned by fvm:

2.1 `fvm flutter pub get`

2.2 Turn on USB debugging on the phone, connect it and accept the prompt. `fvm flutter devices` lists it.

2.3 `fvm flutter run`, or `fvm flutter build apk --debug` and install `build/app/outputs/flutter-apk/app-debug.apk`.

Debug builds only. The release build type still uses the debug signing key that `flutter create` sets up, so never distribute a release build of this app.

## 3. Checks

3.1 `fvm flutter analyze` and `fvm flutter test` in this folder. The package's own analysis skips this folder.

3.2 The device checklist and its results live in issue #182, without device identifiers.

## 4. Run it on an iPhone

Needs a Mac with Xcode. Run from `packages/flutter/example`.

4.1 Simulator: start one, then `fvm flutter run`. It needs no signing.

4.2 Device: create `ios/Flutter/Signing.local.xcconfig` with one line, `DEVELOPMENT_TEAM = <your Apple team ID>`, then `fvm flutter run`. Xcode signs automatically with that team.

4.3 `Signing.local.xcconfig` is git-ignored. Never commit a team ID: `ios/Flutter/Signing.xcconfig` stays empty.

4.4 Don't pick a team in Xcode's Signing tab. Xcode writes it into `project.pbxproj`, where it overrides these files; if that happens, discard those lines before committing.
