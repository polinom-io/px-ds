# ThemeToggle

ThemeToggle lets a visitor override light or dark mode. With no choice the page follows the system setting. Spec: [docs/specs/theme-and-language-toggles.md](../../../../../docs/specs/theme-and-language-toggles.md).

```astro
---
import { ThemeToggle, themeInitScript } from '@polinom-io/px-ds-react';
---
<html lang="en" data-theme="px">
  <head>
    <script is:inline set:html={themeInitScript} />
  </head>
  <body>
    <SiteHeader client:load brand={…} actions={<ThemeToggle client:load label="Dark mode" />} />
  </body>
</html>
```

- **Put `themeInitScript` in `<head>`**, inline and before the page paints. It reads the stored choice and sets `data-mode` on `<html>`, so a visitor who chose dark mode never sees a light flash. If it is missing the toggle still works, but the page flashes.
- **One tap, two states:** a press sets the opposite of the mode now shown, stores it under `px-mode` ("light" or "dark") and sets `data-mode`. The choice stays on the device and is never sent anywhere. Other tabs follow it.
- **Label:** `label` is the accessible name and stays the same ("Dark mode", Spanish "Modo oscuro"). The pressed state is `aria-pressed`. The icon shows what a press will switch to: a sun while the page is dark, a moon while it is light.
- **Storage key:** `storageKey` defaults to `px-mode`. If you change it, the script must use the same key.
- **Hydration:** hydrate with `client:load`. The server renders an empty box the size of the button, and the button appears once the script has run.
- **Without React in the browser:** see below.
- **Not built yet:** a third "follow the system" state, and a hash for strict Content-Security-Policy sites (spec, Open).
- **In Astro:** needs a directive (`client:load`), or `hydrate={false}` with the script.

## Without React in the browser

Set `hydrate={false}`, use no `client:*` directive, and inline `themeToggleScript` after the button. The page then downloads no React for it.

```astro
---
import { ThemeToggle, themeInitScript, themeToggleScript } from '@polinom-io/px-ds-react';
---
<head>
  <script is:inline set:html={themeInitScript} />
</head>
<body>
  <ThemeToggle hydrate={false} label="Dark mode" />
  <script is:inline set:html={themeToggleScript} />
</body>
```

The button is in the server HTML but hidden until the script runs, so it needs this component's stylesheet. One script works every such button on the page, and buttons with the same `storageKey` stay in step.
