---
px-visibility: public
px-managed: true
---
# JDK and Gradle

## 1. Scope

1.1 Every repo that needs a JDK, whatever its language: Java, Kotlin, or the Android build of a Flutter app (`android/`). The sync copies this file to repos with the `stack-flutter` or `stack-kotlin-android` topic (`tech-stacks.md` 7.4). Read it before installing a JDK or touching the Gradle wrapper, a toolchain, a lockfile or Java setup in CI.

1.2 It covers the tools, not the language: new code is Kotlin, and Java stays only where it already exists (`kotlin-android.md` 2.1).

## 2. Installing a JDK

2.1 On laptops, install Eclipse Temurin LTS versions with Homebrew, one cask per major version (`temurin@21`): it is the same build CI uses (3.5). Where admin rights aren't available, use the `openjdk@<major>` formula. The JDK bundled with Android Studio is also allowed.

2.2 Never use SDKMAN, a `curl | bash` installer or a JDK downloaded by hand. SDKMAN runs a script fetched from its server for each version before it checks the download, and skips the check when it has no checksum (its source, read 2026-12-26). It also stays outside the laptops' Homebrew controls.

2.3 Update JDKs with the rest of Homebrew, and remove a major version when it no longer gets security updates or no project uses it.

## 3. Version per project

3.1 Declare the JDK major version in the build, never only in a README or a shell profile: `java { toolchain { languageVersion = JavaLanguageVersion.of(<major>) } }` in each module.

3.2 Set `org.gradle.java.installations.auto-download=false` in `gradle.properties`, and add no toolchain resolver plugin (such as Foojay): a missing JDK must fail the build, not download one.

3.3 Temurin installs in the standard macOS folder, where Gradle finds it. For an `openjdk@<major>` formula that Gradle can't find, set `org.gradle.java.installations.paths` in the user's `~/.gradle/gradle.properties`, never in the repo.

3.4 The JDK that runs Gradle can differ from the toolchain. In a terminal it is `JAVA_HOME`. Flutter uses, in order, `flutter config --jdk-dir`, Android Studio's JDK, `JAVA_HOME` and `PATH`: check it with `flutter doctor -v` before blaming the build.

3.5 CI installs the same major version with `actions/setup-java` and `distribution: temurin`, pinned by full commit SHA.

## 4. Gradle supply chain

4.1 Check in the Gradle wrapper with `distributionSha256Sum` set in `gradle-wrapper.properties`, taken from Gradle's published checksums; never run a wrapper you haven't verified. Flutter's template leaves it out: add it.

4.2 Enable dependency verification (`gradle/verification-metadata.xml`) so changed artifacts fail the build.

4.3 Dependency locking is required: `dependencyLocking { lockAllConfigurations() }` in every project, buildscript classpath included; commit each `gradle.lockfile` and `settings-gradle.lockfile`, generated with `./gradlew dependencies --write-locks`; CI uses strict lock mode. Without it there is no lockfile and transitive dependencies are invisible.
