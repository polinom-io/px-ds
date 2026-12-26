# EmptyState

EmptyState explains why there is nothing to show and what the person can do next: a 404 page, a search with no results, an empty list, a failed load. Spec: FBK-08 (`docs/specs/empty-state.md`).

```jsx
import { Button, EmptyState } from '@polinom-io/px-ds-react';

<EmptyState
  variant="not-found"
  size="page"
  title="Page not found"
  text="The address may have changed."
  action={<Button href="/">Go to the home page</Button>}
/>
```

- **The consumer provides** `variant` and `title`; `text`, `action`, `secondaryAction` and `icon` are optional. The variant (`not-found`, `no-results`, `first-use`, `no-permission` or `error`) only sets the icon.
- **`error` always needs an action:** try again, or a way out when trying again can't help.
- **Actions:** one `Button`, then a plain link in `secondaryAction`, which gets the link colour and underline.
- **Heading:** an `h1` at page size and an `h2` inline. Change it with `as`.
- **Icon:** decorative. Replace it with `icon`, or hide it with `showIcon={false}`.
- **Announce it when it replaces content** without a page load, such as after a search. Render it inside a status element that is on the page from the start, because a live region added together with its text is often not read:

  ```jsx
  <div role="status">
    {results.length === 0 ? <EmptyState variant="no-results" title="No articles match" /> : null}
  </div>
  ```

- **404 page:** use it as the page's main content. A static host can't know the visitor's language, so choose the default yourself.
- **In Astro:** No directive needed.
