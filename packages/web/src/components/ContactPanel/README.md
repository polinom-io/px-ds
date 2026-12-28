# ContactPanel

ContactPanel tells people how to reach a person and offers one main action, near the end of a page. Spec: MKT-03, Contact panel variant (`docs/specs/contact-panel.md`).

```jsx
import { ContactPanel } from '@polinom-io/px-ds-react';

<ContactPanel
  title="Let's talk"
  email="hello@example.com"
  note="We answer within one working day."
  actionLabel="Write to us"
  actionHref="mailto:hello@example.com"
/>
```

- **The consumer provides** `title`, `email`, `actionLabel` and `actionHref`; `note` is optional, one short line (up to about 100 characters; a longer one wraps beside the title).
- **Email:** shown as typed, as a `mailto:` link that is always underlined. It never truncates: when it does not fit, it wraps before the `@` or a dot.
- **Accessibility:** a `section` named by its heading. The heading is an `h2` by default; use `as="h3"` under a section with its own `h2`.
- **Layout:** one row from `bp-md` (768px) up, stacked below. The limit grows with the browser's text size. The button keeps its natural width.
- **Use it once** per page. For a form, build a contact form section instead.
- **In Astro:** No directive needed.
