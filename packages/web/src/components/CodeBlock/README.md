# CodeBlock

CodeBlock shows code in the monospace font, inline in a sentence or as a block, with an optional copy button. Spec: DSP-13 Code block (Inline and Block, with copy).

```jsx
import { CodeBlock } from '@polinom-io/px-ds-react';

<CodeBlock
  label="Install command"
  code="pnpm add @polinom-io/px-ds-react"
  copy={{ label: 'Copy', copiedLabel: 'Copied', failedLabel: 'Could not copy' }}
/>

<p>Use <CodeBlock inline code="px-card" /> for the class.</p>
```

- **The consumer provides** `code`. A block also needs `label`, the name of the region for screen readers (for example "Install command"). Inline needs nothing else.
- **Kept as written:** spaces and line breaks stay as given, in `pre > code`. A long line scrolls sideways inside the block, never the page.
- **Keyboard:** the block is a named region you can focus to scroll it with the arrow keys, as the Table does.
- **Copy button:** give `copy` with its three phrases (translated by you) to get a ghost button named by `copy.label`. The name never changes; a status line beside it (`role="status"`) says "Copied" or "Could not copy" for three seconds, so the result is visible and announced. If the browser has no clipboard or refuses, it says so instead of failing silently.
- **Only after hydration:** the button is not in the server HTML, so a page without JavaScript shows no control that does nothing. In Astro, a block with `copy` needs `client:visible`; without `copy` it needs no directive.
- **No syntax colours:** the text is `color-text-default` on `color-surface-default` (7:1 on every surface), with a subtle border. Colour never carries meaning, so there is nothing to lose for colour-blind readers. Highlighting waits for the syntax tokens (#69).
- **Inline:** `code.px-code` on `color-surface-sunken`, in the same text colour.
- **Not built yet:** syntax highlighting, line numbers, and a wrap option.
- **In Astro:** No directive without `copy`; `client:visible` with it.
