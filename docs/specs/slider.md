# Slider  (`INP-08`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Status:** Design ☐ · Docs ☐     **Owner:** core team (spec), Flutter platform lead (build)     **Version:** draft

A line on which a person picks one value, such as an intensity from 0 to 10. This spec covers the single-value slider the first Flutter consumer needs. The Range variant, marks and the value tooltip in the catalog row are not built.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | — | — | No web consumer yet. |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsSlider` | Single value only. |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Choose a number on a bounded line when the exact figure matters less than where it sits between two ends ("No pain" to "Worst pain").
2. It is the line of the Visual Analog variant of the pain scale (#114).

### When to use / When not to use
1. Use it when the range is bounded and a person can reasonably point at a place on it.
2. Don't use it when an exact value must be typed or read back (use a number input, INP-13), or for fewer than five choices (use radio buttons, INP-06).
3. Don't use it for a value that must be set from a keyboard alone with no other way in; the arrow keys and the buttons cover that, but a long range is slow to step through.

### Anatomy
1. **Label** (optional): visible text above the line, in `title-sm`.
2. **Line:** the track, the filled part from the start to the handle, and the handle. The hit area is 48 dp tall and the full width.
3. **Handle:** 24 dp, drawn inside the hit area. Absent while there is no value.
4. **Step buttons** (optional, on by default): minus before the line and plus after it, 48 × 48 dp each.
5. **End words:** one under each end of the line, such as "No pain" and "Worst pain". They wrap at large text.
6. **Error:** the message with an icon under the end words.

### Behavior
1. **States:** default (the handle at the value, or none when the value is empty), focus (2 px ring around the handle, or around the whole line while there is no value), dragging (the handle follows the finger), disabled (faded, not interactive), error.
2. **Setting a value:** a tap sets the value at that point; a drag follows the finger. Values keep 2 decimals. With `divisions` they snap to the steps.
3. **Announcing:** the value is announced once when a drag or a tap ends, not on every movement.
4. **Keys:** the arrows move by 0.25, or by one division when there are divisions; Page Up and Down by 1; Home and End go to the ends. In right-to-left text Left and Right swap. From no value, the first increase (Right, Up, Page Up) sets the start of the range and the first decrease (Left, Down, Page Down) sets the end, so both ends are one step away.
5. **Step buttons:** they step like the arrow keys and are disabled at the ends. With no value, plus sets the start of the range and minus sets the end.
6. **Disabled:** with no change handler the line and the buttons are faded and ignore touch and keys.
7. **Right to left:** the line runs from right to left, so "no pain" stays on the reading start side.
8. **Reduced motion:** nothing animates, so there is nothing to reduce.

### Content guidelines
1. End words are short and name what each end means ("No pain", "Worst pain"), never numbers alone.
2. The label says what is being rated, as a question or a noun ("How strong is it right now?", "Intensity").
3. The error says what to do ("Choose a value on the line."), with an icon beside it.
4. All text is translated by the consumer, including the button names.

### Accessibility
1. **Role and value:** a slider with the label, the value text from the consumer's formatter ("6.25 of 10"), and the error as its hint. It reports the next and previous values, so screen readers offer adjust gestures; those step like the arrow keys. With no value it says the empty-value text ("No value") and reports the start of the range as the next value and the end as the previous one, so it is still announced as adjustable. A screen reader's activation (double tap) moves focus to the line and leaves the value unchanged.
2. **Keyboard and switch:** the line is one stop in the tab order; the buttons are two more. Focus stays on the handle while it is adjusted.
3. **Target size:** the line is 48 dp tall and the buttons are 48 × 48 dp, above the 44 dp floor and the AAA mobile minimum.
4. **No colour alone:** the value is never only a position or a colour; it is read as text, and the end words are visible text.
5. **Contrast:** the track and the handle are 3:1 against the surface they sit on, the focus ring 3:1, and the text 7:1, in all four themes.
6. **200% text:** the end words and the error wrap; the line and the buttons keep their size.
7. **Name of the buttons:** "Decrease" and "Increase" by default, translated by the consumer.

### Tokens used
| Property | Token |
|---|---|
| Track | `color-border-control`, 4 dp tall, `radius-full` |
| Filled track and handle | `color-action-primary-bg` |
| Handle size | `size-icon-lg` (24 dp) inside `size-control-lg` (48 dp) |
| Focus ring | `color-focus-ring`, `border-width-focus` |
| Label | `title-sm`, `color-text-default` |
| End words | `body-md`, `color-text-muted` |
| Error | `body-md`, `color-feedback-danger-fg`, with the x-circle icon |
| Disabled | `opacity-disabled` |
| Gaps | `space-2`, `space-3` |

**Contrast:** the track, the filled track and the handle are covered by the existing non-text rule for control outlines and the primary action fill on the page, default, sunken and raised surfaces (3:1); the end words and label by the rules for text on every surface (7:1).

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Value | — | `value` (`double?`) | — | — | required | Null means not set: no handle. |
| Change | — | `onChanged` (`ValueChanged<double>?`) | — | — | required | Null disables. |
| Range | — | `min`, `max` (`double`) | — | — | 0, 10 | |
| Steps | — | `divisions` (`int?`) | — | — | null | Null is continuous. |
| End words | — | `minLabel`, `maxLabel` (`String`) | — | — | required | |
| Announcement | — | `semanticFormatter` (`String Function(double)`) | — | — | required | What a screen reader says for a value. |
| Label | — | `label` (`String?`) | — | — | null | Visible label above the line. |
| Error | — | `errorText` (`String?`) | — | — | null | |
| Buttons | — | `showStepButtons` (`bool`) | — | — | true | Minus and plus. |
| Button names | — | `decreaseLabel`, `increaseLabel` (`String`) | — | — | "Decrease", "Increase" | Translate them. |
| Empty value | — | `emptyValueLabel` (`String`) | — | — | "No value" | What a screen reader says while there is no value. Translate it. |

### Related components
1. The pain scale (INP-20, #114): its Visual Analog variant is this slider.
2. INP-16 Form field: the error text and label follow it.
3. INP-13 Number input: for an exact value.
4. INP-06 Radio group: for a few named choices.

### Open
1. Range (two handles), marks and the value tooltip from the catalog row.
2. A web version, when a web product needs it.
3. Whether the buttons should repeat while held; today each press is one step.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-06 | First version, with the Flutter widget `PxDsSlider`. |
| draft | 2026-12-12 | Focus rings the line while there is no value (#170). |
| draft | 2026-12-12 | Text is drawn at 16 pt or more: `title-sm` for labels, `body-md` for messages (#171). |
| draft | 2026-12-12 | From no value, a decrease sets the end of the range; screen readers get an empty value and both next values (#186). |
| draft | 2026-12-13 | The line is one semantics node: focus and the gestures add no unnamed child that screen readers could land on. |
| draft | 2026-12-16 | A screen reader's double tap focuses the line instead of setting the value to the middle (#199). |
