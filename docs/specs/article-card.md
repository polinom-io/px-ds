---
id: DSP-01
name: Article card
variant: Article
status: current
flutter: [PxDsArticleCard]
web: [ArticleCard]
added-in-flutter: unreleased
added-in-web: unreleased
updated-in: unreleased
---
# Article card  (`DSP-01`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md). This spec covers only the Article variant of Card (DSP-01). The rest of Card is referenced by its catalog row and the README in packages/web (spec 5.12).

**Owner:** core team (spec, web and Flutter build)

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | Built | `ArticleCard` | One link, on the title; its hit area covers the whole card. Server-rendered, no client JavaScript. |
| Mobile (Flutter / Dart) — Phase 1 | Built | `PxDsArticleCard` | One tap target for the whole card. The image is always decorative: the card is one button, read from its text. |
| iOS native (SwiftUI) — Phase 2 | — | | |
| Android native (Compose) — Phase 2 | — | | |

### Purpose
A preview of a piece of content that opens it: a blog post on a website, a health article or a news item in an app.

### When to use / When not to use
1. Use in a list or grid of articles, posts or news items.
2. Don't use for static content with no destination: use Card.
3. Don't use for a row in a settings or data list: use List row (DSP-03).

### Anatomy
1. **Container:** the whole card reacts to a click or tap.
2. **Meta line (optional):** the date, and an optional category or reading time.
3. **Title:** a heading.
4. **Excerpt (optional):** one to three lines of summary.
5. **Image (optional):** above the text, at a fixed aspect ratio (16:9).
6. **Tone (optional):** an accent on the top edge, as in Card. Decoration only.

### States
Default · Hover (web) · Pressed (Flutter) · Focus. No disabled state: an article with nowhere to go is not shown.

### Behavior
1. The whole card opens the article. There are no other links or buttons inside it.
2. Hover and press strengthen the border; nothing moves, so reduced motion needs no change.
3. Long titles wrap; the excerpt stops at three lines with an ellipsis.
4. The date and the meta share one row above the title, with a middle dot between them. When they don't fit, the row wraps between items, never inside one.
5. In a list the cards stack with `space-5` between them; the consumer lays out grids.

### Content guidelines
1. Title: the article's own title, sentence case.
2. Date: written in the reader's language and format (DD-MM-YYYY or "25 dic 2026" in Spanish, Chile). The consumer formats it.
3. Excerpt: one or two sentences, no ending "…" of your own.

### Accessibility
1. Web: the `a` is inside the heading (`h2` by default, set with `as`) and holds only the title, so the link's name is the title. A pseudo-element of the link covers the card, which makes all of it clickable. The date, in a `time` element with a machine-readable value, and the excerpt stay outside the link and are read as normal text.
2. Flutter: one semantics node with the button role; the label reads title, then date, then meta, then excerpt, leaving out what the card does not show.
3. Focus: the ring surrounds the whole card, not only the title (`color-focus-ring`).
4. Text passes 7:1 on the card's surface; the excerpt uses `color-text-muted`, which passes too.
5. The image is decorative. On the web the consumer writes `alt=""`, or alternative text when the image says something the text does not.
6. Flutter: no text is drawn under 16 pt, so the meta line uses `text-body-md`.

### Tokens used
| Property | Token |
|---|---|
| Surface, border, radius | `color-surface-default`, `color-border-subtle`, `radius-lg` |
| Border on hover and press | `color-border-strong` |
| Padding | `space-6`; `space-2` between the meta line, the title and the excerpt |
| Meta line | web `text-body-sm`, Flutter `text-body-md`; `color-text-muted` |
| Title | `text-heading-sm`, `color-text-default` |
| Excerpt | `text-body-md`, `color-text-muted` |
| Focus | `color-focus-ring` |

### API (code)
| Prop | Web (React) | Flutter | Default | Description |
|---|---|---|---|---|
| Title | `title: string` | `title: String` | — | Required. |
| Destination | `href: string` | `onTap: VoidCallback` | — | Required. |
| Date | `date?: { iso: string; label: string }` | `dateLabel: String?` | — | Optional. The consumer formats the label. `iso` is `YYYY-MM-DD` and goes to `datetime` as it is: a `Date` object could move the day with the time zone. |
| Excerpt | `excerpt?: string` | `excerpt: String?` | — | Up to three lines. |
| Meta | `meta?: string` | `meta: String?` | — | Category or reading time, after the date. |
| Image | `image?: ReactNode` | `image: Widget?` | — | Shown at 16:9. |
| Tone | `tone?: Tone` | `tone: PxDsTone?` | none | Top-edge accent. |
| Heading level | `as?: 'h2' \| 'h3'` | — | `h2` | Web only. |

### Related components
1. Card (DSP-01) for static content.
2. List row (DSP-03) for dense lists.

### Changelog
| Version | Date | Change |
|---|---|---|
| unreleased | 2026-12-26 | Built on the web and in Flutter. In Flutter the image is always decorative. |
| unreleased | 2026-12-26 | Approved by the owner. The Flutter label includes the meta. |
| unreleased | 2026-12-25 | Draft from the landing's blog index (px-ds#97). |
