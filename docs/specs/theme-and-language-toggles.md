---
id: [ACT-02, ACT-07]
name: Theme toggle and language toggle
status: current
flutter: null
web: [ThemeToggle, LanguageToggle, themeInitScript, themeToggleScript]
added-in-flutter: null
added-in-web: v1.3.0
updated-in: v1.11.0
---
# Theme toggle and language toggle  (`ACT-02`, `ACT-07`, marketing pattern)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec and web build)

Two small controls that sit in the site header's actions slot. They are built on ACT-02 Icon button and ACT-07 Toggle button, and they are components of their own because both carry rules that are easy to get wrong: a stored choice applied before first paint, and an accessible name that matches its visible text.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | In build | `ThemeToggle`, `LanguageToggle`, `themeInitScript`, `themeToggleScript` | `ThemeToggle` needs client JavaScript: React, or a small script (Behavior 7); `LanguageToggle` is a plain link. |
| Mobile (Flutter / Dart) — Phase 1 | Won't do | — | Apps set the theme mode in their own settings. |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Theme toggle: lets a visitor override light or dark mode. With no choice, the page follows the system setting.
2. Language toggle: takes a visitor to the same page in the other language.

### When to use / When not to use
1. Use the theme toggle on marketing sites that support both modes (`data-mode`, spec §2.2).
2. Use the language toggle only for a site in exactly two languages. For more, use a menu (NAV-08) with each language named in its own language.
3. Don't use the language toggle to translate by script on the same URL: each language has its own address, so links, search and the back button work.

### Anatomy
**Theme toggle**
1. **Button:** an icon button, 40px (ACT-02).
2. **Icon:** a sun while the page is dark and a moon while it is light, so the icon shows what a press will switch to. It is decorative.

**Language toggle**
1. **Link:** a text link styled like an icon button.
2. **Code:** the target language as a short code ("ES", "EN"), visible.
3. **Flag** (optional): a decorative graphic supplied by the consumer. A flag stands for a country, not a language, so the default is no flag.

### Behavior
**Theme toggle**
1. **Two states, one tap:** a press sets the opposite of the mode now shown, whatever its source (system or stored). There is no third "system" state in 0.x; see Open.
2. **Storage:** the choice is stored on the device under the key `px-mode`, with the value `light` or `dark`, and applied as `data-mode` on `<html>`. It is a display preference, never personal data, and is never sent anywhere.
3. **Before first paint:** a small inline script in `<head>` reads the stored value and sets `data-mode` before the page is drawn, so a visitor who chose dark mode never sees a light flash. The package exports it as `themeInitScript` (a string), and wraps the read in `try`/`catch` because storage can be blocked.
4. **No stored choice:** `data-mode` stays off, so the page follows `prefers-color-scheme`, and the toggle reads the current system mode to pick its icon.
5. **Server and hydration:** the server cannot know the mode, so it renders an empty box the size of the button, and the button appears after hydration. This keeps server and client markup equal and avoids a control that does nothing without script.
6. **Other tabs:** a choice made in one tab is applied in others through the `storage` event.
7. **Without React in the browser:** a site that ships no React sets `hydrate={false}` and puts `themeToggleScript` (a string) inline in the page.
   1. The server renders the real button, with both icons, but hidden: it takes its space, and nobody can see it, focus it or hear it.
   2. The script reads the mode, sets `aria-pressed` and shows the button. From then on it behaves as in items 1 to 6. The stylesheet picks the icon from `aria-pressed`.
   3. Without JavaScript the button stays hidden, so there is never a control that does nothing.
   4. The script goes right after the header or at the end of `body`. It covers every such button on the page, and running it twice changes nothing.
   5. The script ignores a `ThemeToggle` that React hydrates.

**Language toggle**
1. A navigation, not a button: it goes to the other language's address, given by the consumer.
2. The link carries `lang` and `hreflang` for the target language, so screen readers pronounce its text correctly.

### Content guidelines
1. Theme toggle label: "Dark mode" (Spanish: "Modo oscuro"), constant. The label does not change with the state; `aria-pressed` carries it.
2. Language toggle: the visible text is the target language's code in capitals; its full name is in the target language ("English", "Español").
3. Both are translated by the consumer.

