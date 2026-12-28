---
id: NAV-01
name: App bar
variant: App bar
status: current
flutter: [PxDsAppBar, PxDsAppBarLanguage]
web: null
added-in-flutter: unreleased
added-in-web: null
updated-in: unreleased
---
# App bar  (`NAV-01`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

The bar at the top of an app screen: menu, app name and display settings.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | — | — | No web consumer yet. |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsAppBar`, `PxDsAppBarLanguage` | |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Say which app this is and give the same place to the menu, language and dark mode on every screen.

### When to use / When not to use
1. Use one per screen, at the top.
2. Don't use it on a website: use [Site header](site-header.md).

### Anatomy
1. **Menu button** (optional), at the reading start.
2. **App name**, the screen's header.
3. **Language button** (optional): the target language's code, with an optional flag.
4. **Dark mode button** (optional): a sun while dark, a moon while light.

### Behavior
1. Each optional control appears only when its callback is given.
2. The widget keeps no state: the app owns the mode and the language, and stores them.
3. When the name and the controls do not fit (large text), the name takes its own row. Nothing is cut.
4. Its background reaches the top of the screen; its content stays below the system area.

### Content guidelines
1. The app name as written by the brand, never translated.

### Accessibility
1. The name is a header. Every button is at least 48 dp and labelled by the consumer.
2. Dark mode is a toggle with a constant name ("Dark mode") and a pressed state, as in [Theme toggle](theme-and-language-toggles.md).
3. The language button reads the code and the language's own name ("EN, English").

### Tokens used
| Property | Token |
|---|---|
| Bar | `color-surface-sunken`, `color-border-control`, `border-width-hairline` |
| Name | `title-md`, `color-text-default` |
| Buttons | `size-control-lg`, `size-icon-lg`, `color-focus-ring` |

### API (code)
| Prop | Flutter | Default | Description |
|---|---|---|---|
| Name | `title` (`String`) | required | The app name. |
| Menu | `onMenu`, `menuLabel` | null | Opens the [side drawer](side-drawer.md). |
| Language | `language` (code, name, flag, callback) | null | Two languages only. |
| Dark mode | `darkMode` (`bool`), `onDarkModeChanged`, `darkModeLabel` | null | |

### Related components
1. [Side drawer](side-drawer.md). NAV-07 Bottom navigation.

### Open
1. More than two languages needs NAV-08 Menu, not built.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-28 | First draft, for the owner's review. |
| unreleased | 2026-12-28 | Built on Flutter; `sun` and `moon` added to the icon set. |
