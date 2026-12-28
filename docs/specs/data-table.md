---
id: DSP-02
name: Data table
variant: Basic
status: current
flutter: [PxDsTable]
web: [Table]
added-in-flutter: unreleased
added-in-web: v0.1.0
updated-in: unreleased
---
# Data table, Basic  (`DSP-02`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

Rows of data that a person compares by column. The table is static: it shows, it does not sort or select.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | In build | `Table` | Text is 14 pt and header text 12 pt, and it has no row headers: see Open. |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsTable` | |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Let a person compare several facts across entries of the same kind.

### When to use / When not to use
1. Use it when the entries share the same facts and the person compares them by column.
2. Don't use it for a list where one entry is opened at a time. Use List row (DSP-03).
3. Don't use it to lay out a form or a page.
4. Don't put actions in cells. Sorting, selection and expandable rows are other variants.

### Anatomy
1. **Caption:** names the table. Always present and visible.
2. **Header row:** one header per column.
3. **Rows:** one per entry.
4. **Row header** (optional): the first cell of each row names the entry.
5. **Frame:** a thin border around the table and a line between rows.

### Sizes
1. The table takes at least the width it is given. A column is as wide as its content needs.
2. A column of long text wraps at 240 dp and does not grow wider.
3. Cells have `space-3` above and below and `space-4` at the sides.

### States
| State | Look | Announced as |
|---|---|---|
| Default | caption, header row on the sunken surface, rows | caption, then each cell with its column header |
| Wider than its space | scrolls sideways inside its frame, with a scrollbar that stays visible | the same |
| Focus (only when it scrolls) | 2 px focus ring on the frame | the caption |
| Empty | the consumer shows an Empty state (FBK-08) instead of the table | |

### Behavior
1. **Scrolling:** only the table scrolls sideways, never the page.
2. **Keyboard:** a table that scrolls is one Tab stop, and the Left and Right arrows scroll it. A table that fits is not a Tab stop.
3. **Long text** wraps. Nothing is cut or shrunk.
4. **Order:** the table keeps the order it is given.
5. **Reduced motion:** keyboard scrolling jumps.

### Content guidelines
1. The caption says what the rows are: "Pain records, last 7 days".
2. Headers are short and name the unit: "Highest (0 to 10)".
3. A cell with nothing to show says so in words, never only a dash.
4. Values arrive formatted for the person's locale.

### Accessibility
1. **Roles:** the caption names the table; column headers and row headers are marked as headers.
2. **Reading order:** row by row. Each cell is read with its column header, and with its row header when there is one.
3. **Contrast:** text 7:1; focus ring and scrollbar 3:1 in all four themes.
4. **Text size:** at least 16 pt.
5. **200% text:** columns grow and the table scrolls. Checked with long Spanish (Chile) labels.

### Tokens used
| Property | Token |
|---|---|
| Caption | `title-sm`, `color-text-default` |
| Column header | `title-sm`, `color-text-default` on `color-surface-sunken` |
| Row header | `title-sm`, `color-text-default` |
| Cell | `body-md`, `color-text-default` |
| Lines and frame | `border-width-hairline`, `color-border-subtle`, `radius-lg` |
| Focus ring | `color-focus-ring`, `border-width-focus` |

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Caption | `caption` | `caption` (`String`) | — | — | required | |
| Columns | `columns` | `columns` (`List<PxDsTableColumn>`) | — | — | required | Label, and `numeric` to align its cells to the end. |
| Rows | `rows` | `rows` (`List<List<String>>`) | — | — | required | One text per column. |
| Row headers | — | `rowHeaders` (`bool`) | — | — | false | The first cell of each row is its header. |

### Related components
1. DSP-03 List row: entries opened one at a time.
2. FBK-08 Empty state: when there are no rows.
3. FBK-05 Skeleton: while rows load (#124).

### Open
1. The web table: 16 pt text and row headers, in its own change.
2. Cells that are not plain text, such as a tag or a badge (#123).
3. A header row that stays in place while a long table scrolls down.
4. Loading. It waits for Skeleton (#124).

### Changelog
| Version | Date | Change |
|---|---|---|
| unreleased | 2026-12-28 | Approved by the owner and built in Flutter. |
| draft | 2026-12-28 | First version: the Basic table, with the Flutter proposal (#126). |
