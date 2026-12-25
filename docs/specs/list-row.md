---
id: DSP-03
name: List row
variant: Tappable and static row
status: current
flutter: [PxDsListRow]
web: null
added-in-flutter: v1.11.0
added-in-web: null
updated-in: v1.11.0
---
# List row  (`DSP-03`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

One entry of a list, with a title and optional details. The whole row is one button, usually to open that entry. Without an action it is plain text in the same layout.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | Won't do | — | No web consumer (§2.1). |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsListRow` | |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Let a person scan entries of the same kind and open one with a tap anywhere on it.

### When to use / When not to use
1. Use it for entries of the same kind, one under the other, such as a history or a settings menu.
2. Don't use it to pick one or several values. Use Radio, Checkbox or Switch, whose whole row is already the target.
3. Don't put a button, a switch or a link inside it. A row has one action.
4. Don't use it to compare several columns. Use a data table (DSP-02).

### Anatomy
1. **Leading** (optional): a small picture before the text, such as an icon or a flag. Decoration only.
2. **Title:** what the entry is.
3. **Subtitle** (optional): a second text under the title.
4. **Value** (optional): a short text at the end, such as "6.25" or "On".
5. **Caret** (optional): a small arrow at the end that says the row opens something.

### Sizes
1. The row fills the width it is given and is at least 48 dp high. It grows with its text.
2. Inside: `space-4` at the sides, `space-3` above and below, `space-3` between the parts.
3. The leading picture and the caret are centred on the height of the row.

### States
| State | Look | Announced as |
|---|---|---|
| Default | title and value in the main text colour, subtitle muted | "Title, subtitle, value", button |
| Hover, pressed | a state layer over the whole row; subtitle and caret take the main text colour | |
| Focus | 2 px focus ring inside the edge of the row | |
| Disabled | faded, ignores touch and Enter | the same, disabled |
| Static | as default, with no caret | the same text, not a button |

### Behavior
1. **Activating:** a tap anywhere on the row, Enter or Space calls the handler once.
2. **Static or disabled:** a row with no handler is static text, not a disabled button. To show an action that is not available now, the consumer sets it as disabled.
3. **Caret:** shown on rows with a handler. The consumer hides it when the row does something other than opening a screen or a detail.
4. **Long text** wraps. Nothing is cut or shrunk.
5. **Value that does not fit:** when the value needs more than half of the space for text, it goes under the title and subtitle.
6. **Dividers:** the row draws none. The consumer puts a Divider (LAY-05) between rows, for example with `ListView.separated`, so there is no line after the last one.
7. **Reduced motion:** nothing in the row animates.

### Content guidelines
1. The title tells one entry from the next: "Tuesday 22, 14:30" and not "Entry".
2. The subtitle adds one or two facts, not a paragraph.
3. The value is already formatted and says its unit when it is not obvious.

### Accessibility
1. **Role:** one button per row, named by the title, the subtitle and the value, in that order. The caret and the leading picture are not read.
2. **`semanticLabel`** replaces that name when the visible text is not enough, for example when the leading picture adds meaning ("Highest 6.25 of 10").
3. **Keyboard:** each row is a Tab stop, in the order of the list.
4. **Target:** the whole row, so at least 48 dp high.
5. **Focus ring** is drawn inside the row, so a scrolling list does not cut it.
6. **Contrast:** text 7:1; caret and focus ring 3:1 in all four themes, also with the hover and pressed layers.
7. **200% text:** the title and subtitle wrap and the value moves below them.

### Tokens used
| Property | Token |
|---|---|
| Title | `title-sm`, `color-text-default` |
| Subtitle | `body-md`, `color-text-muted`; `color-text-default` on hover and pressed, because muted is below 7:1 there |
| Value | `body-md`, `color-text-default` |
| Caret | `size-icon-md`, in the colour of the subtitle |
| Hover, pressed | `opacity-state-hover`, `opacity-state-pressed` over `color-text-default` |
| Focus ring | `color-focus-ring`, `border-width-focus`, `radius-md` |
| Disabled | `opacity-disabled` |
| Ground | none: the row takes the surface behind it |

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Title | — | `title` (`String`) | — | — | required | |
| Subtitle | — | `subtitle` (`String?`) | — | — | null | |
| Value | — | `value` (`String?`) | — | — | null | |
| Leading | — | `leading` (`Widget?`) | — | — | null | Decoration; not read by screen readers. |
| Action | — | `onTap` (`VoidCallback?`) | — | — | null | Null makes the row static. |
| Enabled | — | `enabled` (`bool`) | — | — | true | Only for a row with `onTap`. |
| Caret | — | `showCaret` (`bool`) | — | — | true | Never shown on a static row. |
| Spoken name | — | `semanticLabel` (`String?`) | — | — | title, subtitle, value | |

### Related components
1. LAY-05 Divider: between rows.
2. DSP-01 Card: for an entry that needs its own frame or richer content.
3. DSP-02 Data table: for entries compared by column.

### Open
1. A selected state, for a list beside its detail on a wide window. It waits for a consumer's design.
2. Any widget at the end, such as a badge. Badge is not built on Flutter (#123).
3. Swipe, long press and reordering. No consumer needs them.
4. A list container that says "list, 5 items" to screen readers.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-24 | First version: tappable, static and disabled row (#229). |
