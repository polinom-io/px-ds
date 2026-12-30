---
id: PAT-09
name: Pull to refresh
status: current
flutter: [PxDsRefresh]
web: null
added-in-flutter: unreleased
added-in-web: null
updated-in: unreleased
---
# Pull to refresh  (`PAT-09`)

> Pattern spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

Dragging a list down from its top asks for its newest content.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | — | — | The browser has its own. |
| Mobile (Flutter / Dart) — Phase 1 | Built | `PxDsRefresh` | Built on the gesture of Flutter's `RefreshIndicator`, with its own indicator. |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Let a person ask for newer content where they are, without leaving the list.

### When to use / When not to use
1. Use it on a scrolling list or feed whose content can change somewhere else.
2. Don't use it on a form, on content that only the person changes, or to retry a failed load: use the [Empty state](empty-state.md) error variant.

### Anatomy
1. **Indicator:** a spinner that comes down from the top of the list, over `color-surface-overlay`.
2. **Alternative:** a visible "Refresh" button or menu item on the same screen.

### Behavior
1. It starts only with the list at its top. Releasing past the threshold refreshes; releasing before it does nothing.
2. The indicator stays until the refresh ends. A second pull meanwhile does nothing.
3. The content on screen stays while refreshing. A failure keeps it and says so with an [Alert](alert.md), with an action to try again.
4. With the system's reduced motion the indicator appears and leaves without moving.

### Content guidelines
1. The alternative and the announcements are translated by the app. "Refresh", not "Reload data".

### Accessibility
1. A gesture is never the only way (WCAG 2.5.7): the alternative of anatomy item 2 does the same, by keyboard and screen reader too.
2. Screen readers hear when it starts and when it ends.
3. The indicator meets 3:1 against its surface.

### Tokens used
| Property | Token |
|---|---|
| Indicator surface | `color-surface-overlay`, `shadow-2` |
| Indicator | `color-action-primary-bg` |

### API (code)
| Prop | Flutter | Default | Description |
|---|---|---|---|
| Refresh | `onRefresh` (`Future<void> Function()`) | required | Ends when the new content is in. |
| List | `child` (`Widget`) | required | The scrolling list. |
| Name | `label` (`String`) | required | Announced when it starts; names the indicator. |
| End | `doneLabel` (`String`) | required | Announced when `onRefresh` ends without an error. |

The alternative calls `PxDsRefreshState.show()` through a `GlobalKey`. A list too short to scroll needs `AlwaysScrollableScrollPhysics`.

### Related components
1. [Alert](alert.md). [Empty state](empty-state.md). PAT-02 Loading.

### Open
None. Decided on 2026-12-30: Flutter's gesture with a px-ds indicator, so reduced motion can be honoured; the app provides the alternative.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-28 | First draft, for the owner's review. |
| unreleased | 2026-12-30 | Approved by the owner and built in Flutter; `doneLabel` added for the end announcement. |
