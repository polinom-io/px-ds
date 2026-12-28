---
id: FBK-09
name: Launch animation
status: draft
flutter: null
web: null
added-in-flutter: null
added-in-web: null
updated-in: unreleased
---
# Launch animation  (`FBK-09`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

The short animation shown when an app opens: its icon over a brand background.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | — | — | No web consumer yet. |
| Mobile (Flutter / Dart) — Phase 1 | — | `PxDsLaunch` (proposed) | |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Join the system's splash screen to the first screen of the app.

### When to use / When not to use
1. Use it once, at a cold start.
2. Don't use it as a loading indicator or to hide slow work: use FBK-03 Spinner or FBK-05 Skeleton.

### Anatomy
1. **Background:** `color-surface-base` behind a circle of `color-action-primary-bg`.
2. **Icon:** given by the app.

### Behavior
1. The circle grows from the centre (`motion-duration-slow`), the icon fades and scales in (`motion-duration-slow`), holds for 400 ms and the layer fades into the app (`motion-duration-medium`): about 1.2 s.
2. The app is built underneath from the start, so the animation delays no loading.
3. A tap, Enter or Esc skips to the app.
4. Off: with `animate: false` the app shows at once. With the system's reduced motion the icon fades in and out, and nothing moves or scales.
5. No flashes and no sound.

### Content guidelines
1. The app's own icon, unchanged. No text to read in that time.

### Accessibility
1. Screen readers hear the app name once; the app behind is hidden until the animation ends, then gets focus.
2. WCAG 2.3.1 (flashes) and 2.3.3 (animation from interactions) are met by items 4 and 5; it ends well before the 5 s of 2.2.2.

### Tokens used
| Property | Token |
|---|---|
| Background | `color-surface-base`, `color-action-primary-bg` |
| Timing | `motion-duration-slow`, `motion-duration-medium`, `motion-easing-enter`, `motion-easing-exit` |

### API (code)
| Prop | Flutter | Default | Description |
|---|---|---|---|
| Icon | `icon` (`Widget`) | required | The app icon. |
| Name | `label` (`String`) | required | Read by screen readers. |
| App | `child` (`Widget`) | required | Shown after. |
| Animate | `animate` (`bool`) | true | An app setting can turn it off. |

### Related components
1. FBK-03 Spinner. FBK-05 Skeleton.

### Open
1. A light bounce needs a new easing token (core team review). This draft has none.
2. The native splash screen is set by each app; its colour should match `color-surface-base`.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-28 | First draft, for the owner's review. |
