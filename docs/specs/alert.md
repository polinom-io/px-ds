---
id: FBK-01
name: Alert
status: current
flutter: [PxDsAlert]
web: [Alert]
added-in-flutter: v0.2.2
added-in-web: v0.1.0
updated-in: v1.9.1
---
# Alert  (`FBK-01`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

An inline message about the state of something, with an optional action. This spec covers the inline alert; the page-level banner and the dismissible state in the catalog row are not built.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | In build | `Alert` | No action yet. |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsAlert` | Inline, with one action. |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Say that something happened or needs attention, next to the thing it is about.
2. Offer the one step that resolves it, such as trying again.

### When to use / When not to use
1. Use it for a status that stays until it is no longer true.
2. Don't use it for a short confirmation that goes away by itself (use a toast), or for a decision that must be made before going on (use a dialog, OVL-01).
3. Don't offer more than one action. Two choices belong in a dialog.

### Anatomy
1. **Icon:** one per tone, in the tone's colour.
2. **Title:** what happened; defaults to the tone's name.
3. **Body** (optional): what to do next.
4. **Action** (optional): a secondary button under the text, at the reading start.

### Behavior
1. **Tones:** info, success, warning, danger.
2. **Announcing:** warning and danger are a live region, announced when they appear. Info and success are read in order.
3. **Action:** the consumer's callback runs on tap, Enter or Space. The alert does not remove itself or show a loading state; the consumer updates it.
4. **Reduced motion:** nothing animates, so there is nothing to reduce. A consumer that animates the alert in uses a fade only, and none under reduced motion.

### Content guidelines
1. The title says what happened in plain words; the body says what to do.
2. The action is a verb in sentence case ("Try again"), never "OK".
3. All text is translated by the consumer, including the tone's name (`toneLabel`).

### Accessibility
1. **Role:** the title and body form one node; the action is its own button node right after it.
2. **Keyboard and switch:** the action is one Tab stop with a visible 2 px ring.
3. **Target size:** the action is at least 48 by 48 dp.
4. **No colour alone:** every tone has its own icon and a title.
5. **Contrast:** text 7:1; the button edge and focus ring 3:1 on each alert fill, in all four themes.
6. **200% text:** title, body and action label wrap.
7. **Tone for screen readers:** the message node starts with the tone's name (`toneLabel`), then the title and body: "Error, Entry not saved, …". Without a title the tone's name is the title and is said once. The icon stays decorative (#200).

### Tokens used
| Property | Token |
|---|---|
| Fill | `color-feedback-{tone}-bg`, `radius-md`, `space-4` padding |
| Icon and title | `color-feedback-{tone}-fg`; `title-sm` |
| Body | `body-md`, `color-text-default` |
| Action | Button, secondary, `space-3` above |

**Contrast:** `tokens/contrast-pairs.json` checks the text on each alert fill at 7:1, and the button edge (`color-border-control`) and `color-focus-ring` on each fill at 3:1.

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Tone | `tone` | `tone` (`PxDsAlertTone`) | — | — | info | |
| Tone name | — | `toneLabel` (`String?`) | — | — | Info, Success, Warning, Error | Said first by screen readers; the title when `title` is null. Translated by the consumer. |
| Title | `title` | `title` (`String?`) | — | — | tone's name | |
| Body | `children` | `body` (`String?`) | — | — | null | |
| Action label | — | `actionLabel` (`String?`) | — | — | null | Given together with the callback. |
| Action | — | `onAction` (`VoidCallback?`) | — | — | null | |

### Related components
1. ACT-01 Button: the action.
2. OVL-01 Dialog: for decisions that block.
3. INP-16 Form field: for an error about one field.

### Open
1. The action on the web.
2. Page-level banner and dismissible state.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-12 | First version of the spec, with the action on `PxDsAlert` (#172). |
| draft | 2026-12-23 | Screen readers hear the tone's name before the title; new `toneLabel` (#200). |
