---
px-visibility: public
px-managed: true
---
# Flutter and Dart

## 1. Scope

1.1 Applies to mobile apps and the px-ds Flutter package.

## 2. Versions and packages

2.1 Pin the Flutter SDK per repo with fvm (`.fvmrc` checked in) and run `fvm flutter …` locally. fvm's shared SDK cache saves disk across repos and worktrees.

2.2 Commit `pubspec.lock` for apps; packages commit it too in this org so CI is reproducible.

2.3 Monorepos with multiple Flutter/Dart packages use Dart pub workspaces or Melos.

## 3. Architecture and state management

3.1 BLoC (`flutter_bloc`) is the one-of state management pattern for screens and feature flows; never mix in Riverpod, Provider or GetX.

3.2 Layer boundaries:

3.2.1 Presentation: widgets and screens emitting events and reacting to BLoC states.

3.2.2 State: BLoCs coordinating domain operations.

3.2.3 Domain: pure business logic, entities, value objects and `Result<T, E>` types; no Flutter UI dependencies.

3.2.4 Storage and Data: repository implementations backed by auditable storage tiers.

3.3 Assemble dependencies in a single composition root at application startup (`app_root.dart` or `app_start.dart`).

## 4. Auditable storage management by data class

4.1 Every stored field and table must map to an explicit data level (see `data-protection.md`), or be marked as a secret (4.2), so access and encryption can be audited:

4.2 **Secrets and encryption keys** (outside the data levels, `data-protection.md` 2.4), session and refresh tokens included: `flutter_secure_storage` backed by OS Keychain / KeyStore. Set `resetOnError: false` (the default `true` wipes stored keys on transient OS read errors). iOS items must use `KeychainAccessibility.unlocked_this_device` and `synchronizable: false` (no iCloud sync of keys).

4.3 **L3 Client confidential, L4 Personal and L5 Sensitive / Health data:** always encrypted; a client contract can ask for more, never for less. Drift with SQLCipher (`sqlite3` user-defined hook) encrypted with an AES-256 key kept as 4.2 says. Verify encryption on open (`PRAGMA cipher_version` must be non-empty; fail fast if empty). Background isolate for database operations. Schema migrations must be versioned, sequential and audited in PRs. Unencrypted SQLite is forbidden for L3–L5 data. L2 data stays in the app's private storage, encrypted the same way when the contract asks for it.

4.4 **L1 Public data and preferences:** `shared_preferences` allowed strictly for L1 data and non-identifying app flags (theme mode, onboarding completed). Never put secrets, tokens, names, emails, RUT, identifiers or health data in `shared_preferences`. The file that the secure storage plugin manages on Android is not app use.

4.5 **Cloud backup exclusion:** Data directories holding L3–L5 data, and on Android the secure storage plugin's own file, must opt out of OS automatic cloud backups (`android:allowBackup="false"` or backup exclusion rules on Android, `NSURLIsExcludedFromBackupKey` on iOS). On iOS, Keychain items are protected by the options of 4.2 instead.

4.6 **Auditability and logs:** Storage errors must route to typed error classes. Never log secrets, query payloads, database values or patient/personal data in logs or crash reports.

## 5. Design

5.1 Colours, type and spacing come from the px-ds Flutter package (`coding-standards.md` section 5).

5.2 Interactive elements must declare stable `ValueKey`s for testability (`<feature>-<action>-button`) and `Semantics` identifiers for accessibility.

## 6. Localization

6.1 Official Flutter localization via `l10n.yaml` and `.arb` files, following `ux-ui.md` section 8: the customer's language by default, with `app_es_419.arb` (Latin American Spanish) and `app_en_US.arb` (US English) as fallbacks; `intl` formatters for numbers, currency and dates.

## 7. CI

7.1 Install Flutter with `subosito/flutter-action`, pinned by full commit SHA, using the same version as `.fvmrc` (never just `channel: stable`). It is a community action: the Flutter team publishes none (`dart-lang/setup-dart` installs Dart only). Never reference it by tag; Dependabot proposes updates as PRs, reviewed like any dependency.

7.2 If that action becomes unmaintained or is compromised, install Flutter in the workflow by cloning `flutter/flutter` at the pinned tag instead of switching to another third-party action.

7.3 Run `flutter pub get`, `flutter analyze` and `flutter test` as separate steps. Unit, widget and integration tests must run without external network calls (mock external APIs at the boundary).

7.4 iOS signing (teams, `Signing.xcconfig`, guard, store builds): `ios-signing.md`.

7.5 Two flavors, `dev` and `prod`; add `staging` only when a backend environment needs it. `dev` uses bundle ID `<bundle>.dev` on iOS and `applicationIdSuffix ".dev"` on Android, `prod` the plain bundle ID (`ios-signing.md` 3.6), each with its own display name and icon. iOS has one scheme per flavor and per-flavor build configurations (`Debug-dev`, `Release-prod`, …), each reaching `Signing.xcconfig` (`ios-signing.md` 3.4). The signing guard, verify scripts, the Fastfile and CI pass `--flavor`.

7.6 JDK and Gradle for the Android build (install, version per project, wrapper checksum, lockfiles): `jvm.md`.

## 8. Diagnostics, analytics and crash reporting

8.1 **Firebase Analytics:** Enabled only after user consent; never send personal (names, emails, RUT) or health data in event names or parameters (see `tech-stacks.md`, Analytics and personal data). Keep Firebase config files out of public repos.

8.2 **Firebase Crashlytics for observability:** Enabled in release builds to capture fatal crashes and uncaught exceptions (`FlutterError.onError`, `PlatformDispatcher.instance.onError`).

8.2.1 **Non-fatal errors:** Record caught exceptions in critical paths (storage corruption, crypto failures, migration errors) via `FirebaseCrashlytics.instance.recordError`.

8.2.2 **Diagnostic context:** Attach high-signal, non-sensitive custom keys (app version, build number, active feature flags, screen name) to aid crash triage.

8.2.3 **Sanitization:** Never call `setUserIdentifier` with personal data (names, RUT, emails); use pseudonymous install IDs or omit. Scrub error messages to ensure zero personal (L4) or health (L5) data enters crash reports.

## 9. Supply chain

9.1 Before adding a pub.dev package: verified publisher or known maintainer, recent releases, licence compatible, no unexpected native code or build hooks. Ask before adding one.
