# SectionHead

SectionHead opens a page section with an optional eyebrow, a title and an optional lead. Spec: LAY-07 (marketing variant).

```jsx
import { SectionHead } from '@polinom-io/px-ds-react';

<section aria-labelledby="approach">
  <SectionHead
    id="approach"
    eyebrow="How we work"
    title="Four terms, one team"
    lead="Every engagement covers strategy, design, build and operation."
  />
</section>
```

- **The consumer provides** `title`, plus an optional `eyebrow` and `lead`. Set the heading level with `as` (default `h2`) so the page outline stays in order. Set `id` to label the section with `aria-labelledby`.
- **Eyebrow:** a short plain-text label, not a heading. Write it in sentence case; don't use all caps to style it.
- **Type and colour:** the eyebrow is `label-md` and the lead `body-lg`, both in `color-text-muted`. The title is `heading-md` in `color-text-default`. Each passes 7:1 on every surface.
- **Not a landmark:** it renders a `div`, not `header`, so it never becomes a banner landmark at page level.
- **Alignment:** `align="center"` for hero-like sections; the default is `start`.
- **Not built yet:** the page-header variants with actions, breadcrumbs or tabs.
- **In Astro:** No directive needed.
