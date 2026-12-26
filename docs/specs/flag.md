---
id: CNT-09
name: Flag
status: current
flutter: [PxDsFlag, PxDsFlags]
web: [Flag]
added-in-flutter: v1.10.0
added-in-web: v1.10.0
updated-in: v1.10.0
---
# Flag  (`CNT-09`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec and web build), Flutter platform lead (build)

A small country flag that decorates a language control. The visible language code or name beside it carries the meaning.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | In build | `Flag` | |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsFlag`, `PxDsFlags` | |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Help people find the language control and their language at a glance.

### When to use / When not to use
1. Use it beside a language code or name: Chile (`CL`) with ES, United Kingdom (`GB`) with EN.
2. Never use it alone. A flag names a country, not a language, and Spanish and English are spoken in many countries.
3. Don't use it for status, nationality or decoration elsewhere.

### Anatomy
1. **Artwork:** the flag, 3:2, in its own colours.
2. **Edge:** a 1 px neutral line just inside the artwork, so white areas stay visible on light surfaces and dark areas on dark ones.

### Variants
1. `CL` (Chile) and `GB` (United Kingdom). Another flag is added to `assets/flags/` when a consumer needs it.

### Sizes
1. `size` is the height; the width is 1.5 times the height. The default is 16, and 24 is for larger controls.
2. The flag does not grow with the text size. The code or name beside it does.

### Behavior
1. It is not interactive. The control around it takes the tap, the focus and the target size.
2. It never mirrors in right-to-left layouts.
3. Nothing animates.

### Accessibility
1. **Role:** decorative, hidden from screen readers by default. A label makes it an image with that name, only for the case where no visible text names it.
2. **No meaning by picture alone:** the language code or name is always visible beside it.
3. **Contrast:** the edge is at least 3:1 on every surface in all four themes. The flag's own colours are not checked, because it conveys nothing the text does not.

### Tokens used
| Property | Token |
|---|---|
| Edge | `color-border-control`, `border-width-hairline` |
| Artwork | none: the flag's colours are artwork, the same in every theme |

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Flag | `country` (`'CL' \| 'GB'`) | first argument (`PxDsFlags.cl`, `PxDsFlags.gb`) | — | — | required | |
| Height | `size` | `size` | — | — | 16 | |
| Label | `label` | `semanticLabel` | — | — | none (decorative) | Translated by the consumer. |

### Artwork
1. The source files, their origin and their licence are in [`assets/flags/`](../../assets/flags/README.md). `tools/flags.mjs` turns them into the web and Flutter code.

### Related components
1. ACT-07 Toggle button, as the marketing language toggle: a possible host.
2. CNT-02 Icon: single-colour icons that take the text colour.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-23 | First version, with the Chile and United Kingdom flags (#119). |
