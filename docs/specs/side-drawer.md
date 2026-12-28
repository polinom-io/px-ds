---
id: OVL-02
name: Side drawer
variant: Side drawer
status: current
flutter: [showPxDsDrawer, PxDsDrawer]
web: null
added-in-flutter: unreleased
added-in-web: null
updated-in: unreleased
---
# Side drawer  (`OVL-02`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

A modal panel that slides in from the reading start, for an app's menu.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | — | — | No web consumer yet. |
| Mobile (Flutter / Dart) — Phase 1 | In build | `showPxDsDrawer`, `PxDsDrawer` | |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Hold the places and settings that do not fit in the top bar, without leaving the current screen.

### When to use / When not to use
1. Use it for a menu opened from the [app top bar](app-bar.md).
2. Don't use it for two to five main places of a phone app: use NAV-07 Bottom navigation.
3. Don't use it for a decision: use OVL-01 Dialog.

### Anatomy
1. **Scrim:** `color-scrim` over the screen.
2. **Panel:** full height, at the reading start; at most 320 dp wide and always leaving 56 dp of scrim.
3. **Header:** a title and a close button.
4. **Body:** given by the consumer.
5. **Footer** (optional): at the bottom of the panel, for settings and the version ([App menu](app-menu.md)). Body and footer scroll together when they do not fit.

### Behavior
1. Closes with the close button, a tap on the scrim, Esc and the system back gesture, and returns what it was closed with.
2. Slides in with `motion-duration-slow` and `motion-easing-enter`, out with `motion-easing-exit`.
3. Reduced motion: it fades and does not move.
4. No swipe from the screen edge to open it: it would compete with the system back gesture.

### Content guidelines
1. The title and every item are translated by the consumer.

### Accessibility
1. A modal route named by its title: focus moves in, stays in and returns to the menu button; the screen behind is hidden from screen readers.
2. The close button is at least 48 dp and has a label.
3. At 200% text the body scrolls and nothing is clipped.

### Tokens used
| Property | Token |
|---|---|
| Panel | `color-surface-overlay`, `color-border-subtle`, `shadow-4` |
| Scrim | `color-scrim` |
| Title | `title-md`, `color-text-default` |
| Padding | `space-4` |

### API (code)
| Prop | Flutter | Default | Description |
|---|---|---|---|
| Title | `title` (`String`) | required | Names the panel. |
| Body | `child` (`Widget`) | required | The menu. |
| Footer | `footer` (`Widget?`) | null | At the bottom of the panel. |

### Related components
1. NAV-02 Side navigation: a rail for wide windows.

### Changelog
| Version | Date | Change |
|---|---|---|
| unreleased | 2026-12-28 | Built on Flutter. |
| unreleased | 2026-12-28 | A footer slot (#333). |
| draft | 2026-12-28 | First draft, approved by the owner. |