### Accessibility
1. **Theme toggle:** a native `<button type="button">` with a constant accessible name and `aria-pressed="true"` while dark mode is shown. The icon is `aria-hidden`. Pressed state is conveyed by the attribute and by the icon, not by colour (§6.1).
2. **Name matches the text (WCAG 2.5.3):** the language toggle's visible text is "EN" and its accessible name starts with it: "EN, English", built from the visible code plus visually hidden text. The flag is `aria-hidden`.
3. **Language of the link:** `lang` on the link is the target language, because its text is in that language.
4. **Keyboard:** both are in the tab order, activate with Enter, and the button also with Space. Each has the focus ring (`color-focus-ring`, `border-width-focus`).
5. **Target size:** 40 × 40 px at least (WCAG 2.5.8).
6. **Reduced motion:** the icon swaps with no animation.
7. **No flash:** the pre-paint script is what keeps WCAG 2.3.1 (three flashes) and visitors with light sensitivity safe from a white flash on a dark choice.

### Tokens used
| Property | Token |
|---|---|
| Button and link shape | `radius-md`, `size-control-md` (40px) |
| Icon and code colour | `color-text-muted`; hover `color-text-default` on `color-action-secondary-bg-hover` |
| Code type | `label-md` |
| Icon size | `size-icon-md` |
| Focus ring | `color-focus-ring`, `border-width-focus`, 2px offset |
| Gap | `space-2` between the flag, the code and the next control |

**Contrast:** the icon and the code are muted text and a graphic on the header's surface, covered by the existing rules for text on every surface (7:1), non-text marks (3:1) and the focus ring (3:1). The hover pair, `color-text-default` on `color-action-secondary-bg-hover`, was missing and is now in `tokens/contrast-pairs.json` at 7:1.

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Theme label | `ThemeToggle`: `label` (`string`) | — | — | — | `"Dark mode"` | Accessible name of the button. |
| Storage key | `ThemeToggle`: `storageKey` (`string`) | — | — | — | `"px-mode"` | Must equal the key in `themeInitScript`. |
| Init script | `themeInitScript` (`string`) | — | — | — | — | Inline it in `<head>`. |
| Hydrate | `ThemeToggle`: `hydrate` (`boolean`) | — | — | — | `true` | `false` renders the button for `themeToggleScript`. Use no `client:*` directive with it. |
| Toggle script | `themeToggleScript` (`string`) | — | — | — | — | Inline it in `body`; only for `hydrate={false}`. |
| Target address | `LanguageToggle`: `href` (`string`) | — | — | — | required | The same page in the other language. |
| Target language | `LanguageToggle`: `lang` (`string`) | — | — | — | required | BCP 47 code of the target, for `lang` and `hreflang`. |
| Code | `LanguageToggle`: `children` (`string`) | — | — | — | required | Visible short code, such as "EN". |
| Language name | `LanguageToggle`: `name` (`string`) | — | — | — | required | Full name in that language, such as "English". |
| Flag | `LanguageToggle`: `flag` (`ReactNode`) | — | — | — | none | Decorative; rendered `aria-hidden`. |

### Related components
1. ACT-02 Icon button: the theme toggle's base.
2. ACT-07 Toggle button: the pressed-state pattern.
3. NAV-01 Top bar / Header: both sit in its actions slot.
4. NAV-08 Menu: for sites with more than two languages.

### Open
1. Whether the theme toggle needs a third "follow the system" state. Two states are simpler and match what the site does today, but a visitor who picked a mode cannot go back to following the system without clearing site data.
2. A strict Content-Security-Policy blocks inline scripts. The package would then publish the SHA-256 of each script (`themeInitScript`, `themeToggleScript`, `siteHeaderScript`) so a site can allow only those; decide when the first site with a CSP needs it.
3. The sun and moon icons are two Phosphor paths in the internal icon helper until the full icon generation (`tools/icons.mjs`) covers them.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-04 | First draft from the landing page's toggles (issue #93). |
| draft | 2026-12-04 | Web components built; hover contrast pair added. |
| draft | 2026-12-24 | Theme toggle without React in the browser: `hydrate={false}` and `themeToggleScript` (#240). |
