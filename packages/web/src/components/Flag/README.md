# Flag

Flag is a small country flag for a language control. Spec: CNT-09, [docs/specs/flag.md](https://github.com/polinom-io/px-ds/blob/main/docs/specs/flag.md).

```jsx
import { Flag } from '@polinom-io/px-ds-react';

<Flag country="CL" /> ES
<Flag country="GB" /> EN
```

- **The consumer provides** the `country` (`CL` or `GB`) and the visible language code or name beside it. A flag names a country, not a language, so never use it alone.
- **Size:** `size` is the height in pixels (default 16); the width is 1.5 times the height.
- **Accessibility:** decorative (`aria-hidden`) by default. Set `label` only when no visible text names it.
- **Colours:** the flag's colours are artwork, the same in every theme. The 1 px edge is `color-border-control`.
- **Licence:** the artwork is from country-flag-icons (MIT); see `THIRD_PARTY_NOTICES.md` in the package.
- **In Astro:** No directive needed.
