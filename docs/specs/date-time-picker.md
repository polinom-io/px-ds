---
id: INP-09
name: Date and time picker
variant: With time
status: current
flutter: [showPxDsDateTimePicker, PxDsDateTimePicker]
web: null
added-in-flutter: v1.10.0
added-in-web: null
updated-in: v1.10.0
---
# Date and time picker  (`INP-09`, variant With time)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

A dialog to choose one day and one time together, such as when an entry happened. It is built on the calendar (DSP-12), can refuse moments after a limit, and keeps the UTC offset it is given.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | Won't do | — | Date and time pickers are deferred on Web (§2.1). |
| Mobile (Flutter / Dart) — Phase 1 | In build | `showPxDsDateTimePicker`, `PxDsDateTimePicker` | |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Let a person set or correct the date and time of something that already has one, without typing a date format.

### When to use / When not to use
1. Use it when both the day and the time matter and the moment is recent.
2. Don't use it for a date without a time, or for a time alone. Neither variant is built.
3. Don't use it for a date far away that the person knows by heart, such as a birth date.

### Anatomy
1. **Header:** the title, as a heading, and a close button.
2. **Calendar:** `PxDsCalendar`, without values.
3. **Time part:** an hour field and a minute field with a colon between them. Each field has its visible label above it, a "later" button and an "earlier" button.
4. **Day period** (12-hour clock only): two options, AM and PM, of which one is always chosen.
5. **Summary:** the chosen date and time in full, such as "Tuesday, December 22, 2026, 14:30".
6. **Offset** (when needed): the UTC offset, after the time in the summary, such as "UTC−03:00".
7. **Adjustment message** (when needed): why the time changed by itself (see Behavior).
8. **Footer:** Cancel, then Done. It stays visible while the content scrolls.

### Sizes
1. **Compact** (window under 600 dp): the dialog fills the screen, inside the safe areas, with the time part under the calendar. The side margins of the calendar are `space-3` (12 dp), so its 336 dp fit a 360 dp phone. The calendar shows only the weeks of the month, so there is no empty week above the time part, which moves by a week when the number of weeks changes.
2. **Medium and expanded** (600 dp or more): a panel of up to 560 dp, with the time part beside the calendar. The calendar keeps the height of six weeks, so the centred panel, and its month buttons, stay still.
3. The time part goes under the calendar on any window where the two do not fit side by side, which happens at large text.
4. Fields, buttons and day-period options are at least 48 by 48 dp.
5. When the content is taller than the window, for example on a phone in landscape or with the keyboard open, it scrolls between the header and the footer.

### States
| State | Look | Announced as |
|---|---|---|
| Day states | as in the calendar | as in the calendar; a day after the limit adds the consumer's words, such as "not available, in the future" |
| Field, default | 1 px edge | "Hour, 14" |
| Field, focus | 2 px focus ring | |
| Step button, not available | faded, ignores touch | disabled |
| Day period, chosen | fill, 2 px outline, bold text | selected state |
| Day period, not available | faded, ignores touch | disabled |
| Time adjusted | the message with an information icon | the message, politely |

There is no error state, because a time that is not allowed is never kept.

### Behavior
1. **Opening:** it shows the initial date and time, on the month of that day.
2. **Nothing is chosen until Done.** Done returns the moment. Cancel, the close button, Escape, the system back gesture and a tap outside the panel return nothing.
3. **Limit:** `latest` is included, to the minute. Days after it are not available. Without a limit, any day can be chosen.
4. **Today** is the current day in the given offset, not in the phone's.
5. **Step buttons:** "later" and "earlier" move the time by one hour or one minute. They stop at 00:00 and 23:59 and never change the day. A button whose result would be after the limit is not available.
6. **Typing:** the hour and minute fields accept two digits and open the number keyboard. A digit that would make an impossible time, such as the second 7 in "77", is not accepted. An empty field returns to its last value when focus leaves it.
7. **A time after the limit** can still come about: by typing, or by choosing the limit's day while a later time is set. The time then moves to the limit and the adjustment message says so. It never changes in silence: if the message is out of view, the content scrolls to it.
8. **Typed times are checked when focus leaves the field and on Done.** If Done finds an empty field or has to adjust the time, the dialog stays open, so the person sees the result before accepting it.
9. **12-hour or 24-hour clock:** the phone's setting, unless the consumer sets one. A language that always writes 24 hours, such as Spanish, keeps them by default. On a 12-hour clock the step buttons cross noon and the day period follows.
10. **Offset:** the date and time on screen are always those of the given offset, and choosing another day never changes the offset. It is shown when it differs from the phone's offset at the chosen moment.
11. **Clock changes:** with a fixed offset, no time is skipped or repeated. The consumer decides which offset a new entry gets.
12. **Seconds:** Done returns a whole minute. If the person changed nothing, it returns the initial moment exactly as it was given.
13. **Rotating or resizing** keeps the chosen date, time and month.
14. **Reduced motion:** the dialog opens and closes without movement. Nothing inside it animates.

