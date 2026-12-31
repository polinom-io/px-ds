# px-ds: Polinom.io Design System

One design system for two brands, **Polinom.io** and **TreatMint**, in light and dark mode, on the web (React, used from Astro) and Flutter, with native iOS and Android to follow.

> **Status: Phase 1, in build.** `@polinom-io/px-ds-react` is published to GitHub Packages (see [Releases](https://github.com/polinom-io/px-ds/releases)); the Flutter package `px_ds` is not published yet. This repository holds the design tokens, the build that turns them into platform files, the fonts, and the React components (`packages/web`). Flutter widgets come next.

## What's here

```text
px-ds/
├── tokens/                  the only place tokens are edited
│   ├── tokens.json          colour, type, spacing, radius, shadow, sizing…
│   ├── motion.tokens.json   durations and easings (DTCG format)
│   └── contrast-pairs.json  colour pairs and the contrast minimum of each
├── tools/                   token build: Node, no dependencies
├── packages/
│   ├── web/                 @polinom-io/px-ds-react: 23 React components, src/tokens/tokens.css (generated)
│   └── flutter/             px_ds: Flutter widgets, tokens as ThemeExtensions (lib/src/tokens/tokens.g.dart, generated), fonts and an example app
├── assets/flags/            Chile and United Kingdom flags for language controls, with their licence
├── assets/fonts/            Atkinson Hyperlegible Next, Hack (woff2 + ttf) and their licences
└── assets/logos/            Polinom.io logo files (SVG + PNG), shipped in both packages; trademarks, not MIT
```

Planned next: more Flutter widgets in `packages/flutter` (progress in [spec §5.11](docs/spec.md)) and an Astro playground under `apps/`. iOS and Android come in Phase 2.

## Quick start

You need Node 26 (the version is pinned in `.nvmrc`; the build also runs on Node 22).

```sh
nvm use
node tools/build.mjs          # regenerate every platform file and run every check
node tools/build.mjs --check  # write nothing; fail if a generated file is out of date
```

The build runs these steps, and stops with a non-zero exit code if any required step fails:

| Step | Fails the build |
| --- | --- |
| Web CSS export → `packages/web/src/tokens/tokens.css` | Yes, on a missing theme value, a broken or circular alias, or a bad or duplicate name |
| Dart export → `packages/flutter/lib/src/tokens/tokens.g.dart` | Yes, also when two names become the same Dart identifier or a Dart reserved word |
| Verification of both outputs against `tokens.json` | Yes |
| Contrast check (`tokens/contrast-pairs.json`, 356 pairs over 4 themes) | Yes |
| Colour-blindness report on status and tone colours | No: every status and tone carries an icon, word or label, so colour alone never carries meaning |

## Lint before push

A `pre-push` hook runs `scripts/lint.sh`, which checks only what changed since `origin/main`, with no tests or builds. CI stays the gate.

1. Enable it once per clone: `git config core.hooksPath .githooks`.
2. Install the dependencies it uses: `pnpm install --frozen-lockfile` and, in `packages/flutter`, `fvm flutter pub get`.
3. Run it by hand with `scripts/lint.sh`, or one target: `scripts/lint.sh web|tokens|flutter`.

## Changing tokens

1. Edit `tokens/tokens.json` or `tokens/motion.tokens.json`. Never edit a generated file: they say "do not edit" at the top, and CI rejects them when they don't match the tokens.
2. Run `node tools/build.mjs` and commit the regenerated files with your change.
3. Open a pull request. The core team reviews every token change.

**Names** are lowercase and hyphenated in the sources (`color-action-primary-bg`) and converted per platform:

| Platform | Semantic token | Primitive | Text role |
| --- | --- | --- | --- |
| CSS | `--color-action-primary-bg` | `--neutral-850` | `--text-heading-lg` |
| Dart | `PxDsColors.colorActionPrimaryBg` | `PxDsPrimitives.px.neutral850` | `PxDsTypography.textHeadingLg` |

Components use semantic tokens (`color-*`, text roles, `space-*`, `radius-*`, `shadow-*`) only, never primitives or raw values.

## Themes and modes

| Theme | Brand | Used by |
| --- | --- | --- |
| `px` | Polinom.io | www.polinom.io, iOS and Android reference apps |
| `treatmint` | TreatMint | TreatMint app (Flutter), treatmint.polinom.io |

Both have a light and a dark mode. Themes differ in colour only; spacing, radius, type and motion are shared.

### Web

Set the brand on `<html>`. Leave `data-mode` off and the page follows the visitor's system setting, with the right colours on the first paint and no JavaScript needed:

```html
<html data-theme="px">
```

Set `data-mode="light"` or `data-mode="dark"` only when the visitor picks a mode themselves, from a small inline script in `<head>` that reads their saved choice.

### Flutter

```dart
MaterialApp(
  theme: ThemeData(extensions: PxDsTheme.extensions(PxDsBrand.treatmint, Brightness.light)),
  darkTheme: ThemeData(brightness: Brightness.dark, extensions: PxDsTheme.extensions(PxDsBrand.treatmint, Brightness.dark)),
);

final colors = Theme.of(context).extension<PxDsColors>()!;
```

CI compiles and tests it on every pull request (Flutter 3.47.9). Install it as shown in [packages/flutter/README.md](packages/flutter/README.md).

## Packages (planned)

| Platform | Package | Installed from |
| --- | --- | --- |
| Web | `@polinom-io/px-ds-react` | GitHub Packages (npm) |
| Flutter | `px_ds` | a release tag of this repo |
| iOS (Phase 2) | `PxDS` | a release tag of this repo (Swift Package Manager) |
| Android (Phase 2) | `io.polinom:px-ds-compose` | GitHub Packages (Maven) |

All packages are public and released together under one version. A site that uses the web package adds the registry to its project `.npmrc`:

```ini
@polinom-io:registry=https://npm.pkg.github.com
```

GitHub Packages needs a token to install, even for public packages. It goes in each developer's `~/.npmrc` (`//npm.pkg.github.com/:_authToken=${NPM_TOKEN}`, with `NPM_TOKEN` set from `gh auth token` after `gh auth refresh -s read:packages`) or comes from CI; pnpm 12 ignores credentials in a project's own `.npmrc`. Classic personal access tokens are refused by the organisation. See [packages/web/README.md](packages/web/README.md).

## Lockfiles

Every ecosystem commits its lockfile, CI installs from it and fails when it is out of date, and Dependabot opens the updates. `.lockfiles.json` lists them, one unit per lockfile, and the `lockfiles` job in `ci.yml` (the shared `lockfiles-check` workflow) fails when a dependency manifest is covered by no unit, a unit has no lockfile or no Dependabot update, or the file breaks its schema. The final `ci / gate` check passes only when the token, web, Flutter and lockfile jobs all passed.

1. **npm (pnpm):** `pnpm-lock.yaml`; CI runs `pnpm install --frozen-lockfile`.
2. **pub (Flutter):** `packages/flutter/pubspec.lock`, shared with the example app (a pub workspace); CI runs `flutter pub get --enforce-lockfile`. After changing `pubspec.yaml`, run `fvm flutter pub get` and commit the lockfile.
3. **GitHub Actions:** pinned by commit SHA with a version comment.
4. **Gradle and Swift:** planned from 2027-01. When those packages land, they commit their lockfiles and are added as units to `.lockfiles.json` (the check needs the manifest to exist, so a unit cannot be added earlier) and to `.github/dependabot.yml` in the same pull request.

## CI runner

Jobs that run this repo's scripts use `ubuntu-26.04`, pinned so the image does not change by itself. Short jobs with read-only permissions, no secrets and pinned tools, such as the token build, may use `ubuntu-slim`. Review the image every 6 months and on a GitHub deprecation notice.

## Releasing

All packages share one version, managed by [release-please](https://github.com/googleapis/release-please). Never bump versions, edit `CHANGELOG.md` or push tags by hand.

1. Merge pull requests to `main` with Conventional Commit titles. `feat` gives a minor bump, `fix` a patch, `!` a breaking change.
2. release-please keeps a **release PR** open with the next version and the CHANGELOG. It updates `version.txt`, `packages/web/package.json`, `packages/flutter/pubspec.yaml` and the install snippet in `packages/flutter/README.md` together.
3. Merging the release PR tags `vX.Y.Z` and creates the GitHub release. The **Release** workflow then checks the tag matches the web package version, runs the token check, typecheck, tests and build, and publishes `@polinom-io/px-ds-react` to GitHub Packages.
4. The **Assets site** workflow, also triggered by the tag, publishes `https://assets.polinom.io/vX.Y.Z/` (logos and web fonts) to Cloudflare Pages. A direct upload replaces the whole site, so each run rebuilds every earlier version folder from its own git tag (`node tools/assets-site-cli.mjs build site`) and uploads them all. A published version never changes: the run first compares each folder's `manifest.json` (sha256 per file) with the live one and stops on any difference. The deploy token and account id are secrets of the `assets-release` environment, limited to `v*` tags. `assets-site/_headers` (immutable cache under `/v*`, an explicit CORS rule for fonts) is copied from the infrastructure repo's source of truth; update it here when that changes. Cloudflare Pages already sends `Access-Control-Allow-Origin: *` on every file it serves, logos included, and the zone's managed `robots.txt` answers on `assets.polinom.io` before any file of the project, so do not rely on a `robots.txt` in `assets-site/`. A Pages project with no deployment answers 522, not 404, which the immutability check reads as a failure.

To force a version, put `Release-As: 0.2.0` in a commit body. A version with a hyphen (`0.2.0-rc.1`) publishes under the `next` dist-tag, so `latest` only moves on real releases. Pull requests that touch the package run the same workflow as a dry run and list the package contents in the job summary.

What counts as a major, minor or patch change for tokens and components, and how the spec and design artifacts follow releases, is in [docs/versioning.md](docs/versioning.md).

## Accessibility

Every colour pair in `tokens/contrast-pairs.json` passes in all four themes: 7:1 for text (WCAG 2.2 AAA), 4.5:1 for accents on the sunken and overlay surfaces (exception in issue #72), 3:1 for control outlines, focus rings and other non-text parts. Colour never carries meaning alone. Every component must also work at 200% text scale and respect the reduced-motion setting on its platform; those checks arrive with the components.

## Fonts

| Family | Version | Used for | Licence |
| --- | --- | --- | --- |
| [Atkinson Hyperlegible Next](https://github.com/googlefonts/atkinson-hyperlegible-next) | 2.001 (variable, roman and italic) | All text except code | SIL Open Font License 1.1 |
| [Hack](https://github.com/source-foundry/Hack) | 3.003 (regular, bold) | Code and keyboard keys | MIT, with the Bitstream Vera licence |

The web uses the woff2 files; Flutter, iOS and Android use the ttf files. Both come from the same upstream releases, and the licences sit next to the files.

## Ownership

The core team (core@polinom.io) owns tokens, tools and the web package, and reviews every change to them. Mobile packages are shared with the platform leads. The full specification, with scope, decisions and the component inventory, is kept by the core team.

## Licence

[MIT](LICENSE), © 2026 Polinom.io. The fonts in `assets/fonts/` keep their own licences: SIL Open Font License 1.1 for Atkinson Hyperlegible Next, MIT with the Bitstream Vera licence for Hack. The icons in `assets/icons/` and the flags in `assets/flags/` are MIT; [THIRD_PARTY_NOTICES.md](THIRD_PARTY_NOTICES.md) lists every third-party licence. The logos in `assets/logos/` are trademarks of Polinom.io SpA and are not covered by the MIT licence.
