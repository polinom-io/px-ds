---
id: FBK-08
name: Empty state
status: current
flutter: [PxDsEmptyState]
web: [EmptyState]
added-in-flutter: unreleased
added-in-web: unreleased
updated-in: unreleased
---
# Empty state  (`FBK-08`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md). It also covers the 404 page of PAT-03 (empty and error states).

**Owner:** core team (spec, web and Flutter build)

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | Built | `EmptyState` | A website's 404 page is this component with the not-found variant, as the page's main content. |
| Mobile (Flutter / Dart) — Phase 1 | Built | `PxDsEmptyState` | For unknown routes, empty search results, deleted items and first use. |
| iOS native (SwiftUI) — Phase 2 | — | | |
| Android native (Compose) — Phase 2 | — | | |

### Purpose
Explains why there is nothing to show and what the person can do next, instead of leaving a blank area.

### When to use / When not to use
1. Use when a page, list or search has no content to show: not found, no results, first use, no permission, or it failed to load.
2. Don't use for an error that the person can fix in a form: use the field's error text.
3. Don't use for a temporary failure that will retry by itself: use Alert or Toast.

### Anatomy
1. **Icon (optional):** a decorative icon from the icon set. Illustrations (CNT-05) can replace it later.
2. **Title:** what happened, in a few words.
3. **Text (optional):** one or two sentences on why, or what to try.
4. **Action (optional):** one primary button; an optional secondary link.

### Variants
| Variant | Purpose | Example |
|---|---|---|
| **Not found** | A page, route or item that doesn't exist | 404 page, deleted item |
| **No results** | A search or filter matched nothing | "No articles match" |
| **First use** | A list that is empty until the person adds something | "No appointments yet" |
| **No permission** | The person can't see this | "You don't have access" |
| **Error** | The content failed to load, or the server failed (500) | "We couldn't load your appointments", with a "Try again" button |

The variant sets the default icon only; the text is always the consumer's. Default icons: `magnifying-glass` for Not found and No results, `info` for First use, `eye-slash` for No permission and `warning-circle` for Error.

### Sizes
| Size | Use | Title |
|---|---|---|
| **Page** | Fills the main area (404, an empty screen) | `text-heading-lg` |
| **Inline** | Inside a list, card or panel | `text-title-md` |

### Behavior
1. Centred in its area, text centred, with the reading measure (`layout-measure-text`) as its maximum width.
2. **Error** always has an action: try again, or a way out when trying again can't help.
3. Page size: `space-24` above and below on the web; centred vertically in Flutter, where it scrolls when it does not fit. No padding at the sides: the page or screen gives it.
4. Nothing animates.

### Content guidelines
1. Title: plain and calm ("Page not found", "No results"). No blame, no jokes in errors.
2. Text: say what to do next.
3. Action: a verb that names the destination ("Go to the home page").
4. The web 404 page can't know the visitor's language on a static host: the consumer chooses the default.

### Accessibility
1. Web: the title is an `h1` at page size and an `h2` inline; the consumer can change it with `as`.
2. The icon is decorative (`aria-hidden`); the title carries the meaning, so the state never depends on the icon or colour.
3. Flutter: the title has the header flag. When the state replaces content on the same screen (a search, a failed load), it is announced once as a live region: the title only, because it carries the meaning. On by default; a screen that opens with the state turns it off with `announce`, because the screen is read anyway.
4. Web: when the state replaces content without a page load, it must be announced too (WCAG 4.1.3). A live region works only if it was in the page before its text changed, so the consumer renders the state inside a `role="status"` element that is always there. The README shows it.
5. Text passes 7:1 on the surface it sits on; the text line uses `color-text-muted`.

### Tokens used
| Property | Token |
|---|---|
| Icon | `size-icon-lg`, `color-text-muted` |
| Title (page / inline) | `text-heading-lg` / `text-title-md`, `color-text-default` |
| Text | `text-body-md`, `color-text-muted` |
| Gaps | `space-4` (icon to title, title to text), `space-8` (text to action), `space-4` (between the actions) |
| Page padding (web) | `space-24` block |
| Maximum width | `layout-measure-text` |

### API (code)
| Prop | Web (React) | Flutter | Default | Description |
|---|---|---|---|---|
| Variant | `variant: 'not-found' \| 'no-results' \| 'first-use' \| 'no-permission' \| 'error'` | `variant: PxDsEmptyStateVariant` | — | Required. Sets the default icon. |
| Size | `size: 'page' \| 'inline'` | `size: PxDsEmptyStateSize` | `inline` | |
| Title | `title: string` | `title: String` | — | Required. |
| Text | `text?: string` | `text: String?` | — | |
| Heading level | `as?: 'h1' \| 'h2' \| 'h3'` | — | `h1` page, `h2` inline | Web only. |
| Action | `action?: ReactNode` (a Button) | `action: Widget?` (a PxDsButton) | — | Expected with `error`; in Flutter an error with no action fails an assertion. |
| Secondary action | `secondaryAction?: ReactNode` (a link) | `secondaryAction: Widget?` (a ghost PxDsButton) | — | After the main action. |
| Icon | `icon?: ReactNode` | `icon: Widget?` | from variant | Replaces the variant's icon. |
| Show icon | `showIcon?: boolean` | `showIcon: bool` | `true` | `false` hides the icon. Separate from `icon`, because in Flutter `null` already means "from variant". |
| Announce | — (a `role="status"` element of the consumer) | `announce: bool` | `true` | Flutter only. Screen readers say the title when the state appears. |

### Related components
1. Alert (FBK-01) for messages above content.
2. Illustration (CNT-05), a later replacement for the icon.
3. Pattern PAT-03 (empty and error states).

### Changelog
| Version | Date | Change |
|---|---|---|
| unreleased | 2026-12-26 | Built on the web and in Flutter. Added `announce` in Flutter. |
| unreleased | 2026-12-26 | Approved by the owner. |
| unreleased | 2026-12-25 | Draft from the landing's 404 page (px-ds#97). |
