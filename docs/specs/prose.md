---
id: CNT-01
name: Prose
variant: Prose
status: draft
flutter: null
web: null
added-in-flutter: null
added-in-web: null
updated-in: unreleased
---
# Prose  (`CNT-01`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md). This spec covers only the long-form variant of Text (CNT-01).

**Owner:** core team (spec, web and Flutter build)

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | Spec draft | `Prose` (proposed) | Styles HTML the consumer already rendered (Markdown → HTML). Server-rendered, no client JavaScript. |
| Mobile (Flutter / Dart) — Phase 1 | Spec draft | `PxDsProse` (proposed) | Takes a list of typed blocks; no HTML or Markdown parser, so no new dependency. |
| iOS native (SwiftUI) — Phase 2 | — | | |
| Android native (Compose) — Phase 2 | — | | |

### Purpose
Long text people read top to bottom, such as a blog post, a privacy policy or terms of use, set from the text roles so every product reads the same.

### When to use / When not to use
1. Use for articles, legal pages, release notes and help pages: several paragraphs with headings.
2. Don't use for a section's lead or a card's body: use SectionHead or Card.
3. Don't use for user-written rich text in a form: that is a rich text editor, not in the catalog.

### Anatomy
1. **Container:** limits the line length to the reading measure.
2. **Headings:** levels 2 to 4. The page title (level 1) stays outside, in the page header.
3. **Paragraphs.**
4. **Lists:** ordered and unordered, nested once.
5. **Links:** inside paragraphs and list items.
6. **Quote:** a block quote with an optional source line.
7. **Code:** inline code and code blocks (the web reuses CodeBlock's styles).
8. **Table:** the web reuses Table's styles. Not in Flutter in 0.x.
9. **Divider:** a thematic break between parts.

### Variants
| Variant | Purpose | Notes |
|---|---|---|
| **Default** | Articles and help pages | `text-body-lg` paragraphs. |
| **Compact** | Legal pages, long lists of clauses | `text-body-md` paragraphs, tighter spacing. |

### Behavior
1. The line length stays within the reading measure (about 65 characters) on wide screens; on narrow screens the text fills the width.
2. Spacing between elements comes from the element after: a heading gets more space above than below, so it belongs to the text that follows.
3. Long words, URLs and code wrap or scroll inside their own block; the page never scrolls sideways (320 px, 200% zoom).
4. The first and last element have no outer margin, so the container sits flush in its parent.

### Content guidelines
1. One idea per paragraph. Headings in sentence case, no full stop.
2. Link text says where it goes; never "click here" or a bare URL in running text.
3. Translated text may grow by 40%; nothing truncates.

### Accessibility
1. Heading levels never skip (§6). The consumer chooses the start level; the default is 2.
2. Links are underlined in running text, not told apart by colour alone (§6.1), and keep the visible focus ring.
3. Text and links pass 7:1 on the surface Prose sits on (page, default or raised). Code blocks use the CodeBlock pairs.
4. Text resizes to 200% without loss; line height stays at the text role's value.
5. Flutter: each block is its own semantics node, headings carry the header flag, and links are buttons in the semantics tree with their text as the label.

### Tokens used
| Property | Token |
|---|---|
| Paragraph (default / compact) | `text-body-lg` / `text-body-md` |
| Headings 2, 3, 4 | `text-heading-md`, `text-heading-sm`, `text-title-md` |
| Text | `color-text-default` |
| Quote source, captions | `color-text-muted`, `text-body-sm` |
| Links | `color-text-link`, `color-text-link-hover` |
| Quote rule, divider | `color-border-subtle` |
| Spacing | `space-3` (after a heading), `space-5` (between paragraphs), `space-10` (before a level-2 heading) |
| Reading measure | **new token needed**, see Open |

### API (code)
| Prop | Web (React) | Flutter | Default | Description |
|---|---|---|---|---|
| Content | `children` (rendered HTML or JSX) | `blocks: List<PxDsProseBlock>` | — | The text. Flutter blocks: heading, paragraph, list, quote, code, divider. Paragraphs take spans: text, emphasis, strong, inline code and link. |
| Variant | `variant: 'default' \| 'compact'` | `variant: PxDsProseVariant` | default | Paragraph size and spacing. |
| Heading start | — (the HTML sets levels) | `headingStart: int` | 2 | Level of the first heading block. |
| Link tap | — (plain `a` elements) | `onLinkTap: void Function(String target)` | — | The app opens the link; px_ds adds no URL dependency. |

### Related components
1. Text (CNT-01) for single lines and short labels.
2. CodeBlock and Table, whose styles Prose reuses on the web.
3. SectionHead for a section's title and lead.

### Open
1. **Reading measure:** px-ds has no line-length token. The landing uses its own `--layout-measure-text`. Proposal: add `layout-measure-text` (65ch) in a separate tokens PR, with core-team review.
2. Tables in Flutter: left out of 0.x unless an app needs one.

### Changelog
| Version | Date | Change |
|---|---|---|
| unreleased | 2026-12-25 | Draft from the landing's blog and legal pages (px-ds#97). |
