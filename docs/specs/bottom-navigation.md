---
id: NAV-07
name: Bottom navigation
status: current
flutter: [PxDsBottomNavigation, PxDsDestination]
web: null
added-in-flutter: v1.5.0
added-in-web: null
updated-in: unreleased
---
# Bottom navigation  (`NAV-07`)

> Component spec, platform-neutral. References like §2.1 point to the design system specification, [`docs/spec.md`](../spec.md).

**Owner:** core team (spec), Flutter platform lead (build)

A bar of two to five destinations at the bottom of a compact window. It is the small-window form of [NAV-02 Side navigation](side-navigation.md): both take the same destinations.

### Platform status
| Platform | Status | Component name in code | Notes / deviations |
|---|---|---|---|
| Web (React) — Phase 1 | — | — | No web consumer yet. |
| Mobile (Flutter / Dart) — Phase 1 | In build | `PxDsBottomNavigation` | |
| iOS native (SwiftUI) — Phase 2 | — | — | |
| Android native (Compose) — Phase 2 | — | — | |

### Purpose
1. Move between the main areas of an app on a phone-sized window, within reach of a thumb.
2. One destination is always selected, so a person always knows where they are.

### When to use / When not to use
1. Use it for two to five top-level destinations of an app, on compact windows. Two is allowed so an app keeps the same navigation as it grows; with two, each place still has an icon, a label and the selected bar, so it reads as navigation, not as a toggle.
2. Don't use it on medium and expanded windows: use Side navigation there.
3. Don't use it to switch views of one page (use Tabs, NAV-03), for one or more than five destinations, to switch two views of the same content (use a segmented control or Tabs), or for actions that are not places (use buttons).

### Anatomy
1. **Bar:** the full width of the window, on `color-surface-sunken` with a hairline top edge. Its background reaches the bottom of the screen; its content stays above the system area.
2. **Destination:** one item per place, at least 48 dp tall, with an equal share of the width. It holds an icon above a label.
3. **Icon:** 24 dp, decorative. The label always carries the meaning, so there are no icon-only items.
4. **Label:** visible text in `body-md`, always shown, on one line.
5. **Selected:** the item is filled with `color-action-primary-bg`, its label and icon in `color-action-primary-fg`, with a bar 4 dp tall at the top of the selected item in the same colour. The label is bold and the icon is the filled one when the consumer gives it.
6. **Badge (optional):** drawn by the consumer at the top end corner of the icon, with a label that says what it means.

### Behavior
1. **States:** default, hover, selected, focus (2 px ring around the item) and pressed. The selected destination is the one `selectedIndex` names.
2. **Selecting:** a tap, Enter or Space on a destination calls `onSelected` with its index. The widget does not keep the selection itself: the consumer updates `selectedIndex`.
3. **Keys:** one Tab stop for the whole bar, at the selected item (roving focus). Left and Right move focus to the previous and next item and wrap round, mirrored in right-to-left; Home and End go to the first and last. Moving focus does not select.
4. **After selecting:** if the consumer passes `contentFocusNode`, focus moves to it, so a keyboard or screen reader user lands on the heading of the new content. Without it the consumer manages focus.
5. **More than one row:** when a label does not fit its share of the width (large text, narrow window, five destinations), the bar takes more rows, so no word is broken or clipped. At 200% text on a 360 dp window, four destinations make two rows of two. When the rows would take more than a third of the screen's height, the bar is one row that scrolls sideways, with a visible scrollbar; the selected and the focused destination are brought into view.
6. **Window width:** the widget does not decide between bar and rail; the consumer does.
7. **Reduced motion:** the only movement is the press ripple, which is off when the system asks for less motion.
8. **Going back.** A screen opened from a destination that hides the bar has a back control at its top, at the reading start: a chevron pointing back (mirrored in right-to-left) and the word, translated by the consumer (ACT-01 Button, `ghost`, with a leading icon). The icon is decorative; the word names the action. The platform's back gesture does the same.

### Content guidelines
1. A label is one or two words naming a place ("Log", "History", "Settings"), never a verb phrase.
2. Labels are unique within the bar. Keep them short: a long one pushes the bar onto two rows.
3. A badge label is short and says what is new ("2 new"), not only a number.
4. All text is translated by the consumer, including the name of the bar.

