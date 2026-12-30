---
id: DSP-12
name: Calendar
variant: Single day
status: current
flutter: [PxDsCalendar]
web: null
added-in-flutter: v1.10.0
added-in-web: null
updated-in: unreleased
---
# Calendar  (`DSP-12`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

One month of days in a grid, to see and choose a single day. It is a public part, and the date and time picker (INP-09, #115) is its first user. A day can also carry a short value, such as the highest number recorded that day.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | Won't do | — | No web consumer (§2.1). |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsCalendar` | |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Let a person find a day by its weekday and week, and choose it.

### When to use / When not to use
1. Use it when the weekday or a nearby date helps the choice, such as "last Tuesday".
2. Don't use it for a date far away that the person knows by heart, such as a birth date. A text field is faster.
3. Don't use it for a range of days. Range selection is not built.

### Anatomy
1. **Header:** the month and year in the middle, with Previous month and Next month buttons on each side.
2. **Weekday row:** seven short names of one or two letters.
3. **Days:** five or six weeks of seven cells. Days of the neighbouring months are left empty.
4. **Today mark:** a 1 px outline around the number.
5. **Selected mark:** a filled cell with a 2 px outline outside the fill, separated by a gap.
6. **Value** (optional): short text under the day number, up to four characters ("7", "4.5", "6.25"), bold on a filled block as wide as the cell. A day without a value shows nothing there; "0" is a value.
   1. **Date and value must not look alike:** with values, the day numbers are muted and the value is what stands out. The difference is shape (the block) and weight, not colour alone.
7. **Value mark** (optional): a dot that replaces the values when they do not fit (see Behavior).
8. **Value line** (optional): the selected day's value in full under the grid, shown only while marks replace the values.

### Sizes
1. A day cell is at least 48 by 48 dp, so the grid needs 336 dp. Wider space is shared equally between the seven columns, up to 56 dp each.
2. The 336 dp are for the grid, not the page. On a page with 16 dp margins, a 360 dp phone leaves only 328 dp, so the consumer gives the calendar margins of `space-3` (12 dp) or less. Columns never shrink below 48 dp: in less than 336 dp the grid scrolls sideways, a fallback and not a supported layout.
3. The header buttons are 48 by 48 dp.
4. With values, every row has room for one value, so rows are the same height whether or not their days have one. The value line keeps its space while marks are shown, even when the selected day has no value.

### States
| State | Look | Announced as |
|---|---|---|
| Default | number | "Tuesday, 22 December 2026" |
| Today | 1 px outline, bold number | date, then "today" |
| Selected | fill, 2 px outline, bold number | date, with the selected state, which the platform says in its own words |
| Focus | 2 px focus ring outside the cell's marks | |
| Not available | faded, ignores touch and Enter; no value | date, then "not available" |
| With a value | muted number, then the value on its block | the consumer's words for that day, then the state as above |

### Behavior
1. **Selecting:** a tap, Enter or Space on a day calls the change handler. The calendar keeps no value of its own.
2. **Limits:** days before `first` or after `last` are not available. The month button that would lead only to such days is disabled.
3. **Changing month:** the buttons and Page Up and Page Down. There is no swipe, because it conflicts with the screen reader and with scrolling.
4. **Opening month:** the month of the selected day, or of today when nothing is selected, moved inside the limits.
5. **Today** comes from the consumer when it works in another UTC offset. By default it is the phone's date.
6. **Dates, not times:** only year, month and day are compared, so a change of clocks never moves a day.
7. **Reduced motion:** the month changes at once, with or without the setting. Nothing animates.
8. **Values:** the consumer gives each day's value as text that is already formatted, or null for no value. Days without a value can be selected.
9. **Values that do not fit:** at large text sizes a value can be wider than its column (from about 120% text in 48 dp columns). When four digits do not fit, every value becomes a value mark and the value line appears under the grid. This depends on the text size, not on the values of the month, so the grid does not move when values load. Text is never cut or shrunk.
10. **Loading:** values may arrive after the month changes. The consumer passes null until then and the grid does not move. There is no spinner.
11. **A month without values** keeps its grid, because it is also how a person moves between months. A message for it belongs to the consumer, below the calendar.
12. **What a selection opens** is the consumer's decision, such as a new screen on a compact window or a detail beside the calendar on a wider one.
13. **Height:** the grid always keeps the height of six weeks, so nothing below it jumps when the month changes. The consumer can turn this off where an empty week looks like a gap and the header stays in place.

### Content guidelines
1. Month names, weekday names, full dates and the first day of the week come from the platform's localizations for the current locale. The consumer does not write them by hand.
2. The consumer supplies and translates the other words: "today", "not available", "Previous month", "Next month".
3. The first day of the week can be set when the product needs one that differs from the locale. In Chile it is Monday.

### Accessibility
1. **Role:** each available day is a button named by its full date, with a selected state. Its words follow the date (see States). With values, the consumer supplies the whole name of the day (`dayLabel`), such as "Tuesday, 22 December 2026, 3 entries, highest 6.25", and px-ds adds the state words.
2. **Header:** the month and year is a heading and a live region, so a change of month is announced.
3. **Weekday row:** hidden from screen readers, because each day already says its weekday.
4. **Not-available days** stay readable by the screen reader, so the person learns why a day cannot be chosen.
5. **Keyboard:** the grid is one Tab stop, on the selected day, or today, or the first available day.

| Key | Moves |
|---|---|
| Left, Right | one day (mirrored in right-to-left layouts) |
| Up, Down | one week |
| Home, End | first and last day of the week |
| Page Up, Page Down | previous and next month, same day or the month's last |
| Enter, Space | selects |

6. **Moving focus does not select.** Arrow keys cross into the next month and stop at the limits.
7. **No colour alone:** today and selected differ from other days, and from each other, by outline, fill and weight.
8. **Contrast:** numbers 7:1; fill, outlines and focus ring 3:1 in all four themes.
9. **200% text:** the header wraps between its buttons and rows grow in height. Two-digit numbers and weekday names of two letters fit a 48 dp column (40 and 35 dp wide). Values change to marks, and the value line shows the selected one with its date.
10. **The value mark is not the only signal:** every day keeps its full spoken name, and the value line gives the value as text.

### Tokens used
| Property | Token |
|---|---|
| Month and year | `title-sm`, `color-text-default` |
| Weekday names | `body-md`, `color-text-muted` |
| Day number | `body-md`, `color-text-default`; `color-text-muted` when the calendar has values |
| Today outline | `color-border-control`, `border-width-hairline` |
| Selected | `color-action-primary-bg` for fill and outline, `color-action-primary-fg` for the number, `border-width-thick` |
| Focus ring | `color-focus-ring`, `border-width-focus` |
| Not available | `opacity-disabled` |
| Value and value line | `body-md`, `color-text-default`, the value bold |
| Value block | `color-surface-sunken`; `color-surface-default` on the selected fill; `radius-sm` |
| Value mark | `space-2` (8 dp) dot in the value's colour |
| Cell shape | `radius-md` |

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Value | — | `selected` (`DateTime?`) | — | — | required | Null means no day is chosen. |
| Change | — | `onChanged` (`ValueChanged<DateTime>?`) | — | — | required | Null makes it read-only. |
| Limits | — | `first`, `last` (`DateTime?`) | — | — | null | Both are included. |
| Today | — | `today` (`DateTime?`) | — | — | the phone's date | |
| Month | — | `initialMonth` (`DateTime?`) | — | — | see Behavior | |
| Day value | — | `dayValue` (`String? Function(DateTime)?`) | — | — | null | Formatted text of up to four characters; null means no value. |
| Day name | — | `dayLabel` (`String Function(DateTime)?`) | — | — | the full date | Required with `dayValue`. |
| Month change | — | `onMonthChanged` (`ValueChanged<DateTime>?`) | — | — | null | |
| First weekday | — | `firstDayOfWeek` (`int?`) | — | — | the locale's | `DateTime.monday` to `DateTime.sunday`. |
| Words | — | `strings` (`PxDsCalendarStrings`) | — | — | required | |
| Same height | — | `fixedHeight` (`bool`) | — | — | true | False gives each month only its own weeks. |
| Focus on opening | — | `autofocus` (`bool`) | — | — | false | Puts the focus on the grid's Tab stop when the calendar appears. |

### Related components
1. INP-09 Date picker: composes it, with a time part (#115).
2. ACT-02 Icon button: the month buttons.
3. FBK-06 Badge: not used here. The value is plain text, because a badge's padding does not fit a 48 dp column.

### Open
1. An optional level for each value, shown by shape and colour beside the number. It waits for a consumer's design.
2. Range selection. No consumer needs it.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-24 | First version: single day, limits, a value per day, keyboard and screen reader (#122). |
| draft | 2026-12-24 | New `autofocus` and `fixedHeight`, for the date and time picker (#115). |
| unreleased | 2026-12-27 | Values sit on their own block and day numbers turn muted, so the two do not read alike. |
| unreleased | 2026-12-30 | The month title is a live region only after the month changes, so it is not announced on opening (#358). |
