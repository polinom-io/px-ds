---
id: INP-20
name: Pain scale
status: current
flutter: [PxDsPainScale]
web: null
added-in-flutter: v1.3.0
added-in-web: null
updated-in: unreleased
---
# Pain scale  (`INP-20`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

A 0 to 10 rating selector for how strong something is, such as pain. It has three variants: Numeric, Faces and Visual Analog. Every option announces its number and a word, so the score never depends on a drawing or a colour.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | Won't do | — | No web consumer (§2.1). |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsPainScale` | Visual Analog does not move focus on an error: the slider owns its focus. |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Let a person rate an intensity on one common 0 to 10 scale, in the form they find easiest.
2. One value (0 to 10) comes out of every variant, so ratings stay comparable across variants and over time.

### When to use / When not to use
1. Use it to rate a symptom or a feeling at a moment in time.
2. Don't use it for an exact measurement (use a number input, INP-13), or for fewer than five choices (use radio buttons, INP-06).
3. Pick the variant for the person, not the screen: Faces for people who find numbers hard, Numeric for quick entry, Visual Analog for a finer position.

### Variants
| Variant | Options | Value it returns | Built on |
|---|---|---|---|
| Numeric | 11 buttons, 0 to 10 | integer 0 to 10 | radio group |
| Faces | 6 faces for 0, 2, 4, 6, 8, 10 | even integer 0 to 10 | radio group |
| Visual Analog | a line, "No pain" to "Worst pain" | 0 to 10 with 2 decimals | `PxDsSlider` (INP-08) |

### Anatomy
1. **Label** (optional) above, in `title-sm`.
2. **Options:** the buttons, the faces or the line. Each is at least 48 × 48 dp and never shrinks.
3. **End words** under the first and last option, and a word for the middle (5) in Numeric: "No pain", "Moderate", "Worst pain".
4. **Selected mark:** the chosen option is filled with the number in it (Numeric) or ringed with its number below (Faces), so selection reads without colour.
5. **Helper and error text** under the options; the error has an icon.
6. **Faces artwork:** six faces drawn for the system, from smiling to distressed (10 has squeezed eyes and an open mouth, so it does not read like 8), in one stroke weight, coloured by tokens only. They are not the Wong-Baker FACES, which is a protected set.

### Behavior
1. **States:** default, focus (2 px ring on the option), selected, error, disabled (faded, ignores touch and keys, null change handler).
2. **Selecting:** a tap selects. Arrow keys move and select in one step; Home and End go to 0 and 10; Tab leaves the group. In Visual Analog the slider's own keys and its minus and plus buttons apply.
3. **No value:** nothing is selected until the first choice, and Tab lands on 0. A required field shows the error when it is left empty on submit.
4. **Focus:** it stays on the chosen option. When an error appears, focus moves to the chosen option, or to 0 when none is chosen. Visual Analog keeps its focus where it is.
5. **Compact windows:** Numeric wraps to two rows when 11 targets of 48 dp do not fit (three or four per row at 200% text). Faces stay on one row, and wrap to two at 200% text. Targets never shrink.
6. **Right to left:** the scale runs right to left, so "No pain" stays on the reading start side; the faces do not mirror.
7. **Reduced motion:** the selection changes at once; nothing animates.
8. **Alignment:** Numeric and Faces sit centred in the width given: label, options and messages; the end words span the options, not the whole width.

### Content guidelines
1. Words name intensity, never feelings of the person ("Severe", not "Terrible"). The consumer supplies and translates them.
2. The label says what is rated and when ("How strong is the pain right now?").
3. The error says what to do ("Choose a number from 0 to 10.").
4. The announcement reads "6 of 10, severe": number, scale, word.

