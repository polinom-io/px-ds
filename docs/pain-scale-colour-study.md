# Study design: do the intensity colours of the pain scale shift the answers?

> Status: **draft, not run**. Tracks #345. Spec: [pain scale](specs/pain-scale.md) (`INP-20`).

## 1. Question

1.1 With the same situation to rate, does a person choose a different value in Faces when `intensityColors` is on than when it is off?

1.2 The aim is to show that any difference is too small to matter, so the test is one of **equivalence**. A non-significant difference is not evidence of no effect.

1.3 **Margin (proposed):** the mean paired difference (on minus off) lies within ±0.5 points on the 0 to 10 scale. A clinician confirms or changes it before data is collected.

## 2. Design

2.1 Within-subject: every participant answers in both conditions.

2.2 **Material:** 12 short written vignettes of invented people in pain, two aimed at each of the six faces. No real cases.

2.3 Each participant rates every vignette once with colour and once without. The two passes are separated by an unrelated task; vignette order is random in each pass, and which condition comes first is balanced across participants.

2.4 Both conditions use the same brand, theme, words and face drawings. Brand and theme are assigned at random and balanced.

2.5 Visual Analog is out of scope: its colour does not change with the value.

## 3. Participants

3.1 Adult volunteers, not patients, on their own phones.

3.2 **Size:** about 100 completed. This assumes a standard deviation of 1.5 points for each participant's mean paired difference, a true difference of zero, α = 0.05 and 90 % power (two one-sided tests). A pilot of 10 checks the material and that assumption; recompute before the main study. Pilot data is not analysed with the rest.

## 4. Data

4.1 Recorded: a random participant code, condition, vignette, chosen value, response time, changes of answer, brand, theme and age band.

4.2 Not recorded: name, contact, device identifier, IP address or any health information, colour vision included.

4.3 The analysis script is written and tried on synthetic answers before collection.

## 5. Analysis

5.1 **Primary:** each participant's mean difference across vignettes; 90 % confidence interval against the margin of 1.3.

5.2 **Secondary, descriptive:** the difference per vignette, the share of each face in each condition, response time and changes of answer.

5.3 **Exclusions, fixed in advance:** unfinished sessions, and sessions that give the same value to all 12 vignettes.

## 6. Decision

| Result | Action |
|---|---|
| Interval inside ±0.5 | Colours may be turned on with patients; record the result in the spec |
| Interval entirely outside | Keep them off; change the ramp or drop it |
| Anything else | Inconclusive: keep them off |

## 7. Limits

7.1 Rating another person's described pain is not reporting one's own. A passing result does not show the same holds for patients.

7.2 The study does not test people with colour vision deficiency as a group.

## 8. Before running it

8.1 A named person owns the study; none is assigned yet.

8.2 No ethics committee review (owner decision, 2026-12-30). Still open: the consent text, and checking the data handling against Ley 21.719.

8.3 Decide the collection tool.
