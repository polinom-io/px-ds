# Prose

Prose sets long text that is already HTML: an article, a privacy policy, a help page. Spec: CNT-01, Prose variant (`docs/specs/prose.md`).

```jsx
import { Prose } from '@polinom-io/px-ds-react';

<Prose variant="compact">
  <h2>What we collect</h2>
  <p>Only what the service needs. Read the <a href="/terms">terms of use</a>.</p>
</Prose>
```

- **The consumer provides** `children`, the rendered HTML. `variant="compact"` has smaller text and tighter spacing, for legal pages.
- **It only styles.** Prose never changes, checks or cleans the HTML. Sanitise HTML you did not write before rendering it.
- **Headings:** start at `h2`, because the page title stays outside, and don't skip a level. `h5` and `h6` look like `h4`.
- **Quote source:** put it in a `footer` inside the `blockquote`.
- **Wide tables and code need a wrapper**, which CSS cannot add. Have your Markdown step write it around each `table` and `pre`, with a different name for each one:

  ```html
  <div role="region" aria-label="Retention periods" tabindex="0">
    <table>…</table>
  </div>
  ```

  The wrapper scrolls and takes keyboard focus. Without it, the cells of a wide table get very narrow. If your highlighter puts `tabindex="0"` on `pre`, as Shiki does, remove it, so there is one tab stop and not two.
- **Inside a flex or grid parent**, give the item that holds Prose `min-width: 0`. Without it, the item grows to the widest table or code line and the page scrolls sideways.
- **In Astro:** No directive needed.