### Accessibility
1. **Role:** Numeric and Faces are a radio group with the label as its name; each option is a radio with its announcement as its name. The end words are not stops of their own: Numeric and Faces add them to the group's name after the label and the helper or error ("0: No pain, 5: Moderate, 10: Worst pain"; Faces has no 5), and Visual Analog to the slider's hint. An unanswered line says `noValue`. Visual Analog is the slider's role and value text.
2. **Faces never rely on the drawing:** each face has the number and word as its name; the drawing is excluded from semantics.
3. **No colour carries the score:** selection uses the primary action colour plus a fill, ring or box, and number. The intensity ramp only reinforces the number, word and drawing.
4. **Target size:** 48 × 48 dp options, above the 44 dp floor.
5. **Contrast:** text 7:1; option outlines, the selected fill, the faces and the focus ring 3:1 against the surface, in all four themes.
6. **200% text:** the label, words, helper and error wrap; the options keep their size.
7. **No UX-63 exception:** if a part cannot meet a floor, the part changes.
8. **Colour vision check of the intensity ramp (2026-12-29, #345):** Faces with `intensityColors`, both brands, light and dark, simulated for protanopia, deuteranopia and tritanopia (Machado et al. 2009, severity 1.0) and in grayscale. In every case the steps stay ordered from light to strong. Worst case, Polinom.io and TreatMint: difference between neighbouring steps (CIE76 ΔE) 8.2 and 7.4; contrast of the drawing on a disc 4.08:1 and 3.64:1 (3:1 required). This is a simulation, not a test with people who have colour vision deficiency, and it does not cover the Visual Analog line.

### Tokens used
| Property | Token |
|---|---|
| Option outline | `color-border-control` |
| Selected fill, face ring | `color-action-primary-bg`, with `color-action-primary-fg` for the number |
| Focus ring | `color-focus-ring`, `border-width-focus` |
| Target size | `size-touch-min` (48 dp) |
| Label | `title-sm`, `color-text-default` |
| Words and helper | `body-md`, `color-text-muted` |
| Error | `body-md`, `color-feedback-danger-fg`, with the x-circle icon |
| Disabled | `opacity-disabled` |
| Intensity ramp (Faces, optional) | `color-scale-1` to `color-scale-6` on the discs, `color-scale-fg` for every drawing; `color-scale-control` for the Visual Analog line |
| Gaps | `space-2`, `space-3` |

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Variant | — | `variant` (`PxDsPainScaleVariant`) | — | — | numeric | Numeric, faces, visualAnalog. |
| Value | — | `value` (`double?`) | — | — | required | Null means not set. |
| Change | — | `onChanged` (`ValueChanged<double>?`) | — | — | required | Null disables. |
| Label | — | `label` (`String?`) | — | — | null | |
| Intensity colours | — | `intensityColors` (`bool`) | — | — | false | Faces and Visual Analog. Faces fills each disc with its ramp step; the selected face and number sit in a solid box, with the same space above and below. Visual Analog colours its line with `color-scale-control`. |
| Helper, error | — | `helperText`, `errorText` (`String?`) | — | — | null | |
| Words | — | `strings` (`PxDsPainScaleStrings`) | — | — | required | Words for 0, 5, 10 and each face, the announcement, and `noValue` for an unanswered line (default "No value": translate it). |

### Related components
1. INP-08 Slider: the Visual Analog variant.
2. INP-06 Radio group, INP-16 Form field.
3. INP-19 Body outline: used on the same screens.

### Open
1. The face artwork in the widget is a first drawing in code (circle, eyes, brows, mouth in one stroke weight); the owner reviews it, and it may be replaced by generated artwork like the body outline.
2. Whether Visual Analog should also snap to whole numbers on request.
3. Whether the intensity colours shift the answers: a study is pending (#345; [design](../pain-scale-colour-study.md)). Don't turn `intensityColors` on with patients before it.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-07 | First version; the Flutter widget follows in a separate pull request. |
| draft | 2026-12-07 | The Flutter widget `PxDsPainScale`: the word of a value is the word of the face at or below it (5 reads as 4's word); an unanswered scale's Tab stop is 0. |
| draft | 2026-12-12 | Text is drawn at 16 pt or more: `title-sm` for labels, `body-md` for messages (#171). |
| draft | 2026-12-29 | Numeric and Faces are centred in the width they are given. |
| draft | 2026-12-29 | Optional intensity colours for Faces (#343), with a solid box on the selected one; face 10 has an open mouth. Before use with patients: check with colour vision deficiency filters and study whether the colour shifts the answers. |
| draft | 2026-12-30 | The smile of face 0 is half a circle instead of a parabola. |
| draft | 2026-12-30 | Records the simulated colour vision check of the intensity ramp (#345); the study of the answers is pending. |
| unreleased | 2026-12-31 | Flutter: the end words are read with the group or the line; `noValue` translates the empty value (#366). |
