---
id: NAV-10
name: Site footer
variant: Minimal
status: current
flutter: null
web: [SiteFooter]
added-in-flutter: null
added-in-web: v1.3.0
updated-in: unreleased
---
# Site footer  (`NAV-10`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec and web build)

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | In build | `SiteFooter` | Server-rendered, no client JavaScript. Minimal variant only. |
| Mobile (Flutter / Dart) — Phase 1 | Won't do | — | A marketing-site pattern. |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
The strip that closes every page of a marketing site: who we are, where else to go, and the legal line.

### When to use / When not to use
1. Use once per page, after `main`.
2. Don't use inside an app.
3. Don't put the page's primary action here; it belongs in the hero (MKT-01) or a closing call to action (MKT-03).

### Anatomy
1. **Footer landmark:** one `footer`.
2. **Brand slot:** the wordmark or logo, as a link to the home page. The consumer provides it.
3. **Link row:** a `nav` landmark with a short list of links (privacy, terms, contact).
4. **Legal line:** the copyright or legal text.

### Variants
| Variant | Purpose | Notes |
|---|---|---|
| **Minimal** | Brand, link row, legal line | The only variant in 0.x. |
| **Full** | Grouped links under headings, extra columns | Not built; needs a decision on heading levels first. |

### Options
1. **Contained:** the content stays centred in the page's content width while the background stays full width. The width is `container-max` with `space-6` at each side, the same as Container (LAY-04, size `lg`) from `bp-md`.
2. **Surface:** `sunken` (default) sets the footer apart from the page. `page` puts it on the page's own surface, with the top edge as the only separation. Use it when a logo's own background would disappear on the sunken surface in dark mode.

### Behavior
1. Not sticky. It sits at the end of the page content.
2. Wide screens (`bp-md`, 768px and up): brand at the start, links at the end of the same row, the legal line on its own row below.
3. Narrow screens: brand, links, legal line stack in one column. The links wrap rather than truncate.
4. The link for the current page has `aria-current="page"` and an underline, not colour alone (§6.1).

### Content guidelines
1. Links: one or two words, sentence case. Six at most.
2. The brand link's accessible name is the company name.
3. Legal line: "© year company name", translated by the consumer.
4. Translated labels may grow by 40%; the row wraps.

### Accessibility
1. **Landmarks:** `footer` is the page's `contentinfo` landmark when it is a direct child of `body`, so there is one per page and it is not inside `main`. The `nav` has `aria-label` ("Footer"), translated, so it is told apart from the header's.
2. **Order:** brand, links, legal line.
3. **Keyboard:** every link has a visible focus ring (`color-focus-ring`, `border-width-focus`).
4. **Target size:** links are at least 24 × 24 CSS px (WCAG 2.5.8).
5. **Not by colour alone:** current page and hover are underlined.

### Tokens used
| Property | Token |
|---|---|
| Ground | `color-surface-sunken`; `color-surface-page` with the `page` surface |
| Top edge | `color-border-subtle`, `border-width-hairline` |
| Brand | `title-md`, `color-text-default` |
| Links | `label-md`, `color-text-default`; hover and current: underline |
| Legal line | `body-sm`, `color-text-muted` |
| Focus ring | `color-focus-ring`, `border-width-focus`, 2px offset |
| Spacing | `space-8` vertical padding, `space-6` horizontal and between links, `space-4` between rows |
| Content width | `container-max`, when contained |
| Breakpoint | `bp-md`; the stylesheet repeats the value because a media query cannot read a variable. |

**Contrast:** text on both surfaces is covered by the existing rule for text on every surface (7:1), and the focus ring by its rule on every surface (3:1). The hairline edge is decorative and needs no pair.

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Brand | `brand` (`ReactNode`, optional) | — | — | — | none | The wordmark or logo, already wrapped in a link. Optional so Astro can pass it as a named slot; without it, the brand area is not rendered. |
| Links | `links` (`{ label, href, current? }[]`) | — | — | — | `[]` | No `nav` is rendered when empty. |
| Nav label | `navLabel` (`string`) | — | — | — | `"Footer"` | Accessible name of the `nav`. |
| Legal | `legal` (`ReactNode`) | — | — | — | none | The legal line. |
| Contained | `contained` (`boolean`) | — | — | — | `false` | Keeps the content in the page's content width. |
| Surface | `surface` (`'sunken' \| 'page'`) | — | — | — | `'sunken'` | The background. |

### Related components
1. ACT-03 Link: the link row.
2. NAV-01 Top bar / Header: the page's other `nav`, which is why this one is labelled.
3. LAY-05 Divider: the top edge may become a Divider later.
4. CNT-04 Logo: the brand slot once it is built.

### Open
1. Heading levels and column layout for the Full variant.
2. How the logo is delivered; the brand slot takes any node for now.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-04 | First draft from the landing page's footer (issue #92), with the minimal variant built. |
| draft | 2026-12-24 | New options `contained` and `surface` (#223). |
| unreleased | 2026-12-25 | `brand` is optional, so Astro can pass it as a named slot. |
