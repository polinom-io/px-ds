---
id: CNT-01
name: Prose
variant: Prose
status: current
flutter: [PxDsProse]
web: [Prose]
added-in-flutter: unreleased
added-in-web: unreleased
updated-in: unreleased
---
# Prose  (`CNT-01`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md). This spec covers only the long-form variant of Text (CNT-01).

**Owner:** core team (spec, web and Flutter build)

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | Built | `Prose` | Styles HTML the consumer already rendered (Markdown → HTML), and never changes it: wide tables and code need the wrapper of Behavior 5. Server-rendered, no client JavaScript. |
| Mobile (Flutter / Dart) — Phase 1 | Built | `PxDsProse` | Takes a list of typed blocks; no HTML or Markdown parser, so no new dependency. Inline code has a background with no padding or rounded corners. |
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
2. **Headings:** three styles, for levels 2 to 4; deeper levels look like level 4 (Accessibility 1). The page title (level 1) stays outside, in the page header.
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
1. The line length stays within the reading measure on wide screens: about 70 characters a line, and 79 in Compact. It grows with the reader's text size, on the web because it is in `rem`, on Flutter by applying the text scaler to it. On narrow screens the text fills the width.
2. Spacing between elements comes from the element after: a heading gets more space above than below, so it belongs to the text that follows. Right after a heading the space is always the small one, also when another heading follows.
3. Long words, URLs and code wrap or scroll inside their own block; the page never scrolls sideways (320 px, 200% zoom). In Flutter, long lines of code wrap, so no block needs a sideways scroll.
4. The first and last element have no outer margin, so the container sits flush in its parent.
5. Web: a table or code block that can be wider than the text needs a wrapper that scrolls and takes keyboard focus. Styles cannot add it, so the consumer's Markdown step writes it: an element with `tabindex="0"`, `role="region"` and an `aria-label` around each `table` and `pre`. The component's README shows the markup.

### Content guidelines
1. One idea per paragraph. Headings in sentence case, no full stop.
2. Link text says where it goes; never "click here" or a bare URL in running text.
3. Translated text may grow by 40%; nothing truncates.

### Accessibility
1. Heading levels never skip (§6). The consumer chooses the start level; the default is 2. A heading below level 4 keeps its real level for assistive technology, down to 6, and takes the style and spacing of level 4. Past 6 it stays at 6.
2. Links are underlined in running text, not told apart by colour alone (§6.1), and keep the visible focus ring.
3. Text and links pass 7:1 on the surface Prose sits on (page, default or raised). Code blocks use the CodeBlock pairs.
4. Text resizes to 200% without loss; line height stays at the text role's value.
5. Flutter: each block is its own semantics node and headings carry the header flag. Each link inside a block is a node of its own with the link flag (not button) and its text as the label.
6. Flutter: every link takes keyboard focus in reading order, opens with Enter and shows the focus ring. A tap recogniser on a text span gives none of this, so the build must add it.
7. Flutter: no text is drawn under 16 pt, so the quote source, captions and code take the size of `text-body-md`.

### Tokens used
| Property | Token |
|---|---|
| Paragraph (default / compact) | `text-body-lg` / `text-body-md` |
| Headings 2, 3, 4 (5 and 6 as 4) | `text-heading-md`, `text-heading-sm`, `text-title-md` |
| Text | `color-text-default` |
| Quote source, captions | `color-text-muted`; web `text-body-sm`, Flutter `text-body-md` |
| Code, inline and block | `text-code-md` on the web; Flutter draws it at the size of `text-body-md`. Colours as in CodeBlock |
| Links | `color-text-link`, `color-text-link-hover`, `color-focus-ring` |
| Quote rule, divider | `color-border-subtle` |
| Spacing, default | `space-5` between blocks; before a heading of level 2, 3, 4: `space-10`, `space-8`, `space-6`; after a heading: `space-3` |
| Spacing, compact | `space-4` between blocks; before a heading of level 2, 3, 4: `space-8`, `space-6`, `space-5`; after a heading: `space-2` |
| Spacing, both | `space-2` between list items, inside an item and above a quote source or caption |
| Quote | rule `border-width-thick`, `space-4` to the text |
| Reading measure | `layout-measure-text`, 560 px at the default text size |

### API (code)
| Prop | Web (React) | Flutter | Default | Description |
|---|---|---|---|---|
| Content | `children` (rendered HTML or JSX) | `blocks: List<PxDsProseBlock>` | — | The text. Flutter blocks: heading, paragraph, list, quote, code, divider. Paragraphs take spans: text, emphasis, strong, inline code and link. |
| Variant | `variant: 'default' \| 'compact'` | `variant: PxDsProseVariant` | default (`standard` in Flutter, where `default` is a reserved word) | Paragraph size and spacing. |
| Heading start | — (the HTML sets levels) | `headingStart: int` | 2 | Level of a heading of `depth` 0, from 2 to 6. A heading of `depth` 1 is one level below, and so on, up to 6. Skipping a depth fails an assertion. |
| Link tap | — (plain `a` elements) | `onLinkTap: void Function(String target)` | — | The app opens the link; px_ds adds no URL dependency. Required when there is a link. |

### Related components
1. Text (CNT-01) for single lines and short labels.
2. CodeBlock and Table, whose styles Prose reuses on the web.
3. SectionHead for a section's title and lead.

### Open
1. Tables in Flutter: left out of 0.x unless an app needs one.

### Changelog
| Version | Date | Change |
|---|---|---|
| unreleased | 2026-12-26 | Built on the web and in Flutter. The build settled the space inside lists and quotes, the space between two headings, and that code wraps in Flutter. |
| unreleased | 2026-12-26 | Approved by the owner. Headings below level 4 keep their level and take the style of level 4. |
| unreleased | 2026-12-25 | Draft from the landing's blog and legal pages (px-ds#97). |
