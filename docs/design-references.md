# Design references

The design artifacts and documents behind px-ds: design system pages, proposals, logo work and prototypes. This repository is the source of truth; these references explain where decisions came from and must follow [versioning.md](versioning.md) section 5.

## 1. How to use this list

1. The artifacts are private to the Polinom.io team. This public file lists them by title and purpose only; their links are kept in the team's private context. Ask the core team for access.
2. If an artifact and px-ds disagree, px-ds wins (versioning.md 5.4). Fix the artifact, never the tokens.
3. Add a row when a new design artifact or document informs px-ds; never remove one. Mark it `Superseded` or `Archived` instead, and say what replaced it.

## 2. Artifacts

| # | Title | Kind | Brand | Status | What it is for |
|---|---|---|---|---|---|
| 2.1 | Polinom.io Design Systems (OLD) | Design system page | Polinom.io, TreatMint | Superseded | The first design system page, where foundations and `tokens.json` started. Superseded as a source by `tokens/` (spec v0.45) and by this repository (spec v0.56); kept for history. |
| 2.2 | Polinom Design System: code repository proposal | Document | Both | Archived | The proposal that led to this repository and its package layout. |
| 2.3 | Propuesta de acentos Polinom.io | Design | Polinom.io | Reference | Accent palette proposal for Polinom.io; the decided values are in `tokens/tokens.json` and spec §2.2 (Accents). |
| 2.4 | Polinom.io Logo | Logo work | Polinom.io | Reference | Working file for the Polinom.io logo; the delivered files are in `assets/logos/px/`. |
| 2.5 | TreatMint Logo | Logo work | TreatMint | Reference | Working file for the TreatMint logo. The delivered files are kept privately until the brand is announced (`assets/logos/README.md`). |
| 2.6 | TreatMint Logo Refinement | Logo work | TreatMint | Reference | Refinement of the TreatMint lockups and icon. |
| 2.7 | TreatMint initial prototype | Product prototype | TreatMint | Reference | The TreatMint initial prototype; spec §2.2 ties the TreatMint typography decision to it. |
| 2.8 | Polinom.io | Website prototype | Polinom.io | Reference | Early prototype of the Polinom.io website (2026-09), made before px-ds existed; its colours and type are not px-ds tokens. |

## 3. Retired local copies

1. A loose, unversioned `design-systems/` folder of working copies was retired on 2026-12-12. Its Polinom.io logo files were already identical to `assets/logos/px/` (renamed from `polinom-*` to `px-*`), and its `polinom-design-system-spec.md` (Draft v0.29) is an earlier revision of [spec.md](spec.md).
