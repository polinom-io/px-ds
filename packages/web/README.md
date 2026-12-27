# @polinom-io/px-ds-react

React components and design tokens of the Polinom.io Design System, for the web. Built to be used from Astro: every component renders on the server, and each one can be its own island.

> **Status: published on GitHub Packages; components in build.** No component is `Stable` yet. See each component's README for what is not built yet.

## Install

The package is published to GitHub Packages. Add the registry for the scope to your project's `.npmrc`:

```ini
@polinom-io:registry=https://npm.pkg.github.com
```

GitHub Packages needs a token to install, even for public packages. Put it in your own `~/.npmrc`, not the project's (pnpm 12 ignores credentials in a project `.npmrc`):

```ini
//npm.pkg.github.com/:_authToken=${NPM_TOKEN}
```

The simplest token is your GitHub CLI login. Give it the `read:packages` scope once, then export it in the shell you install from:

```sh
gh auth refresh -s read:packages
export NPM_TOKEN="$(gh auth token)"
```

This keeps the token out of the file and follows your `gh` login. The `polinom-io` organisation does not accept classic personal access tokens: one fails with 403, so don't create one for this. CI uses `GITHUB_TOKEN` with `packages: read`.

Then `pnpm add @polinom-io/px-ds-react` (React 18.3 or 19 is a peer dependency).

## Use in Astro

Load the tokens and styles once, in the layout, and set the brand on `<html>`:

```astro
---
// src/layouts/Base.astro
import '@polinom-io/px-ds-react/tokens.css';
import '@polinom-io/px-ds-react/styles.css';
---
<html lang="en" data-theme="px">
  <body><slot /></body>
</html>
```

`data-theme` is `px` (Polinom.io) or `treatmint`. Leave `data-mode` off to follow the visitor's system setting; set `data-mode="light"` or `"dark"` only for a choice the visitor made. For one section in another theme or mode, set both `data-theme` and `data-mode` on that element.

Components with no behaviour need no client JavaScript. Interactive ones say which directive they expect:

```astro
---
import { Card, Tabs } from '@polinom-io/px-ds-react';
---
<Card tone="secondary" title="Strategy">The highest-degree term.</Card>
<Tabs client:visible label="Engagement" tabs={[{ label: 'Overview', content: 'What we do' }, { label: 'Process', content: 'How we work' }]} />
```

Props passed from an `.astro` file must be serializable (strings, numbers, arrays, plain objects). Callbacks such as `onClick` or `onClose` only work inside a React component that is itself an island.

To load only some styles, import `tokens.css`, then `@polinom-io/px-ds-react/<Name>.css` per component instead of `styles.css`. Base styles (focus ring, icon button, reduced motion) are in `styles.css` only.

## Fonts

`tokens.css` declares the fonts with `font-display: swap`: text shows at once in a fallback font and switches when the web font arrives. Browsers download only the faces a page uses, so most pages load just Atkinson Hyperlegible Next regular (about 48 KB).

1. **No layout shift:** the font stacks include "Atkinson Hyperlegible Next Fallback", a local Arial scaled with `size-adjust` and `ascent-`, `descent-` and `line-gap-override`, so the swap keeps text size and line positions. The values are computed by `tools/font-fallback.mjs` from capsize metrics, and the token build fails if the font files stop matching them. Hack needs no fallback: Menlo, next in the monospace stack, has nearly the same metrics. A second fallback, "Atkinson Hyperlegible Next Fallback Roboto", does the same with Roboto for Android and Linux, which have no Arial. The fallback faces have no weight or style descriptors, so bold and italic are synthesized from the regular fallback during the brief swap period.
2. **Preload the regular face** in the page head, so the browser fetches it with the HTML instead of after the CSS. In Astro (Vite), import the file URL and preload that URL; it is the same file `tokens.css` points to:

```astro
---
// src/layouts/Base.astro
import atkinson from '@polinom-io/px-ds-react/fonts/AtkinsonHyperlegibleNext-Var.woff2?url';
---
<head>
  <link rel="preload" href={atkinson} as="font" type="font/woff2" crossorigin />
</head>
```

