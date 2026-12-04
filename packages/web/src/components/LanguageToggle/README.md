# LanguageToggle

LanguageToggle takes a visitor to the same page in the other language. It is a link, not a button. Spec: [docs/specs/theme-and-language-toggles.md](../../../../../docs/specs/theme-and-language-toggles.md).

```jsx
import { LanguageToggle } from '@polinom-io/px-ds-react';

<LanguageToggle href="/en/" lang="en" name="English">EN</LanguageToggle>
```

- **The consumer provides** the address of the other language's page (`href`), its code (`lang`), its name in that language (`name`) and the visible short code (the children).
- **Accessible name:** the visible code first, then the full name: "EN, English". This keeps the name starting with the visible text (WCAG 2.5.3). `lang` and `hreflang` are set to the target, so a screen reader pronounces the text correctly.
- **Two languages only.** For more, use a menu (NAV-08) with each language named in its own language.
- **Flag:** optional (`flag`), decorative and hidden from assistive technology. The default is no flag, because a flag stands for a country, not a language.
- **Each language has its own address**, so links, search and the back button work. Don't switch language by script on one URL.
- **In Astro:** No directive needed.
