# SiteFooter

SiteFooter closes a marketing page with the brand, a row of links and a legal line. Spec: NAV-10 ([docs/specs/site-footer.md](../../../../../docs/specs/site-footer.md)).

```jsx
import { SiteFooter } from '@polinom-io/px-ds-react';

<SiteFooter
  brand={<a href="/">Polinom.io</a>}
  links={[
    { label: 'Privacy', href: '/privacy' },
    { label: 'Contact', href: '/contact' },
  ]}
  legal="© 2026 Polinom.io"
/>
```

- **The consumer provides** `brand` (already a link to the home page), `links` and `legal`. Translate `navLabel` ("Footer").
- **One per page.** It renders a `footer`, which is the page's `contentinfo` landmark when it sits directly in `body`. Put it after `main`, not inside it.
- **Links:** a short row, wrapping on narrow screens. `current` marks the page with `aria-current="page"` and an underline, never colour alone.
- **Type and colour:** the brand is `title-md`, links are `label-md` in `color-text-default`, the legal line is `body-sm` in `color-text-muted`, on `color-surface-sunken` or `color-surface-page`. Each pair passes 7:1.
- **Width:** the background is always full width. `contained` centres the content in the page's content width: `container-max` (1200px) with `space-6` (24px) at each side, so a page column with the same two tokens lines up with it.
- **Background:** `surface="page"` puts the footer on `color-surface-page`, with its top edge as the only separation. Use it when a logo's own background would disappear on the sunken surface in dark mode.
- **Not built yet:** the full variant with grouped links and headings.
- **In Astro:** No directive needed. An `.astro` wordmark can't be a React prop, so pass it as a named slot: `<SiteFooter links={links} legal="© 2026 Polinom.io"><Wordmark slot="brand" href="/" /></SiteFooter>`. `brand` is optional for this reason; without a brand, the brand area is not rendered.