Keep `crossorigin`: fonts are fetched in CORS mode, and without it the browser downloads the file twice. Preload only the regular face; preloading faces a page doesn't use wastes bandwidth.

## Logos

The Polinom.io logo files (SVG and PNG) ship in the package, unchanged, under `@polinom-io/px-ds-react/logos/`. Pin the package version and copy the file you need into your site or app:

```astro
---
import logo from '@polinom-io/px-ds-react/logos/px/px-logo-horizontal-light.svg?url';
---
<img src={logo} alt="Polinom.io" />
```

1. **Which file:** the `-light` suffix means for light backgrounds. The table is in [`assets/logos/README.md`](https://github.com/polinom-io/px-ds/blob/main/assets/logos/README.md).
2. **Trademark, not MIT:** the logos are trademarks of Polinom.io SpA and are not covered by this package's MIT licence. Do not use them to suggest endorsement or affiliation without permission. `logos/NOTICE.txt` says the same.
3. **Do not edit them:** never recolour, redraw or strip the metadata. Each SVG carries a C2PA manifest in `<metadata>`, so do not run an SVG optimiser over them.
4. **Without a bundler:** each release also serves them at `https://assets.polinom.io/vX.Y.Z/logos/`.

## Components

| Component | Spec | In Astro |
| --- | --- | --- |
| [Alert](src/components/Alert/README.md) | FBK-01 | No directive |
| [Avatar](src/components/Avatar/README.md) | DSP-04 | No directive |
| [Badge](src/components/Badge/README.md) | FBK-06 | No directive |
| [Button](src/components/Button/README.md) | ACT-01 | No directive; with `onClick`, inside a React island |
| [Card](src/components/Card/README.md) | DSP-01 | No directive |
| [Checkbox](src/components/Checkbox/README.md) | INP-05 | No directive |
| [CurveDivider](src/components/CurveDivider/README.md) | Polinom.io brand element | No directive |
| [CodeBlock](src/components/CodeBlock/README.md) | DSP-13 | No directive; with `copy`, `client:visible` |
| [Field](src/components/Field/README.md) | INP-16 (INP-01/02/03/14/15) | No directive |
| [Flag](src/components/Flag/README.md) | CNT-09 | No directive |
| [Formula](src/components/Formula/README.md) | Polinom.io brand element | No directive |
| [Modal](src/components/Modal/README.md) | OVL-01 | Inside a React island, `client:load` |
| [Progress](src/components/Progress/README.md) | FBK-04 | No directive |
| [Stat](src/components/Stat/README.md) | DSP-09 | No directive |
| [Steps](src/components/Steps/README.md) | Content list; not NAV-06 | No directive |
| [Switch](src/components/Switch/README.md) | INP-07 | No directive; with `onChange`, inside a React island |
| [Table](src/components/Table/README.md) | DSP-02 (basic) | No directive |
| [Tabs](src/components/Tabs/README.md) | NAV-03 | `client:visible` |

Imports work from the package root (`import { Card } from '@polinom-io/px-ds-react'`) or per component (`'@polinom-io/px-ds-react/Card'`).

## Develop

```sh
pnpm install
pnpm --filter @polinom-io/px-ds-react typecheck
pnpm --filter @polinom-io/px-ds-react test     # server render, hydration, axe-core, HTML validity, behaviour, stylesheet checks
pnpm --filter @polinom-io/px-ds-react build    # dist/: ESM + types, styles, tokens.css, fonts
```

`src/tokens/tokens.css` is generated by `node tools/build.mjs` at the repo root; never edit it by hand. Components use tokens only: no raw colours, no theme-specific values, no React context (each island is its own React root), no browser APIs during render, and ids from `useId`, and no regular expressions: props are the consumer's input, and a regex over them can backtrack for seconds on hostile text (CodeQL flagged this in #110). Use `indexOf` and `startsWith`; a regex that is really needed says why with `// px-allow-regex: <reason>` on the line above. The tests fail if any of those break.
