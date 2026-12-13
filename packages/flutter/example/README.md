# px_ds example

An Android app with the px_ds widgets a consumer uses, for checks on a real device (#182). It is not published and holds synthetic data only.

## 1. What it shows

1.1 **Controls:** the slider (empty at start, with a button to clear it), buttons with the loading state, and alerts with an action.

1.2 **Settings:** switches for the brand (TreatMint or Polinom.io), dark mode, and two or four places in the bottom navigation.

## 2. Run it on a phone

Run from `packages/flutter/example`, with Flutter pinned by fvm:

2.1 `fvm flutter pub get`

2.2 Turn on USB debugging on the phone, connect it and accept the prompt. `fvm flutter devices` lists it.

2.3 `fvm flutter run`, or `fvm flutter build apk --debug` and install `build/app/outputs/flutter-apk/app-debug.apk`.

Debug builds only. The release build type still uses the debug signing key that `flutter create` sets up, so never distribute a release build of this app.

## 3. Checks

3.1 `fvm flutter analyze` and `fvm flutter test` in this folder. The package's own analysis skips this folder.

3.2 The device checklist and its results live in issue #182, without device identifiers.
