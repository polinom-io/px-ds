---
id: MKT-03
name: Contact panel
variant: Contact panel
status: current
flutter: null
web: [ContactPanel]
added-in-flutter: null
added-in-web: v1.14.0
updated-in: v1.14.0
---
# Contact panel  (`MKT-03`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md). This spec covers only the contact variant of the CTA section (MKT-03).

**Owner:** core team (spec and web build)

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | Built | `ContactPanel` | Server-rendered, no client JavaScript. The email is a `mailto:` link. |
| Mobile (Flutter / Dart) — Phase 1 | — | | Not planned: marketing sections are web only (§5.10). To revisit when an app needs it. |
| iOS native (SwiftUI) — Phase 2 | — | | |
| Android native (Compose) — Phase 2 | — | | |

### Purpose
Tells people how to reach a person, and offers one main action, at the end of a page.

### When to use / When not to use
1. Use once, near the end of a page.
2. Don't use for a form: use the contact form section (MKT-08).
3. Don't use more than one per page.

### Anatomy
1. **Panel:** a raised surface with a subtle border.
2. **Heading:** a short invitation.
3. **Details:** the email address as a link, and an optional note (hours, response time).
4. **Action:** one primary button, usually writing to the same address or booking a call.

### Behavior
1. Wide screens: heading at the start, details in the middle, action at the end of one row. The heading keeps at least 40% of the row; a long note wraps.
2. The heading has no maximum width of its own; its lines are balanced (`text-wrap: balance`), so no short last line is left (§6.2).
3. Narrow screens: heading, details and action stack; the button keeps its natural width, not full width. The change is at `bp-md`, written in `em`, so with larger browser text the panel stacks on wider screens too and the email keeps its room.
4. The email address never truncates; it wraps before `@` or `.` if needed.

### Content guidelines
1. Heading: an invitation in a few words ("Let's talk", "Hablemos").
2. Note: one short line (up to about 100 characters), such as when people can expect an answer.
3. Button: a verb ("Write to us", "Escríbenos").

### Accessibility
1. A `section` with an accessible name from its heading. The email is a real `a href="mailto:"` with the visible focus ring.
2. The email link is always underlined, not only on hover, so it never differs from the note by colour alone (§6.1). Its target is at least 24 px high, and `size-touch-min` on touch screens.
3. The heading level is set by the consumer (default `h2`).
4. Text passes 7:1 on `color-surface-raised`; the link uses `color-text-link`.

### Tokens used
| Property | Token |
|---|---|
| Panel | `color-surface-raised`, `color-border-subtle`, `radius-xl`, `shadow-3` |
| Padding, gap | `space-12`, `space-8` (`space-6` and `space-4` below `bp-md`); `space-1` between the email and the note |
| Heading | `text-heading-lg`, `color-text-default` |
| Email and note | `text-code-md`; `color-text-link` / `color-text-link-hover`; note `color-text-muted` |
| Email focus, target | `color-focus-ring`, `size-touch-min` |
| Action | Button, primary, size `lg` |

### API (code)
| Prop | Web (React) | Default | Description |
|---|---|---|---|
| Heading | `title: string` | — | Required. |
| Email | `email: string` | — | Required, shown as typed; also the `mailto:` target. |
| Note | `note?: string` | — | One line. |
| Action label | `actionLabel: string` | — | Required. |
| Action | `actionHref: string` | — | Required. |
| Heading level | `as?: 'h2' \| 'h3'` | `h2` | Level of the heading. |

### Related components
1. CTA section (MKT-03) for a call to action without contact details.
2. Contact form section (MKT-08).
3. Button (ACT-01).

### Changelog
| Version | Date | Change |
|---|---|---|
| unreleased | 2026-12-28 | The heading keeps at least 40% of the row beside a long note (#310). |
| unreleased | 2026-12-26 | Built on the web. |
| unreleased | 2026-12-26 | Approved by the owner. |
| unreleased | 2026-12-25 | Draft from the landing's contact section (px-ds#97). |
