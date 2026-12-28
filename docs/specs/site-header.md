---
id: [NAV-01, NAV-09]
name: Site header and skip link
status: current
flutter: null
web: [SiteHeader, SkipLink, siteHeaderScript]
added-in-flutter: null
added-in-web: v1.3.0
updated-in: unreleased
---
# Site header and skip link  (`NAV-01`, `NAV-09`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec and web build)

This spec covers the marketing-site use of NAV-01 Top bar / Header, plus its companion NAV-09 Skip link. App bars with avatar, menu or search are not covered yet.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | In build | `SiteHeader`, `SkipLink`, `siteHeaderScript` | Server-rendered; `SiteHeader` needs client JavaScript only for the narrow-screen Menu button: React, or a small script (Behavior 6). `SkipLink` needs no JavaScript. |
| Mobile (Flutter / Dart) — Phase 1 | Won't do | — | A marketing-site pattern; apps use NAV-07 Bottom navigation and NAV-03 Tabs. |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
The strip at the top of every page of a marketing site: who we are, where to go next, and a place for page-level controls (theme and language toggles). The skip link lets keyboard and screen-reader users jump past it.

### When to use / When not to use
1. Use on every page of a marketing site, once, as the first element in `body` after the skip link.
2. Don't use inside an app: use NAV-07 Bottom navigation on mobile, NAV-02 Side navigation on wide screens.
3. Don't put more than one primary call to action in the header; the page's one primary action lives in the hero (MKT-01).

### Anatomy
1. **Skip link** (NAV-09): the first focusable element of the page, outside the header.
2. **Header bar:** one `header` landmark, sticky.
   1. **Menu button** (narrow screens only): shows the section nav on demand.
3. **Brand slot:** the wordmark or logo, as a link to the home page. The consumer provides it; the logo component (CNT-04) is not built yet.
4. **Section nav:** a `nav` landmark with a short list of links. On wide screens it sits in the bar; on narrow screens it is the menu panel.
5. **Actions slot:** page-level controls at the end, such as the theme and language toggles. The consumer provides them.

### Variants
| Variant | Purpose | Notes |
|---|---|---|
| **Default** | Opaque bar on `color-surface-default` with a hairline bottom edge | The only variant in 0.x. |
| **Transparent** | Over a hero image | Not built; needs a contrast rule for text over media first. |

Two options, both web only and off by default, match the footer's (`site-footer.md`):

1. **Contained:** the content stays centred in the page's content width while the background stays full width. The width is `container-max` with `space-6` at each side.
2. **Surface:** `default` sets the bar apart from the page. `page` puts it on the page's own surface, with the bottom edge as the only separation. The open menu panel keeps `color-surface-raised`.

The section nav has two layouts, chosen by width: **inline** at `bp-md` (768px) and above, and a **menu** below it.

### Behavior
1. **Sticky:** the bar stays at the top while scrolling (`position: sticky`, `z-sticky`). It never hides on scroll down.
2. **Anchors:** the page sets `scroll-padding-top` to the bar's height, so an anchor target or a focused element is never covered by it (WCAG 2.2: 2.4.11 Focus Not Obscured).
3. **Narrow screens (below `bp-md`, 768px): menu.** The section links move into a panel opened by a Menu button, next to the actions slot.
   1. **Pattern:** a disclosure, not an ARIA `menu`. The button has `aria-expanded` and `aria-controls`; the panel holds the same `nav` and list of links. `role="menu"` is for application menus (NAV-08) and would break how screen readers read a list of links.
   2. **Open:** the panel drops below the bar, full width, on `color-surface-raised`. It pushes nothing and does not trap focus; it is not a dialog.
   3. **Close:** Escape (focus returns to the button), activating a link, moving focus out of the header, activating the button again, or growing the window to `bp-md` or wider.
   4. **No JavaScript:** the menu is an enhancement. Without script the links stay visible and wrap onto a second row, so navigation is never lost. The component renders that layout on the server, and the Menu button appears once its script has run.
   5. **Motion:** none; the panel appears and disappears at once.
   6. **Phones (below `bp-sm`, 640px):** the Menu button shows its icon only, and the bar's side padding and column gap shrink, so a brand up to 178px wide and two actions fit at 360px. A wider brand or more actions is the consumer's to size.
4. **Current page:** the link for the current page carries `aria-current="page"` and is also set apart by an underline, not by colour alone (§6.1).
5. **Skip link:** hidden until it receives focus, then shown at the top left above the header with the focus ring. Activating it moves focus to the main content.
6. **Without React in the browser:** a site that ships no React sets `hydrate={false}` and puts `siteHeaderScript` (a string) inline, right after the header.
   1. The server renders the Menu button too, hidden, with the links visible as in 3.4.
   2. The script turns on the narrow-screen layout and the Menu button, which then opens and closes as in 3.1 to 3.3.
   3. Without JavaScript the page stays as in 3.4: links visible, no Menu button.
   4. Running the script twice changes nothing, and it ignores a `SiteHeader` that React hydrates.
   5. The controls in the actions slot need the same treatment, for example `ThemeToggle` with `hydrate={false}`.

### Content guidelines
1. Section links: one or two words, sentence case. Five links at most.
2. The brand link's accessible name is the company name, not "Home".
3. Translated labels may grow by 40%; the row wraps rather than truncating.
4. Skip link text: "Skip to content" (Spanish: "Saltar al contenido").

