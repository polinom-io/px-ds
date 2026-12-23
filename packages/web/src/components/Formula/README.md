# Formula

Formula shows a monospace formula, such as a polynomial, with superscripts and a text alternative. It is its own primitive, not a Code block variant: a formula is read as maths, a code block as source. No spec item covers it; it is a Polinom.io brand element.

```jsx
import { Formula } from '@polinom-io/px-ds-react';

<Formula
  block
  expression="p(x) = [x^3]{quaternary} + [2x^2]{tertiary} - [x]{secondary} + [1]{primary}"
  label="p of x equals x cubed plus 2 x squared minus x plus 1"
/>
```

- **The consumer provides** `expression` and `label`, both required. Write `^n` or `^{n}` for a superscript (`x^3`, `x^{-1}`); a caret with no exponent after it stays text.
- **Coloured terms:** wrap a term as `[term]{tone}` to colour it with an accent (`primary` to `quinary`); the superscript still works inside. Which term gets which tone is the consumer's choice. Colour is decoration only: the `label` carries the meaning, so nothing depends on seeing the colour. A tone name outside the five stays as plain text, brackets included.
- **Text alternative:** the formula renders as one `role="img"` with `label` as its name, and the visual copy is `aria-hidden`. Screen readers say the label, not "x 3". Write the label as you would say it aloud.
- **Equations:** when `expression` has a ` = ` (with spaces) outside brackets, the first one splits it into columns: the left side and the `=` stay in place, and the right side wraps in its own column, so a continuation line never runs back under the left side. The right side breaks before its operators (` · `, ` − `, ` + `, ` - `, ` × `), and each operator stays on the line of the term after it. A term with parentheses, such as `(1 − Control)`, never breaks. A term of words longer than the column still wraps between its words. A formula without ` = ` renders as one line of text, as before.
- **Inline or block:** inline by default, so it can sit in a sentence. `block` makes a panel on `color-surface-default` with a subtle border (not sunken: accents reach 7:1 on default, only 4.5:1 on sunken, see issue #72); it scrolls sideways if the formula is wider than the page.
- **Type and colour:** `code-md` in `color-text-default`, or in the accent of a coloured term. Both pass 7:1 on page, default and raised surfaces. Don't put a coloured term on a sunken or overlay surface, where accents only reach 4.5:1.
- **Not built yet:** other maths (fractions, roots, sums). For those, use MathML in your page.
- **In Astro:** No directive needed.
