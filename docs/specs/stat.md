---
id: DSP-09
name: Stat
status: current
flutter: [PxDsStat]
web: [Stat]
updated-in: unreleased
---
# Stat  (`DSP-09`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

One figure with its label, such as "5.42" over "Average, 0 to 10". A screen reader hears it as one phrase.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | In build | `Stat` | Unchanged by this spec. |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsStat` | See "Where Flutter differs". |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Let a person read one summary figure at a glance, from further away than body text.

### When to use / When not to use
1. Use it for a count, an average or a highest value that sums up other data.
2. Don't use it for one entry of a list. Use List row (DSP-03), which has a place for a value.
3. Don't use it to compare many figures by column. Use a data table (DSP-02).
4. Don't use it as a button. It has no action.

### Anatomy
1. **Figure:** the value, large.
2. **Label:** what the figure is, under it. The figure comes first so that figures side by side line up when one label wraps.

### Where Flutter differs
| Property | Web | Flutter | Why |
|---|---|---|---|
| Figure size | `display-md` (48) | `heading-lg` (36) | Two tiles fit side by side on a phone. |
| Figure colour | `color-text-link` | `color-text-default` | In an app, the link colour suggests that the figure can be tapped. |
| Label size | `body-sm` (14) | `body-md` (16) | Content text is at least 16 pt on Flutter. |
| Screen reader | figure, then label | "label: figure", in one stop | A consumer needs one phrase. |

### Sizes
1. It takes the width it is given and the height of its content.
2. `space-1` between the figure and the label.
3. It has no padding, background or border. The consumer puts it in a Card (DSP-01) or directly on a surface.

### States
1. **Default** is the only state. It does not react to touch, hover or focus.
2. **Loading** waits for Skeleton (FBK-05, #124).

### Behavior
1. **Figure that does not fit:** when the figure is wider than the space on one line, it uses `heading-sm` (22). If it still does not fit, a figure with spaces, such as "No entries", wraps. One without spaces, or with no-break spaces only, shrinks to the width, because a number split over two lines ("10.0" and "0") reads as another number. It is never cut.
2. **Long label** wraps. It is never cut or shrunk.
3. **Several stats:** the consumer arranges them. With large text, put them in one column, so that all the figures keep the same size and none has to shrink.
4. **Change of value:** nothing animates and nothing is announced.
5. **Inside `IntrinsicHeight` or `IntrinsicWidth`** (Flutter) it does not work, because it measures the space it is given.

### Content guidelines
1. The consumer formats the figure for the reader's language: "5.42" in English, "5,42" in Spanish (Chile).
2. The label says what is measured and its scale or unit: "Average, 0 to 10", and not "Average". Keep a range or a number with its unit together with no-break spaces, in the label and in the figure (spec §6.2).
3. When there is no data, say so in words, such as "No entries". Don't show 0, which is a real value, or a dash alone, which screen readers may skip.
4. Use real figures only, never an invented track record.

### Accessibility
1. **One phrase:** the label, a colon and the figure, for example "Average, 0 to 10: 5.42". It has no role: not a button and not a heading.
2. **`semanticLabel`** replaces the whole phrase when the visible text does not read well aloud.
3. **Keyboard:** it is not a Tab stop.
4. **Contrast:** figure and label at 7:1 in all four themes.
5. **200% text:** see Behavior 1 to 3.
6. **No meaning by colour:** the figure never changes colour for a good or a bad value.

### Tokens used
| Property | Token |
|---|---|
| Figure | `heading-lg`, or `heading-sm` when it does not fit; `color-text-default` |
| Label | `body-md`, `color-text-muted` |
| Gap | `space-1` |

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Value | `value` | `value` (`String`) | — | — | required | Already formatted. |
| Label | `label` | `label` (`String`) | — | — | required | |
| Spoken phrase | — | `semanticLabel` (`String?`) | — | — | "label: value" | |

### Related components
1. DSP-01 Card: gives the stat its own frame.
2. DSP-03 List row: a value that belongs to one entry.
3. DSP-02 Data table: figures compared by column.

### Open
1. Trend and sparkline, which are out of scope of #125.
2. The loading state, after Skeleton (#124).
3. A group that arranges several stats, with fewer columns when a word or a figure does not fit (#243).

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-24 | First file for this component. It describes the web part as built and adds the Flutter part (#125). |