### Content guidelines
1. The title says what the date is for: "When did it start?", "Date and time of the entry".
2. The consumer supplies and translates: the title, "Done", "Cancel", the names of the four step buttons ("One hour later", "One minute earlier"), the adjustment message, the spoken form of the offset and the calendar's words.
3. The adjustment message says what happened and what the time is now: "That time is in the future. Changed to 10:15, the current time."
4. The labels "Hour" and "Minute", the day-period names, the summary's date and the close button's name come from the platform's localizations.
5. The summary writes the month as a word, so day and month cannot be confused. A screen that shows the result as numbers in Spanish (Chile) uses DD-MM-YYYY.

### Accessibility
1. **Role:** a dialog named by its title. The page behind is hidden from screen readers.
2. **Focus** starts on the chosen day. When the dialog closes, it returns to the control that opened it.
3. **Reading and Tab order:** header, calendar, hour, minute, day period, summary, Cancel, Done. In each field: the field, "later", "earlier".
4. **Summary and message** are live regions, so a new day or time is announced once, not on every digit typed. The summary is not announced on opening.
5. **The offset** is read in words the platform can say, "UTC minus 3 hours", supplied by the consumer.

| Key | Where | Does |
|---|---|---|
| Arrows, Home, End, Page Up, Page Down | calendar | as in the calendar |
| Enter, Space | calendar | selects the focused day; it does not close the dialog |
| Up, Down | hour or minute field | one later, one earlier |
| Enter | hour or minute field | checks the typed value; it does not close the dialog |
| Escape | anywhere | cancels |

6. **No colour alone:** the chosen day period differs by outline, fill and weight; the message has an icon and words.
7. **Contrast:** text 7:1; edges, outlines and focus rings 3:1 in all four themes.
8. **200% text:** the time part goes under the calendar, labels and the summary wrap, the footer buttons stack, and nothing is cut.

### Tokens used
| Property | Token |
|---|---|
| Panel | as Modal / Dialog (OVL-01): `color-surface-overlay`, `color-border-subtle`, `radius-xl`, `shadow-4`, `color-scrim`; no edge, radius or shadow when it fills the screen |
| Title | `title-md`, `color-text-default` |
| Field label | as Field: `FieldLabel` |
| Hour, minute and colon | `title-md`, `color-text-default` |
| Field | `color-surface-default`, `color-border-control`, `border-width-hairline`, `radius-md` |
| Focus ring | `color-focus-ring`, `border-width-focus` |
| Chosen day period | `color-action-primary-bg` for fill and outline, `color-action-primary-fg` for the text, `border-width-thick` |
| Not available | `opacity-disabled` |
| Summary | `body-md`, `color-text-default` |
| Adjustment message | `body-md`, `color-text-default`, with the information icon |
| Gaps | `space-3` at the sides on compact, `space-6` on wider windows and between calendar and time |

### API (code)
`showPxDsDateTimePicker` opens the dialog and returns a `Future<DateTime?>`: the chosen moment in UTC, or null when cancelled. It replaces the `onDone` and `onCancel` callbacks of the first proposal. `PxDsDateTimePicker` is the dialog's content with the same props, as `PxDsDialog` is to `showPxDsDialog`.

| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Title | — | `title` (`String`) | — | — | required | |
| Initial moment | — | `initial` (`DateTime`) | — | — | required | An instant, in UTC or local time. After `latest`, it opens at `latest` with the message. |
| Limit | — | `latest` (`DateTime?`) | — | — | null | An instant. Pass the current time to refuse the future. |
| Offset | — | `utcOffset` (`Duration`) | — | — | required | The offset to show and keep. |
| Clock | — | `use24HourFormat` (`bool?`) | — | — | the phone's setting | |
| First weekday | — | `firstDayOfWeek` (`int?`) | — | — | the locale's | Passed to the calendar. |
| Words | — | `strings` (`PxDsDateTimePickerStrings`) | — | — | required | Includes the calendar's words. |

### Related components
1. DSP-12 Calendar: composed here.
2. OVL-01 Modal / Dialog: same panel, focus and dismissal. The full-screen layout is internal to this component; it does not add a public variant to the dialog.
3. INP-10 Time picker: the time part is internal and does not cover it.
4. ACT-01 Button and ACT-02 Icon button: footer and step buttons.

### Open
1. A field that shows the chosen date and time and opens the picker. For now the consumer uses its own control.
2. An earliest limit. No consumer needs it.
3. Date only, and a range of dates. No consumer needs them.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-24 | First version: one day and time, a latest limit, a fixed UTC offset (#115). |
