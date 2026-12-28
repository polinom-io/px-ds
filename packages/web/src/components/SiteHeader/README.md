# SiteHeader and SkipLink

SiteHeader is the sticky bar at the top of a marketing page: brand, section links and page-level controls. SkipLink lets keyboard users jump past it. Spec: NAV-01 and NAV-09, in [docs/specs/site-header.md](../../../../../docs/specs/site-header.md).

```astro
---
import { SiteHeader, SkipLink } from '@polinom-io/px-ds-react';
---
<body>
  <SkipLink>Skip to content</SkipLink>
  <SiteHeader
    client:load
    brand={<a href="/">Polinom.io</a>}
    links={[
      { label: 'Approach', href: '/approach', current: true },
      { label: 'Contact', href: '/contact' },
    ]}
    actions={<ThemeToggle client:load />}
  />
  <main id="main" tabindex="-1">…</main>
</body>
```

- **The consumer provides** `brand` (already a link to the home page), `links`, and optionally `actions`. Translate `navLabel` ("Main"), `menuLabel` ("Menu") and the skip link text.
- **The skip link goes first.** It is the first focusable element on the page, before the header. `main` needs the `id` it points to and `tabindex="-1"`, so focus lands there.
- **Wide screens (768px and up):** the links sit in the bar. The current page's link gets `aria-current="page"` and an underline, never colour alone.
- **Narrow screens:** after hydration, the links move into a panel opened by a Menu button. It is a disclosure, not an ARIA `menu`: Enter or Space toggles it, Escape closes it and returns focus to the button, and it also closes when a link is chosen, when focus leaves the header, and when the window grows to the wide layout.
- **Phones (below 640px):** the Menu button shows only its icon; `menuLabel` stays its name. A brand up to 178px wide and two actions fit at 360px.
- **Without JavaScript** the links stay visible and wrap onto a second row, so navigation is never lost. Hydrate with `client:load` so the Menu button is there at first paint.
- **Sticky:** set `scroll-padding-top` on `html` to the bar's height, so an anchor target or focused element is never covered by it.
- **Width:** the bar is always full width. `contained` centres its content in the page's content width, `container-max` (1200px) with `space-6` (24px) at each side, so it lines up with the page column and a contained `SiteFooter`.
- **Background:** `surface="page"` puts the bar on `color-surface-page`, with its bottom edge as the only separation.
- **Actions** are their own islands: a function cannot cross an Astro island boundary, so pass controls that hydrate themselves.
- **Not built yet:** the logo component (CNT-04) and a transparent variant over media.
- **In Astro:** `SiteHeader` needs a directive (`client:load`), or `hydrate={false}` with the script. `SkipLink` needs none. Pass an `.astro` wordmark as a named slot, and the page controls through `slot="actions"`: `<SiteHeader links={links} hydrate={false}><Wordmark slot="brand" href="/" /><ThemeToggle slot="actions" hydrate={false} /></SiteHeader>`. `brand` is optional so this type-checks; without a brand, the brand area is not rendered.

## Without React in the browser

Set `hydrate={false}`, use no `client:*` directive, and inline `siteHeaderScript` right after the header. The Menu button is in the server HTML, hidden until the script runs. Without JavaScript the links stay visible.

```astro
<SiteHeader hydrate={false} brand={…} links={…} />
<script is:inline set:html={siteHeaderScript} />
```

A `ThemeToggle` in `actions` needs `hydrate={false}` and `themeToggleScript` too.