### Accessibility
1. **Landmarks:** `header` for the bar, `nav` for the links with `aria-label` ("Main"). Translate it. The page needs exactly one `main`, which the skip link targets by `id`.
2. **Skip link:** a real `<a href="#main">` and the first focusable element on the page. When it is visible its text meets 7:1 and it has the focus ring (≥3:1). The target must be focusable: the consumer gives `main` `tabindex="-1"`, or the component does.
3. **Order:** skip link, brand, section links, actions. Reading and tab order match. On narrow screens: skip link, brand, Menu button, actions, and the panel's links directly after the button when it is open.
4. **Keyboard:** every link and control has a visible focus ring (`color-focus-ring`, `border-width-focus`) that the sticky bar does not cover. On the Menu button, Enter and Space toggle the panel and Escape closes it; Tab moves through the links in order. Arrow keys are not required, because this is a list of links, not a menu.
   1. **Menu button name:** "Menu" (Spanish: "Menú"). From `bp-sm` it is visible text next to an icon, and the accessible name starts with it (WCAG 2.5.3). On phones the text is hidden from view only and stays the name. The icon is decorative.
   2. **Announcement:** `aria-expanded` conveys open and closed; nothing else is announced.
5. **Target size:** links and controls are at least 24 × 24 CSS px (WCAG 2.5.8); the Menu button and the links in the panel are at least 44 px high (the icon-only button is also 44 px wide), since they are touch targets (§6); controls in the actions slot follow ACT-02 (40px).
6. **Reduced motion:** nothing animates.
7. **Not by colour alone:** the current page, hover and focus states do not rely on colour only.

### Tokens used
| Property | Token |
|---|---|
| Bar ground | `color-surface-default`; `color-surface-page` with the `page` surface |
| Content width | `container-max`, when contained |
| Bottom edge | `color-border-subtle`, `border-width-hairline` |
| Link text | `color-text-default`; hover and current: underline |
| Brand text | `title-md`, `color-text-default` |
| Link type | `label-md` |
| Focus ring | `color-focus-ring`, `border-width-focus`, 2px offset |
| Skip link fill and text | `color-action-primary-bg`, `color-action-primary-fg`, `label-md` |
| Stacking | `z-sticky` for the bar; the skip link sits above it |
| Menu panel | `color-surface-raised`, `shadow-2`, `color-border-subtle` top edge; links `label-md`, `space-3` vertical padding |
| Menu button | ACT-01 Button, `ghost` variant, `size-touch-min`; icon `size-icon-md`; icon only below `bp-sm` |
| Spacing | `space-4` vertical padding, `space-6` between groups, `space-2` between wrapped rows (no-script layout) |
| Breakpoint | `bp-md`; `bp-sm` for the phone layout, with `space-4` side padding and `space-2` column gap. CSS custom properties cannot be used inside a media query, so the stylesheet repeats the value; a test keeps the two equal. |

**Contrast:** every text and control pair above is already in `tokens/contrast-pairs.json`: text on every surface and on `-raised` (7:1), the skip link label on `color-action-primary-bg` (7:1) and the focus ring on every surface (3:1). The hairline edge is decorative and needs no pair.

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Brand | `brand` (`ReactNode`, optional) | — | — | — | none | The wordmark or logo, already wrapped in a link. Optional so Astro can pass it as a named slot; without it, the brand area is not rendered. |
| Links | `links` (`{ label, href, current? }[]`) | — | — | — | `[]` | Section nav; `current` sets `aria-current="page"`. |
| Nav label | `navLabel` (`string`) | — | — | — | `"Main"` | Accessible name of the `nav`. |
| Menu label | `menuLabel` (`string`) | — | — | — | `"Menu"` | Name of the Menu button; visible from `bp-sm`. |
| Actions | `actions` (`ReactNode`) | — | — | — | none | Toggles and other controls. Functions can't cross an Astro island, so interactive actions are their own islands. |
| Contained | `contained` (`boolean`) | — | — | — | `false` | Keeps the content in the page's content width. |
| Surface | `surface` (`'default' \| 'page'`) | — | — | — | `'default'` | The bar's background. |
| Hydrate | `hydrate` (`boolean`) | — | — | — | `true` | `false` renders the Menu button for `siteHeaderScript`. Use no `client:*` directive with it. |
| Header script | `siteHeaderScript` (`string`) | — | — | — | — | Inline it right after the header; only for `hydrate={false}`. |
| Skip link | `SkipLink`: `href` (`string`), `children` (`string`) | — | — | — | `"#main"` | Rendered by the consumer before `SiteHeader`. |

### Related components
1. ACT-02 Icon button and ACT-07 Toggle button: the theme and language toggles go in the actions slot.
2. ACT-03 Link: the section links.
3. NAV-08 Menu: not used here. The narrow-screen menu is a disclosure of links; NAV-08 is for application menus with `role="menu"`.
4. CNT-04 Logo: the brand slot once it is built.
5. LAY-08 Visually hidden: the skip link uses the same hiding technique until it is focused.
6. MKT-01 Hero: holds the page's primary action.

### Open
1. Whether the menu should close when focus leaves the header, as written, or only on Escape and link activation. Closing on blur is simpler to reason about; the build PR tests both with a keyboard and a screen reader.
2. How the logo is delivered (CDN, or inside the package). It is being decided separately, so the brand slot takes any node for now.
3. A `Transparent` variant over media, which needs its own contrast rule.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-04 | First draft from the landing page's header and skip link (issue #91). |
| draft | 2026-12-04 | Narrow screens use a disclosure menu, with the links staying visible when scripts do not run. |
| draft | 2026-12-24 | Menu without React in the browser: `hydrate={false}` and `siteHeaderScript` (#240). |
| unreleased | 2026-12-25 | `brand` is optional, so Astro can pass it as a named slot. |
| unreleased | 2026-12-27 | New options `contained` and `surface` (#294). |
| unreleased | 2026-12-28 | On phones the Menu button shows only its icon and the bar is tighter (#306). |
