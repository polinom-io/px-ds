# ArticleCard

ArticleCard previews an article and opens it: a blog post, a news item. Spec: DSP-01, Article variant (`docs/specs/article-card.md`).

```jsx
import { ArticleCard } from '@polinom-io/px-ds-react';

<ArticleCard
  title="Pricing by degree"
  href="/blog/pricing-by-degree"
  date={{ iso: '2026-12-25', label: '25 Dec 2026' }}
  meta="4 min read"
  excerpt="Why the price follows the shape of the work."
  image={<img src="/covers/pricing.png" alt="" />}
/>
```

- **The consumer provides** `title` and `href`; `date`, `meta`, `excerpt`, `image` and `tone` are optional. Format `date.label` in the reader's language. `date.iso` is `YYYY-MM-DD` and goes to `datetime` as it is.
- **One link:** the title is the link, and its hit area covers the whole card. Don't put another link or button inside.
- **Heading level:** `h2` by default. Use `as="h3"` under a section with its own `h2`.
- **Image:** shown at 16:9 and cropped to fill. Use `alt=""` unless it says something the text does not.
- **Tone:** an accent on the top edge, as in Card. Decoration only, never a meaning.
- **Layout:** the consumer lays out the list or grid, with `space-5` between stacked cards.
- **No destination?** Use Card.
- **In Astro:** No directive needed. Pass the image as a named slot: `<img slot="image" src="…" alt="" />`.
