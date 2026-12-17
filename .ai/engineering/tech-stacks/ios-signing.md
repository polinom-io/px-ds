---
px-visibility: public
---
<!-- Polinom.io shared AI context v3.1.0. Managed centrally; don't edit it here. -->

# iOS signing

## 1. Scope

1.1 How every iOS app signs, whatever its stack: Flutter (`ios/`) and native Swift. The sync copies this file to repos with the `stack-flutter` or `stack-swift-ios` topic (`tech-stacks.md` 7.4). Read it before touching `Signing.xcconfig`, `project.pbxproj`, signing settings in Xcode, a Fastfile or an iOS release workflow.

## 2. Two teams

2.1 **Personal development team (for development, also after 2.2 exists).** A developer's own Apple team, for development builds on a laptop only, always with the development bundle ID (3.6). Its team ID never goes into git, in private or public repos: an individual team carries the person's name. It lives only in the git-ignored `Signing.local.xcconfig`.

2.2 **Corporate team (not created yet).** The Apple Developer Program enrolled as the organization. Its team ID is company data that ships inside every signed app. Once it exists, private repos commit it in `Signing.xcconfig`; public repos keep it empty so forks sign with their own team. Distribution certificates, App Store Connect access and store builds come only from this team. Development stays on 2.1.

2.3 Until 2.2 exists, every repo commits an empty team (3.2) and there are no store builds.

## 3. Files

3.1 Local builds sign automatically (`CODE_SIGN_STYLE = Automatic`) with the team from xcconfig files, never from Xcode's Signing tab. Flutter: `ios/Flutter/Signing.xcconfig`, included by `Debug.xcconfig` and `Release.xcconfig`. Swift: the same pair under `Config/`.

3.2 `Signing.xcconfig` is committed with `DEVELOPMENT_TEAM =` (empty, or the corporate team in a private repo once 2.2 exists) and ends with `#include? "Signing.local.xcconfig"`.

3.3 `Signing.local.xcconfig` is listed in `.gitignore` and holds `DEVELOPMENT_TEAM = <your team ID>`. Precedence, tested with `xcodebuild -showBuildSettings`: a command-line `DEVELOPMENT_TEAM=` beats the local file, which beats `Signing.xcconfig`, which beats project-level settings.

3.4 Every signed target, app and test, has a base configuration that reaches `Signing.xcconfig`. Flutter's template leaves `RunnerTests` without one: set it.

3.5 `project.pbxproj` never carries a non-empty `DEVELOPMENT_TEAM` (at any level) or `DevelopmentTeam` (in `TargetAttributes`), nor `PROVISIONING_PROFILE_SPECIFIER` at target level: any of them puts a team ID in git (2.1), and a target-level value beats every xcconfig, so the local override breaks silently. The team comes only from the xcconfig files. If Xcode writes them, discard those lines before committing. Flutter's project-level `CODE_SIGN_IDENTITY[sdk=iphoneos*]` is fine.

3.6 Development builds use `<bundle>.dev` and sign with the personal team; release builds use `<bundle>` and sign with the corporate team, in CI only (section 5). The bundle ID comes from a committed build configuration chosen by what the build is for (Flutter flavors, `flutter.md` 7.5; Swift build configurations, `swift-ios.md` 5.3), never from a local override, so a personal team only ever registers `<bundle>.dev`. An explicit App ID belongs to one Apple team: automatic signing registers the bundle ID in the team that signs, so a personal team signing the release bundle ID blocks the corporate team from registering it.

3.7 Per-bundle configuration (Firebase `GoogleService-Info.plist`, push, associated domains) needs a `.dev` entry, and app-group and keychain-sharing identifiers follow the bundle ID. Each build configuration has its own display name and icon, so both install side by side.

## 4. Guard

4.1 The repo's lint entry point (pre-push and CI) fails when:

4.1.1 `project.pbxproj` has a non-empty `DEVELOPMENT_TEAM` or `DevelopmentTeam` at any level, or `PROVISIONING_PROFILE_SPECIFIER` at target level (3.5).

4.1.2 `Signing.local.xcconfig` is tracked by git.

4.1.3 The committed `Signing.xcconfig` has a non-empty `DEVELOPMENT_TEAM` while 2.2 does not exist, and afterwards any value in a public repo or a value other than the corporate team in a private repo. The corporate team ID comes from the org variable `APPLE_TEAM_ID` (not a secret), so a personal team can never be committed by mistake.

4.2 CI runs the shared `ios-signing-check.yml` from `polinom-io/px-workflows-public` (v0.20.1 or later, pinned by commit SHA), which covers 4.1.1 to 4.1.3: name the caller job `ios-signing` so the check is `ios-signing / check`, add it to the gate's `needs`, and pass `working-directory` when the app is not at the repo root. Keep `allow-committed-team` false until 2.2 exists. Remove the repo's own CI copy; a pre-push copy may stay if it checks exactly 4.1.1 to 4.1.3. The shared guard does not check 3.4 or 3.6: review those by hand.

## 5. Store builds (once the corporate team exists)

5.1 TestFlight and App Store builds run only in CI, through fastlane, never from a laptop.

5.2 Certificates and profiles come from fastlane `match` in `readonly` mode, stored encrypted in a private org repository, never in an app repo. One distribution certificate per team serves every app; profiles are per bundle ID. Only a maintainer runs `match` without `readonly`, to create or renew.

5.3 The match passphrase, the storage access key and the App Store Connect API key (narrowest role that uploads builds) live in a GitHub environment with a required reviewer, never in a workflow file (`coding-standards.md` 2.2).

5.4 fastlane is pinned with a `Gemfile` and `Gemfile.lock` and run with `bundle exec`. Day-to-day development stays on `flutter run` or Xcode with automatic signing.
