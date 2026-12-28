# px-ds roadmap

Planned initiatives, pilots and ideas for this repo. Rules: `.ai/engineering/development-workflow.md`, section 13.

**Contents**

0. [About this roadmap](#0-about-this-roadmap)
1. [Flutter components for a consumer app](#1-flutter-components-for-a-consumer-app)
2. [Review against another design system's practices](#2-review-against-another-design-systems-practices)
3. [Import DESIGN.md into a design tool](#3-import-designmd-into-a-design-tool)
4. [Testing the Flutter widgets on a real device](#4-testing-the-flutter-widgets-on-a-real-device)
5. [Segmented rating scale](#5-segmented-rating-scale)

## 0. About this roadmap

0.1 Scope: work that lands in this repo. This file holds the plan and the decision points; detailed progress lives in each tracking issue. Items start at `## 1.`, are only added at the end and are never renumbered.

0.2 Statuses. The list is closed: it changes only in the organization's shared engineering rules (13.3).

| Status | Meaning | Needs |
|---|---|---|
| `idea` | Written down; nobody has decided to do it | One line of scope |
| `planned` | The owner decided to do it; no work done yet | The owner's decision and a tracking issue |
| `active` | Work is under way | A merged PR or progress in the issue |
| `on-hold` | Work was done and then we chose to stop | The date, what is done and what it waits for |
| `done` | Finished | The date and a link to the result |
| `dropped` | Will not be done, or another item covers it | The date and the reason |

0.2.1 The tracking issue mirrors the status: `planned`, `active` and `on-hold` are open issues with the labels `roadmap` and `status: <status>`; `done` is closed as completed; `dropped` is closed as not planned. An `idea` needs no issue. When they differ, this file wins.

0.2.2 Blocked is a mark next to the status, for a `planned` or `active` item we want to go on with but someone must act first; if we chose to stop, it is `on-hold`, not blocked: a line `Blocked by: <action>, <who>, <YYYY-MM-DD>.` below the status line and the label `blocked` on the issue, always both.

0.3 External dependencies: none.

0.4 Delegation: an item belongs to the roadmap of the repo where the work lands, and its status is kept only there. A public repo never names a private one: a dependency on one is recorded only on the private side.

## 1. Flutter components for a consumer app

Status: on-hold. Tracking: #112.

1.1 Scope: the Flutter widgets a consuming app asked for, built one pull request each (slider, character counter, button loading state and pain scale are shipped).

1.2 Steps, in order (reprioritised 2026-12-12): first what the consumer's first screens need: the slider focus ring with no value (#170), widget text at 16 pt (#171), the alert action (#172) and bottom navigation (#127); then a release. After it: date and time picker (#115), flag artwork (#119), body outline regions at 48 dp (#118), the body outline filling its height (#131), the body region data library (#141), then #122 to #126 and #128. Side navigation (#116) is built and ships with whichever release comes after it merges.

1.3 Guardrails: semantic tokens only, every colour pair in `tokens/contrast-pairs.json`, a spec in `docs/specs/` before the widget, tap targets of 48 dp, and a test at 200% text.

1.4 Decision point: the clinical adviser's confirmation of the Spanish (Chile) body region names (#134) before the body outline is called done.

1.5 Steps after v1.6.0, in order (reprioritised 2026-12-13 with the consumer; replaces the order in 1.2): the slider as one semantics node (#191), released as a patch; the on-device check (#182, item 4) of the parts the consumer uses, before its first milestone closes; flag artwork (#119); OTP / PIN input (#128); date and time picker (#115); the body outline work (#141, #118, #131), still gated by #134; calendar month grid (#122); Stat (#125) and Data table, Basic (#126).

1.6 Deferred until a consumer screen needs them: Badge (#123), including the badge slot in bottom navigation, and Skeleton (#124).

1.7 Order after v1.10.0 (reprioritised 2026-12-24; replaces the rest of the order in 1.5): the calendar month grid (#122), because the date and time picker (#115) is built on it; then #115; then the body outline work, Stat and Data table as in 1.5. OTP / PIN input (#128) waits for the consumer's screen design.

1.8 On hold since 2026-12-28: the open sub-issues of #112 wait for a free active slot, which went to #316.

## 2. Review against another design system's practices

Status: on-hold. Tracking: #144.

2.1 Scope: adopt the parts of a published design system's practice that fit px-ds, as the four follow-ups under #144: non-text contrast and busy-state rules (#146), a reduced-motion rule and audit (#147), direction-neutral layouts (#148), and spec authority plus a check that every built component has a spec (#149).

2.2 Guardrails: nothing is copied from the other project; each follow-up is its own issue and pull request.

2.3 Decision point: the owner decides which follow-ups to build and in what order.

2.4 On hold since 2026-12-28: the review is written in #144 and #149 is done; #146, #147 and #148 wait for the decision in 2.3.

## 3. Import DESIGN.md into a design tool

Status: idea. Tracking: none yet.

3.1 Scope: try the generated `DESIGN.md` (px-light) in Google Stitch and report what it keeps and what it drops.

3.2 Guardrails: the file stays generated from the tokens and is never edited by hand; the linter's remaining warning about the `motion` key is accepted.

3.3 Decision point: whether to publish dark and TreatMint variants of the file.

## 4. Testing the Flutter widgets on a real device

Status: active. Tracking: #182.

4.1 Scope: check on a physical Android phone what widget tests cannot: TalkBack names and reading order, keyboard and switch access, the system's largest text and display size, touch targets in the hand, reduced motion and legibility in bright light.

4.2 Steps:

4.2.1 Add an example app in `packages/flutter` that shows every widget in the four themes, installable on a development phone.

4.2.2 Write a checklist per widget and run it before a release, recording the result, the Android version and the px-ds commit on the tracking issue.

4.2.3 Then move what can be automated into integration tests that run on the phone.

4.3 Guardrails: synthetic data only; no personal account on the phone is needed; no device identifiers or serial numbers in issues or screenshots; a device pass adds to the CI tests and never replaces them; a new dependency is reviewed before it is added.

4.4 Decision point: whether a device pass is required before every release and before a component spec is marked `Stable`, and when to add an iOS device.

## 5. Segmented rating scale

Status: idea. Tracking: none yet.

5.1 Scope: a scale with one fixed area per value, answered with a tap or a slide, as an alternative to the stepped slider for ratings such as 0 to 10; found in the device pass of #182, where the thin slider was hard to set to an exact value and started at 0.

5.2 Decision point: whether it becomes a new widget or a variant of the slider or the pain scale.
