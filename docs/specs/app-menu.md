---
id: PAT-10
name: App menu
status: current
flutter: [PxDsAppVersion, PxDsSideNavigationAction]
web: null
added-in-flutter: unreleased
added-in-web: null
updated-in: unreleased
---
# App menu  (`PAT-10`)

> Pattern spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

Where an app puts its places, its settings and its version.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | — | — | No web app yet. |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsAppVersion`, `PxDsSideNavigationAction` | With `PxDsDrawer` and `PxDsSideNavigation`. |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Give every app the same place for settings and version, and show one side menu at a time.

### When to use / When not to use
1. Use it in an app with several places and settings.
2. Don't use it on a website: use [Site header](site-header.md).

### Anatomy
1. **Compact window:** the [app bar](app-bar.md) menu button opens the [side drawer](side-drawer.md): destinations at the top; at its foot, Settings and the version. The bottom navigation holds the destinations, not Settings.
2. **Medium and expanded windows, and a phone on its side:** the [side navigation](side-navigation.md) is on the screen, with the destinations at the top and Settings and the version at its foot. There is no drawer and no bottom navigation. The menu button goes through three states, in order: **compact** (the rail, icon over label), **full** (label beside icon, at least 200 dp wide, styled like the compact rail: no borders, a fill only on the selected entry) and **hidden**. It starts compact.

### Behavior
1. Settings is a screen, not a destination: it hides the bottom navigation, has a back control on the row of its title, before it, and the system's back gesture leaves it.
2. When the window is too short for the rail, it scrolls, foot included.
3. The app keeps the chosen state. The menu button is named by what it does next: expand, hide or show the menu.
4. The menu can be on the end side (`side`): button, drawer and rail move there, and in the full form icon, label and selected mark mirror.

### Content guidelines
1. The version is the one of the build, as "Version 1.2.3", translated.

### Accessibility
1. Settings is reachable by keyboard and screen reader in both layouts.
2. While Settings is shown no destination is selected.

### Tokens used
| Property | Token |
|---|---|
| Version | `body-md`, `color-text-muted` |

### API (code)
| Prop | Flutter | Default | Description |
|---|---|---|---|
| Version | `PxDsAppVersion(label:)` | required | The whole text. |
| Side | `side` (`PxDsSide`) on the rail, the drawer and the version; `menuSide` on the app bar | `start` | `end` is the right in left-to-right text. |
| Settings in the rail | `PxDsSideNavigationAction(destination:, onPressed:, selected:)` | `selected: false` | Drawn like a destination. |

### Related components
1. [Side drawer](side-drawer.md). [Side navigation](side-navigation.md). NAV-07 Bottom navigation.

### Changelog
| Version | Date | Change |
|---|---|---|
| unreleased | 2026-12-28 | First version, asked by the owner (#333). |
