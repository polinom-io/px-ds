# Steps

Steps shows numbered process steps: a mono label ("01"), a title and optional text, in a column or a row. It is a static content list, not NAV-06 Stepper, which shows progress state.

```jsx
import { Steps } from '@polinom-io/px-ds-react';

<Steps
  label="How we work"
  layout="row"
  items={[
    { title: 'Listen', text: 'We learn the problem first.' },
    { title: 'Build', text: 'Small steps, tested.' },
  ]}
/>
```

- **The consumer provides** `items` (each with `title` and optional `text`) and, if the list needs a name, `label`.
- **Semantics:** an ordered list. The "01" label is hidden from assistive technology, because the list already announces each position. `role="list"` stays on the `ol` because Safari drops list semantics when `list-style` is `none`.
- **Type and colour:** the label is `code-md` and the text `body-md`, both in `color-text-muted`; the title is `title-md` in `color-text-default`. Each passes 7:1 on every surface.
- **Layout:** `column` by default. `row` puts the steps side by side from 768px and stacks them below.
- **Dividers:** `divided` draws a subtle line between the steps (`color-border-subtle`). In a row, from 768px, the lines are vertical and a stronger one runs above the steps (`color-border-strong`). They are decoration: the order and the numbers carry the meaning, so screen readers don't meet them.
- **Titles are not headings:** put a heading above the list if the section needs one (see SectionHead).
- **Not built yet:** a connector line between steps, and a state per step (use Stepper when it exists).
- **In Astro:** No directive needed.
