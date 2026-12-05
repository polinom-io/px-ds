# Formula

Formula shows a monospace formula, such as a polynomial, with superscripts and a text alternative. It is its own primitive, not a Code block variant: a formula is read as maths, a code block as source. No spec item covers it; it is a Polinom.io brand element.

```jsx
import { Formula } from '@polinom-io/px-ds-react';

<Formula
  block
  expression="p(x) = x^3 + 2x^2 - x + 1"
  label="p of x equals x cubed plus 2 x squared minus x plus 1"
/>
```

- **The consumer provides** `expression` and `label`, both required. Write `^n` or `^{n}` for a superscript (`x^3`, `x^{-1}`); a caret with no exponent after it stays text.
- **Text alternative:** the formula renders as one `role="img"` with `label` as its name, and the visual copy is `aria-hidden`. Screen readers say the label, not "x 3". Write the label as you would say it aloud.
- **Inline or block:** inline by default, so it can sit in a sentence. `block` makes a panel on `color-surface-sunken` with a subtle border; it scrolls sideways if the formula is wider than the page.
- **Type and colour:** `code-md` in `color-text-default`, 7:1 on every surface (the sunken panel included).
- **Not built yet:** other maths (fractions, roots, sums). For those, use MathML in your page.
- **In Astro:** No directive needed.
