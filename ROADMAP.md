# Roadmap

Planned initiatives, pilots and ideas for px-ds. Status is one of `idea`, `proposed`, `active`, `done`, `dropped`. Detailed progress lives in the tracking issue; this file holds the plan and the decision points. Items are only added at the end and never renumbered.

## 1. Flutter components for a consumer app

Status: active. Tracking: #112.

1.1 Scope: the Flutter widgets a consuming app asked for, built one pull request each (slider, character counter, button loading state and pain scale are shipped).

1.2 Steps, in order (reprioritised 2026-12-12): first what the consumer's first screens need: the slider focus ring with no value (#170), widget text at 16 pt (#171), the alert action (#172) and bottom navigation (#127); then a release. After it: date and time picker (#115), flag artwork (#119), body outline regions at 48 dp (#118), the body outline filling its height (#131), the body region data library (#141), then #122 to #126 and #128. Side navigation (#116) is built and ships with whichever release comes after it merges.

1.3 Guardrails: semantic tokens only, every colour pair in `tokens/contrast-pairs.json`, a spec in `docs/specs/` before the widget, tap targets of 48 dp, and a test at 200% text.

1.4 Decision point: the clinical adviser's confirmation of the Spanish (Chile) body region names (#134) before the body outline is called done.

## 2. Review against another design system's practices

Status: proposed. Tracking: #144.

2.1 Scope: adopt the parts of a published design system's practice that fit px-ds, as the four follow-ups under #144: non-text contrast and busy-state rules (#146), a reduced-motion rule and audit (#147), direction-neutral layouts (#148), and spec authority plus a check that every built component has a spec (#149).

2.2 Guardrails: nothing is copied from the other project; each follow-up is its own issue and pull request.

2.3 Decision point: the owner decides which follow-ups to build and in what order.

## 3. Import DESIGN.md into a design tool

Status: idea. Tracking: none yet.

3.1 Scope: try the generated `DESIGN.md` (px-light) in Google Stitch and report what it keeps and what it drops.

3.2 Guardrails: the file stays generated from the tokens and is never edited by hand; the linter's remaining warning about the `motion` key is accepted.

3.3 Decision point: whether to publish dark and TreatMint variants of the file.
