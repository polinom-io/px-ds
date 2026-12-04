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
- **Not built yet:** a third "follow the system" state, and a hash for strict Content-Security-Policy sites (spec, Open).
- **In Astro:** needs a directive (`client:load`).
