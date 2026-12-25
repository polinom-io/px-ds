---
id: MKT-03
name: Contact panel
variant: Contact panel
status: draft
flutter: null
web: null
added-in-flutter: null
added-in-web: null
updated-in: unreleased
---
# Contact panel  (`MKT-03`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md). This spec covers only the contact variant of the CTA section (MKT-03).

**Owner:** core team (spec, web and Flutter build)

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | Spec draft | `ContactPanel` (proposed) | Server-rendered, no client JavaScript. The email is a `mailto:` link. |
| Mobile (Flutter / Dart) — Phase 1 | Spec draft | `PxDsContactPanel` (proposed) | Deviation from §5.10 (web only): asked for apps too. Takes callbacks; the app opens the mail client, so px_ds adds no URL dependency. |
| iOS native (SwiftUI) — Phase 2 | — | | |
| Android native (Compose) — Phase 2 | — | | |

### Purpose
Tells people how to reach a person, and offers one main action, at the end of a page or in an app's help screen.

### When to use / When not to use
1. Use once, near the end of a page, or on a help or about screen in an app.
2. Don't use for a form: use the contact form section (MKT-08).
3. Don't use more than one per page.

### Anatomy
1. **Panel:** a raised surface with a subtle border.
2. **Heading:** a short invitation.
3. **Details:** the email address as a link, and an optional note (hours, response time).
4. **Action:** one primary button, usually writing to the same address or booking a call.

### Behavior
1. Wide screens: heading at the start, details in the middle, action at the end of one row.
2. Narrow screens: heading, details and action stack; the button keeps its natural width, not full width.
3. The email address never truncates; it wraps at `@` or `.` if needed.

### Content guidelines
1. Heading: an invitation in a few words ("Let's talk", "Hablemos").
2. Note: one short line, such as when people can expect an answer.
3. Button: a verb ("Write to us", "Escríbenos").

### Accessibility
1. Web: a `section` with an accessible name from its heading. The email link is a real `a href="mailto:"`, underlined on hover and always focusable.
2. Flutter: the email is a link in the semantics tree (button role) labelled with the address; the action is a PxDsButton.
3. The heading level is set by the consumer (default `h2`).
4. Text passes 7:1 on `color-surface-raised`; the link uses `color-text-link`.

### Tokens used
| Property | Token |
|---|---|
| Panel | `color-surface-raised`, `color-border-subtle`, `radius-xl`, `shadow-3` |
| Padding, gap | `space-12`, `space-8` (`space-6` and `space-4` on narrow screens) |
| Heading | `text-heading-lg`, `color-text-default` |
| Email and note | `text-code-md`; `color-text-link` / `color-text-link-hover`; note `color-text-muted` |
| Action | Button, primary, size `lg` |

### API (code)
| Prop | Web (React) | Flutter | Default | Description |
|---|---|---|---|---|
| Heading | `title: string` | `title: String` | — | Required. |
| Email | `email: string` | `email: String` | — | Required, shown as typed. |
| Email action | — (`mailto:` link) | `onEmailTap: VoidCallback` | — | Flutter: the app opens the mail client. |
| Note | `note?: string` | `note: String?` | — | One line. |
| Action label | `actionLabel: string` | `actionLabel: String` | — | Required. |
| Action | `actionHref: string` | `onAction: VoidCallback` | — | Required. |
| Heading level | `as?: 'h2' \| 'h3'` | — | `h2` | Web only. |

### Related components
1. CTA section (MKT-03) for a call to action without contact details.
2. Contact form section (MKT-08).
3. Button (ACT-01).

### Open
1. The landing caps the heading's width with its own `--layout-measure-cta`; px-ds has no such token. Proposal: no cap, or the same new measure token as Prose.

### Changelog
| Version | Date | Change |
|---|---|---|
| unreleased | 2026-12-25 | Draft from the landing's contact section (px-ds#97). |
