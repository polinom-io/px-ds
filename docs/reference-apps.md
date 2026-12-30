# Reference apps: structure

> Spec for the apps that show the components on a device. Status: **proposed**. References like §5.1 point to the design system specification, [`spec.md`](spec.md).

## 1. Scope

1.1 This applies to the Flutter example app (`packages/flutter/example`) and to the native reference apps of §2.1 (`px-refimpl-ios`, `px-refimpl-android`) when they are built.

1.2 The apps exist to check components on real devices: themes, text size, bold text, screen readers and touch targets. They are not a product demo.

1.3 All apps follow this structure, with each platform's own controls and conventions. All values on screen are synthetic.

## 2. Principles

2.1 **Components live in the catalog. Settings holds only the variants of the app itself.** A component never appears in Settings as a thing to check.

2.2 **The catalog follows the inventory.** A component's place comes from its ID prefix (§5.1 to §5.8), so adding one needs no decision.

2.3 **Each built component appears once**, under its own heading with its name and ID, in ID order. A component that is not built on a platform is left out, not shown as a placeholder.

2.4 **The app uses the system the way a product would.** Its own navigation is made of the navigation components.

## 3. Structure

3.1 Five top-level destinations, the most that NAV-07 and NAV-02 take. A destination with more than one category shows one tab (NAV-03) per category.

| Destination | Tabs | Categories |
|---|---|---|
| Controls | Actions, Inputs | `ACT` (§5.1), `INP` (§5.2) |
| Navigation | none | `NAV` (§5.3) |
| Feedback | Status, Overlays | `FBK` (§5.4), `OVL` (§5.5) |
| Display | Data, Content, Layout | `DSP` (§5.6), `CNT` (§5.8), `LAY` (§5.7) |
| Settings | none | app variants only (section 5) |

3.2 The app opens on Controls, Actions.

3.3 **Compact windows** use Bottom navigation (NAV-07). **Medium and expanded windows** use Side navigation (NAV-02) with the same destinations.

3.4 Changing destination keeps each destination's selected tab and its entered values until the app closes.

3.5 Foundations (`FND`, §5.0) have no page: every page shows them. Patterns (`PAT`, §5.9) get a destination only if the group above is revised. Marketing sections (`MKT`, §5.10) are web only.

## 4. Where each component goes

4.1 Components built in Flutter today. A new one joins the row of its prefix.

| Tab | Components |
|---|---|
| Controls, Actions | Button (ACT-01), with its variants, loading and disabled |
| Controls, Inputs | Text input (INP-01), Select (INP-03), Checkbox (INP-05), Radio (INP-06), Switch (INP-07), Slider (INP-08), Date and time picker (INP-09), Body outline (INP-19), Pain scale (INP-20), with its three variants |
| Navigation | App bar (NAV-01), Side navigation (NAV-02), Tabs (NAV-03), Bottom navigation (NAV-07) |
| Feedback, Status | Alert (FBK-01), Empty state (FBK-08), Launch animation (FBK-09) |
| Feedback, Overlays | Dialog (OVL-01), Side drawer (OVL-02) |
| Display, Data | Card and Article card (DSP-01), Data table (DSP-02), List row (DSP-03), Stat (DSP-09), Calendar (DSP-12) |
| Display, Content | Prose (CNT-01), Icon (CNT-02), Flag (CNT-09) |
| Display, Layout | Box (LAY-01), Stack (LAY-02), Grid (LAY-03), Container (LAY-04), Divider (LAY-05), Visually hidden (LAY-08) |

4.2 The app's own bar already shows one navigation component. The Navigation destination adds a button for a full-screen demo of the other form (the rail on a phone), and one for a bar with two or four destinations. The app bar has a full-screen demo too, and the side drawer a button that opens one, so both keep their own heading although the app also uses them.

4.3 Every full screen opened from a page has a back control with a chevron and a word, as in NAV-02 and NAV-07.

## 5. Settings

5.1 **Brand:** TreatMint or Polinom.io, as a radio group.

5.2 **Appearance:** System, Light or Dark, as a radio group. System is the default.

5.3 Text size, bold text, contrast and motion come from the operating system. The app follows them and has no switch for them.

5.4 **Language:** Spanish (Chile) or English, as a radio group, each named in itself. Spanish is the default. Component names and IDs stay in English, as in the inventory and the code.

5.5 **Translations:** every string the app shows lives in the platform's translation files from the first commit, never in code (UX-65), and numbers and dates are formatted for the chosen language (UX-66). A test fails on text written in the code.

5.6 Settings is not a destination: it sits at the foot of the menu or rail with the app's version ([App menu](specs/app-menu.md)).

## 6. Checks

6.1 Every component of 4.1 can be reached from its destination and tab.

6.2 Every destination and tab has no overflow on a 360 dp wide screen at 200% text.

6.3 Every destination meets the platform's tap target and label guidelines, in the four themes for contrast.

6.4 Automated tests find destinations, tabs and demos by stable identifiers: `nav-<destination>`, `tab-<category>` (on the content of the tab), `demo-<id>`, in lower case.

## 7. Changes from the Flutter example app today

7.1 The Controls and History places and the pages opened from Settings (content, form and layout widgets) move to the tabs of 4.1.

7.2 The "Four places" switch leaves Settings and becomes the demo of 4.2.

7.3 The layout primitives, which no page shows today, get their place in Display, Layout.

## 8. Alternatives considered

8.1 **A list of categories that opens a page each:** scales to any number of categories, but adds a step to every check and leaves the navigation components unused.

8.2 **One destination per category:** eight categories do not fit the five that NAV-07 takes.
