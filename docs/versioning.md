# Versioning

How px-ds versions its code, tokens, spec and design artifacts. The goal is that one number, the px-ds release `vX.Y.Z`, tells everyone which tokens, components and design references belong together.

## 1. One version for the design system

1. The px-ds release tag `vX.Y.Z` is the version of the design system. It covers `tokens/`, the generated token files, `@polinom-io/px-ds-react`, `px_ds` (Flutter), the fonts and the logo files in `assets/`.
2. release-please is the only way to change it (see README, "Releasing"). Never bump versions, edit `CHANGELOG.md` or push tags by hand.
3. A design artifact, a consumer app or a document names the release it follows (`px-ds v1.1.0`), never a branch or a pull request. The only exception is a preview (rule 5.3).

## 2. What each kind of change is (SemVer)

The PR title type decides the bump. Use these rules for tokens and components:

| Change | Bump | PR type |
|---|---|---|
| Remove or rename a token, component, prop or `tone` value; change a token's type or role (for example, use an accent for status); remove a theme or a mode; lower a contrast threshold on an existing pair (7:1 back to 4.5:1); change a default that breaks layout or behaviour | major | `feat!` or `fix!`, with migration notes |
| Add a token, tone, theme, component or prop; change token values on purpose with the same names and roles, every pair passing (palette, spacing scale); raise a contrast threshold with every pair passing (AA to AAA) | minor | `feat` |
| Fix a value that failed its threshold, a typo, or a component bug, with no intended design change | patch | `fix` |
| Spec, docs, tests, CI, tooling with no change to shipped files | none | `docs`, `test`, `ci`, `chore`, `build` |

1. A visible colour change is a minor change, not a breaking one, as long as no token or API is renamed or removed. Consumers with screenshot or golden tests will see differences, so the release notes must say what changed visually.
2. A deprecation keeps the old token as an alias (or the old prop) for at least 2 minor releases (spec §10.2), with its `usage` saying "Deprecated: use X". It is removed only in a major release.
3. **Release gate:** `tools/contrast-check.mjs` passes with 0 failures in all four themes. Any exception needs an issue with reason, scope, owner and expiry and the owner's confirmation; there is none for health contrast or consent. `tools/cvd-check.mjs` also blocks for status colours: every pair of `color-feedback-*-fg` must stay at ΔE2000 ≥ 8.2 under protanopia and deuteranopia in all four themes. For accent (`tone`) pairs it is informational (spec §6.1), because accents never carry meaning and always come with a label.
4. A body region id (INP-19) is stored by consumers. It is never reused; renaming or removing one is breaking, and the PR body lists the old id and its replacement, so the release notes carry it. A label change is not breaking.

## 3. The spec revision

1. `docs/spec.md` keeps its own revision number (`Draft v0.NN`). It counts design decisions, not releases. A spec PR that records a decision raises it by one.
2. After a release that ships spec decisions, a follow-up `docs` PR adds the release to the spec header: `Released in: px-ds vX.Y.Z (spec v0.NN)`. Then the spec header shows both the latest decision and the latest release that contains it.
3. Component specs in `docs/specs/` follow the same rule and do not carry their own numbers. Each one starts with a frontmatter block, which `node tools/build.mjs --check` verifies in CI:

| Key | Value |
|---|---|
| `id` | The catalog id, or a list of them; the same as in the title |
| `name` | The component's name |
| `variant` | Optional: the only variant the spec covers |
| `status` | `draft` (not approved yet, or waiting for a decision), `current` (approved: follow it) or `archived` (kept for history) |
| `flutter`, `web` | The public names in each package, or `null` |
| `added-in-flutter`, `added-in-web` | The first release with the component on that platform, `unreleased`, or `null` when the platform does not have it. A platform can get a component in a later release than the other. Once released, it never changes, and a part added later does not change it |
| `updated-in` | The release with the last change to the contract, or `unreleased`. It stays `unreleased` while no platform has the component |

4. A pull request that changes a spec's contract (behaviour, API, accessibility, tokens) sets `updated-in: unreleased`, because the version is not known yet. Wording fixes leave it alone. A component that is new on a platform also sets `added-in-flutter` or `added-in-web` to `unreleased`.
5. After a release, `node tools/specs.mjs --release` replaces every `unreleased` with the released version, except in a spec that no platform has built yet, and updates the "Released in" line of `docs/spec.md`. Run it from `main` right after the release and send the result as the follow-up `docs` PR of item 2.
6. A component marked built in spec §5.11 needs a file in `docs/specs/`, or a reason in `docs/specs/exceptions.json`. A spec that no platform has built does not count. The check fails on an exception that is no longer needed; one can stay when the spec covers only a variant of the component.
7. `docs/specs/README.md` lists every spec by catalog id. `node tools/build.mjs` writes it from the frontmatter; never edit it by hand.

## 4. Token file format

1. `"version"` at the top of `tokens/tokens.json` is the file format version, not the design system version. Raise it only when the structure of the file changes in a way the build tools must handle (new keys, new value forms).
2. A format change is a `build` or `feat` PR that updates the tools in `tools/` in the same PR.

## 5. Design artifacts (design system pages, libraries, mock-ups)

1. A design artifact mirrors a **released** px-ds version. Update it after the release tag exists, from that tag's `tokens/tokens.json`, never from an open branch.
2. Every artifact version carries the release it shows, in its version label and visibly on the page and its cover: `px-ds vX.Y.Z`. An artifact that keeps a version history lists each release it showed.
3. **Preview:** to review an open PR, an artifact may show its values as `px-ds X.Y.Z-preview (PR #N)`, where X.Y.Z is the next expected version. A preview is never shared as current. After the release, the artifact is updated again and labelled with the real version.
4. If the artifact and px-ds disagree, px-ds wins. Fix the artifact and do not change tokens to match it.
5. Brand documents and AI context that quote token values also say which px-ds version they copied from, and are updated after each release that changes those values.
6. The design system page gets its `tokens.css` from `node tools/build-page-css.mjs <out>`, run on the released tag's tokens, never from `packages/web`: the page switches whole themes with one attribute and looks for the fonts at three relative paths, and neither belongs in the published package.

## 6. Logos

1. The logo files in `assets/logos/` are trademarks. They change only when the brand owner approves, in their own PR, and agents never edit, redraw or recolour them.
2. A logo change ships as a minor release (`feat`), because consumers get new files.
3. Logos use the exact brand colours (`brand-*`), which are separate from the UI palette. A palette change does not change the logos.

## 7. Consumers

1. Apps pin an exact px-ds version (npm `X.Y.Z`; Flutter git tag `vX.Y.Z`) and upgrade by pull request, because a minor release may change how the app looks.
2. Read the release notes before each upgrade, and update screenshot or golden tests in the same pull request.
3. Report design drift against a release number, for example "px-ds v1.1.0, Card in TreatMint dark".
