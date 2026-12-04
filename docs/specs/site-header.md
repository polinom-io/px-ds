# Site header and skip link  (`NAV-01`, `NAV-09`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Status:** Design ☐ · Docs ☐     **Owner:** core team (spec and web build)     **Version:** draft

This spec covers the marketing-site use of NAV-01 Top bar / Header, plus its companion NAV-09 Skip link. App bars with avatar, menu or search are not covered yet.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | In design | `SiteHeader`, `SkipLink` | Server-rendered, no client JavaScript. |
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
3. **Brand slot:** the wordmark or logo, as a link to the home page. The consumer provides it; the logo component (CNT-04) is not built yet.
4. **Section nav:** a `nav` landmark with a short list of links.
5. **Actions slot:** page-level controls at the end, such as the theme and language toggles. The consumer provides them.

### Variants
| Variant | Purpose | Notes |
|---|---|---|
| **Default** | Opaque bar on `color-surface-default` with a hairline bottom edge | The only variant in 0.x. |
| **Transparent** | Over a hero image | Not built; needs a contrast rule for text over media first. |

### Behavior
1. **Sticky:** the bar stays at the top while scrolling (`position: sticky`, `z-sticky`). It never hides on scroll down.
2. **Anchors:** the page sets `scroll-padding-top` to the bar's height, so an anchor target or a focused element is never covered by it (WCAG 2.2: 2.4.11 Focus Not Obscured).
3. **Narrow screens (below `bp-md`, 768px):** the section links wrap onto a second row under the brand and actions, so every link stays visible and no JavaScript is needed. A menu button that opens NAV-08 Menu is a later variant (Open).
4. **Current page:** the link for the current page carries `aria-current="page"` and is also set apart by an underline, not by colour alone (§6.1).
5. **Skip link:** hidden until it receives focus, then shown at the top left above the header with the focus ring. Activating it moves focus to the main content.

### Content guidelines
1. Section links: one or two words, sentence case. Five links at most.
2. The brand link's accessible name is the company name, not "Home".
3. Translated labels may grow by 40%; the row wraps rather than truncating.
4. Skip link text: "Skip to content" (Spanish: "Saltar al contenido").

### Accessibility
1. **Landmarks:** `header` for the bar, `nav` for the links with `aria-label` ("Main"). Translate it. The page needs exactly one `main`, which the skip link targets by `id`.
2. **Skip link:** a real `<a href="#main">` and the first focusable element on the page. When it is visible its text meets 7:1 and it has the focus ring (≥3:1). The target must be focusable: the consumer gives `main` `tabindex="-1"`, or the component does.
3. **Order:** skip link, brand, section links, actions. Reading and tab order match.
4. **Keyboard:** every link and control has a visible focus ring (`color-focus-ring`, `border-width-focus`) that the sticky bar does not cover.
5. **Target size:** links and controls are at least 24 × 24 CSS px (WCAG 2.5.8); controls in the actions slot follow ACT-02 (40px).
6. **Reduced motion:** nothing animates.
7. **Not by colour alone:** the current page, hover and focus states do not rely on colour only.

### Tokens used
| Property | Token |
|---|---|
| Bar ground | `color-surface-default` |
| Bottom edge | `color-border-subtle`, `border-width-hairline` |
| Link text | `color-text-default`; hover and current: underline |
| Brand text | `title-md`, `color-text-default` |
| Link type | `label-md` |
| Focus ring | `color-focus-ring`, `border-width-focus`, 2px offset |
| Skip link fill and text | `color-action-primary-bg`, `color-action-primary-fg`, `label-md` |
| Stacking | `z-sticky` for the bar; the skip link sits above it |
| Spacing | `space-4` vertical padding, `space-6` between groups, `space-2` between wrapped rows |
| Breakpoint | `bp-md`. CSS custom properties cannot be used inside a media query, so the stylesheet repeats the value; a test keeps the two equal. |

**Contrast:** the build PR checks every pair above against `tokens/contrast-pairs.json`, adds the ones that are missing, and none may fail 7:1 (3:1 for the focus ring and the hairline edge) in any of the four themes.

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Brand | `brand` (`ReactNode`) | — | — | — | required | The wordmark or logo, already wrapped in a link. |
| Links | `links` (`{ label, href, current? }[]`) | — | — | — | `[]` | Section nav; `current` sets `aria-current="page"`. |
| Nav label | `navLabel` (`string`) | — | — | — | `"Main"` | Accessible name of the `nav`. |
| Actions | `actions` (`ReactNode`) | — | — | — | none | Toggles and other controls. Functions can't cross an Astro island, so interactive actions are their own islands. |
| Skip link | `SkipLink`: `href` (`string`), `children` (`string`) | — | — | — | `"#main"` | Rendered by the consumer before `SiteHeader`. |

### Related components
1. ACT-02 Icon button and ACT-07 Toggle button: the theme and language toggles go in the actions slot.
2. ACT-03 Link: the section links.
3. NAV-08 Menu: the later narrow-screen menu.
4. CNT-04 Logo: the brand slot once it is built.
5. LAY-08 Visually hidden: the skip link uses the same hiding technique until it is focused.
6. MKT-01 Hero: holds the page's primary action.

### Open
1. Whether the narrow-screen variant should become a menu button with NAV-08. Hiding the links without any replacement, as a site did under 720px, leaves small-screen visitors with no navigation, so this spec requires them to stay reachable.
2. How the logo is delivered (CDN, or inside the package). It is being decided separately, so the brand slot takes any node for now.
3. A `Transparent` variant over media, which needs its own contrast rule.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-04 | First draft from the landing page's header and skip link (issue #91). |