### Accessibility
1. **Role and name:** the bar is a navigation landmark named by `label` ("Main"). Each destination is one node: its label and badge label, "selected" when it is, and its place in the list.
2. **Keyboard and switch:** one Tab stop; arrows, Home, End, Enter and Space as above. Focus is visible with a 2 px ring in `color-focus-ring`, 3:1 against the bar.
3. **Target size:** each destination is at least 48 dp tall and its full share of the width.
4. **No colour alone:** the selection is marked by the bar, the bold label and the filled icon, never only by colour.
5. **Contrast:** label text 7:1 on the bar; the selected bar, the top edge and the focus ring 3:1; in all four themes.
6. **200% text:** the bar takes more rows, or scrolls sideways when the rows would not leave room for the page; nothing is clipped and no word is broken.
7. **Text size:** labels are `body-md` (16 pt), the floor for text.
8. **Badge:** the consumer keeps it to the floors: 3:1 against the bar, and text of at least 16 pt if it has any. The Badge component (FBK-06) is not built on Flutter yet (#123).

### Tokens used
| Property | Token |
|---|---|
| Bar background | `color-surface-sunken` |
| Top edge | `color-border-control`, `border-width-hairline` |
| Label | `body-md`, `color-text-default` when selected (bold), `color-text-muted` otherwise |
| Icon | `size-icon-lg` (24 dp), `color-text-default` (default: `color-text-muted`) |
| Selected fill | `color-action-primary-bg`, with `color-action-primary-fg` on it |
| Selected bar | `color-action-primary-fg`, 4 dp (`space-1`) tall |
| Item height | `size-control-lg` (48 dp) minimum |
| Hover | `color-text-default` at `opacity-state-hover` |
| Focus ring | `color-focus-ring`, `border-width-focus` |
| Gaps | `space-1`, `space-2` |
| Corners | `radius-md` |

**Contrast:** the same pairs as Side navigation, plus the top edge (`color-border-control` on the sunken surface). Each pair is in `tokens/contrast-pairs.json`; the build checks them in the four themes.

### API (code)
| Prop | Web (React) | Flutter | SwiftUI | Compose | Default | Description |
|---|---|---|---|---|---|---|
| Name | — | `label` (`String`) | — | — | required | Name of the bar for screen readers, e.g. "Main". |
| Destinations | — | `destinations` (`List<PxDsDestination>`) | — | — | required | Two to five. |
| Selected | — | `selectedIndex` (`int`) | — | — | required | The consumer owns it. |
| Selection | — | `onSelected` (`ValueChanged<int>`) | — | — | required | Called on tap, Enter or Space. |
| Focus target | — | `contentFocusNode` (`FocusNode?`) | — | — | null | Gets focus after a selection. |

`PxDsDestination`, shared with Side navigation:

| Field | Type | Default | Description |
|---|---|---|---|
| `key` | `Key?` | null | Passed to the destination's widget. |
| `label` | `String` | required | Visible text. |
| `icon` | `PxDsIconData` | required | Drawn above the label. |
| `selectedIcon` | `PxDsIconData?` | `icon` | Drawn while selected. |
| `badge` | `Widget?` | null | Drawn at the top end corner of the icon. Needs `badgeLabel`. |
| `badgeLabel` | `String?` | null | What the badge means, read after the label. |

### Usage
```dart
const places = [
  PxDsDestination(label: 'Log', icon: PxDsIcons.bell, selectedIcon: PxDsIcons.bellFill),
  PxDsDestination(label: 'History', icon: PxDsIcons.checkCircle, selectedIcon: PxDsIcons.checkCircleFill),
  PxDsDestination(label: 'Settings', icon: PxDsIcons.gear, selectedIcon: PxDsIcons.gearFill),
];

Scaffold(
  body: content,
  bottomNavigationBar: PxDsBottomNavigation(label: 'Main', destinations: places, selectedIndex: index, onSelected: go),
);
```

### Related components
1. [NAV-02 Side navigation](side-navigation.md): the same destinations on wider windows.
2. NAV-03 Tabs: switches views of one page, not places.
3. FBK-06 Badge: the badge on a destination, once built.

### Open
1. Filled icons for each destination: only `bell`, `check-circle` and `gear` have a filled form today.
2. A badge component to fill the slot (#123).
3. A web version, when a web product needs it.

### Changelog
| Version | Date | Change |
|---|---|---|
| draft | 2026-12-12 | First version, with the Flutter widget `PxDsBottomNavigation`. |
| draft | 2026-12-12 | Takes two to five destinations, not three to five (#185). |
| unreleased | 2026-12-27 | A screen opened from a destination goes back with a chevron and a word. |
| unreleased | 2026-12-28 | One scrolling row when the rows would take more than a third of the screen's height (#331). |
| unreleased | 2026-12-28 | The selected item is filled with the primary colour (#333). |
