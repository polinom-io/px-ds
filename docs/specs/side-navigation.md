---
id: NAV-02
name: Side navigation
variant: Rail
status: current
flutter: [PxDsSideNavigation, PxDsDestination]
web: null
added-in-flutter: v1.5.0
added-in-web: null
updated-in: unreleased
---
# Side navigation  (`NAV-02`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

A vertical rail of two to five destinations for medium and expanded windows. This spec covers the rail the first Flutter consumer needs. The Collapsed and Overlay variants in the catalog row are not built; the bar for compact windows is [NAV-07 Bottom navigation](bottom-navigation.md).

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | — | — | No web consumer yet. |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsSideNavigation` | Rail only. |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Move between the main areas of an app on a window wide enough to keep them in view all the time.
2. One destination is always selected, so a person always knows where they are.

### When to use / When not to use
1. Use it for two to five top-level destinations of an app, on medium and expanded windows.
2. Don't use it on compact windows. The consumer shows NAV-07 Bottom navigation there, with the same list of destinations.
3. Don't use it to switch views of one page (use Tabs, NAV-03), for one or more than five destinations, or for actions that are not places (use buttons).

### Anatomy
1. **Rail:** a column 80 dp wide at default text size, with no background of its own: it takes the screen's or the drawer panel's, and only the selected entry is filled. It widens to fit its widest label at large text, so a label never clips.
2. **Destination:** one item per place, at least 48 dp tall and the full width of the rail. It holds an icon above a label.
3. **Icon:** 24 dp, decorative. The label always carries the meaning, so there are no icon-only items.
4. **Label:** visible text in `body-md`, always shown, on one line. Keep labels short; a longer label widens the rail.
5. **Selected:** the item is filled with `color-action-primary-bg`, its label and icon in `color-action-primary-fg`, with a bar 4 dp wide at the reading-start edge of the selected item in the same colour. The label is bold and the icon is the filled one when the consumer gives it.

### Behavior
1. **States:** default, hover, selected, focus (2 px ring around the item) and pressed. The selected destination is the one `selectedIndex` names.
2. **Selecting:** a tap, Enter or Space on a destination calls `onSelected` with its index. The widget does not keep the selection itself: the consumer updates `selectedIndex`.
3. **Keys:** one Tab stop for the whole rail, at the selected item (roving focus). Up and Down move focus to the previous and next item and wrap round; Home and End go to the first and last. Moving focus does not select. Enter or Space selects.
4. **After selecting:** if the consumer passes `contentFocusNode`, focus moves to it, so a keyboard or screen reader user lands on the heading of the new content. Without it the consumer manages focus.
5. **Right to left:** the selected mark sits at the reading start, which is the right edge, and the rail sits there as the consumer lays it out. Up and Down keep their meaning.
6. **Compact windows:** the widget does not look at the window width; it draws the rail wherever it is placed. The consumer decides to show it on medium and expanded windows only.
7. **Reduced motion:** the only movement is the press ripple, which is off when the system asks for less motion.
8. **Expanded windows:** the rail keeps the icon over the label. Labels beside icons are a later variant (see Open).
9. **Going back.** A screen opened from a destination that hides the rail has a back control at its top, at the reading start: a chevron pointing back (mirrored in right-to-left) and the word, translated by the consumer (ACT-01 Button, `ghost`, with a leading icon). The icon is decorative; the word names the action. The platform's back gesture does the same.

### Content guidelines
1. A label is one or two words naming a place ("Log", "History", "Settings"), never a verb phrase.
2. Labels are unique within the rail and short, one or two words, because the rail widens to fit the longest one.
3. All text is translated by the consumer, including the name of the rail.

### Accessibility
1. **Role and name:** the rail is a navigation landmark named by `label` ("Main"). Each destination is one node: its label, "selected" when it is, and its place in the list. A screen reader says "Log, selected, 1 of 4".
2. **Keyboard and switch:** one Tab stop; arrows, Home, End, Enter and Space as above. Focus is visible with a 2 px ring in `color-focus-ring`, 3:1 against the rail.
3. **Target size:** each destination is at least 48 dp tall and the full 80 dp wide, above the 44 dp floor and the AAA mobile minimum.
4. **No colour alone:** the selection is marked by the bar, the bold label and the filled icon, never only by colour.
5. **Contrast:** label text 7:1 on the rail; the selected bar and the focus ring 3:1; in all four themes.
6. **200% text:** the rail widens to fit the longest label; nothing is clipped and the targets keep their size.
7. **Text size:** labels are `body-md` (16 pt), the floor for text; `label-md` is 14 pt and is not used.

### Tokens used
| Property | Token |
|---|---|
| Rail background | None |
| Label | `body-md`, `color-text-default` when selected (bold), `color-text-muted` otherwise |
| Icon | `size-icon-lg` (24 dp), `color-text-default` (default: `color-text-muted`) |
| Selected fill | `color-action-primary-bg`, with `color-action-primary-fg` on it |
| Selected bar | `color-action-primary-fg`, 4 dp (`space-1`) wide |
| Item height | `size-control-lg` (48 dp) minimum |
| Hover | `color-text-default` at `opacity-state-hover` |
| Focus ring | `color-focus-ring`, `border-width-focus` |
| Gaps | `space-1`, `space-2` |
| Corners | `radius-md` |

**Contrast:** the label and the muted icon are text-on-surface pairs on the surface behind it; the selected fill is the primary action fill on that surface (3:1); the focus ring is the existing focus rule. Each pair is in `tokens/contrast-pairs.json`; the build checks them in the four themes.

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Name | — | `label` (`String`) | — | — | required | Name of the rail for screen readers, e.g. "Main". |
| Destinations | — | `destinations` (`List<PxDsDestination>`) | — | — | required | Two to five. The destination is shared with [Bottom navigation](bottom-navigation.md), which lists its fields. |
| Selected | — | `selectedIndex` (`int`) | — | — | required | The consumer owns it. |
| Selection | — | `onSelected` (`ValueChanged<int>`) | — | — | required | Called on tap, Enter or Space. |
| Focus target | — | `contentFocusNode` (`FocusNode?`) | — | — | null | Gets focus after a selection. |

### Related components
1. [NAV-07 Bottom navigation](bottom-navigation.md): the bar for compact windows.
2. NAV-03 Tabs: switches views of one page, not places.
3. NAV-09 Skip link: lets a keyboard user jump past the rail.

### Open
1. The expanded variant with labels beside the icons.
2. The Collapsed and Overlay variants from the catalog row.
3. Filled icons for each destination: only `bell`, `check-circle` and `gear` have a filled form today; the generator gets more when a screen needs them.
4. A web version, when a web product needs it.

### Action at the foot
1. `PxDsSideNavigationAction` draws an action that is not a destination, such as Settings, like one; it has its own Tab stop and is not counted in the list ([App menu](app-menu.md)).
2. `selectedIndex` is null while the screen shown is none of the destinations.
3. `extended` gives the full form: each label beside its icon, at least 200 dp wide, in the same style as the compact rail: no border, and a fill only on the selected entry; `side` puts the rail at the end and mirrors it.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-12 | First version, with the Flutter widget `PxDsSideNavigation`. |
| draft | 2026-12-12 | The destination is `PxDsDestination`, shared with Bottom navigation, and can carry a badge. No press ripple under reduced motion. |
| draft | 2026-12-12 | Takes two to five destinations, not three to five (#185). |
| unreleased | 2026-12-27 | A screen opened from a destination goes back with a chevron and a word. |
| unreleased | 2026-12-28 | An action at the foot, and no selected destination (#333). |
| unreleased | 2026-12-28 | The selected item is filled with the primary colour (#333). |
