# Logos

Official Polinom.io logo files (delivered 2026-11-05). TreatMint logos will be added here once the brand is announced.

**Trademark:** these logos are trademarks of Polinom.io SpA. They are not covered by this repository's MIT licence and may not be used to suggest endorsement without permission.

## Which file

The `-light` suffix means **for light backgrounds**. Files without it are for dark backgrounds.

| Use | Light background | Dark background |
| --- | --- | --- |
| Horizontal lockup (default) | `polinom/polinom-logo-horizontal-light.svg` | `polinom/polinom-logo-horizontal.svg` |
| Stacked lockup | `polinom/polinom-logo-stacked-light.svg` | `polinom/polinom-logo-stacked.svg` |
| Single colour | `polinom/polinom-logo-mono.svg` (black) | `polinom/polinom-logo-mono-reversed.svg` (white) |
| Icon | `polinom/polinom-icon-light.svg` | `polinom/polinom-icon.svg` |
| Favicon | `polinom/polinom-favicon-light.svg` | `polinom/polinom-favicon.svg` |
| App icon | `polinom/polinom-app-icon-light.svg` | `polinom/polinom-app-icon.svg` |

`polinom/png/` holds square profile images (400, 512, 1024 px) for social and directory accounts.

## Rules

- Never recolour, stretch, rotate, add effects to, or redraw the logo. Keep the padding built into each file's `viewBox`.
- Each SVG embeds a C2PA content-credentials manifest in `<metadata>`. Keep it: don't run tools that strip metadata (such as `svgo` with default settings) on these files.

## Using the files

Websites and apps copy the logo from the pinned package version, or load it from the versioned origin. Pin a release; never link to `main`.

1. **Web:** `@polinom-io/px-ds-react/logos/polinom/<file>` (see the package README).
2. **Flutter:** `packages/px_ds/assets/logos/polinom/<file>`, bundled in `px_ds`.
3. **Neither package:** `https://assets.polinom.io/vX.Y.Z/logos/polinom/<file>`. Each release adds a folder, and a published version never changes.

`NOTICE.txt` in this folder is shipped with the files in both packages. Generated documents should embed the file rather than hotlink it.
