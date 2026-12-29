---
name: "Polinom.io · Light"
colors:
  primary: "#483f9f"
  surface-page: "#f1f8fa"
  surface-sunken: "#e0ecf0"
  surface-default: "#fbfeff"
  surface-raised: "#fbfeff"
  surface-overlay: "#fbfeff"
  surface-inverse: "#0f3742"
  scrim: "rgba(0, 43, 54, 0.5)"
  text-default: "#002b36"
  text-muted: "#3a5058"
  text-disabled: "#aec4ca"
  text-inverse: "#e0ecf0"
  text-link: "#483f9f"
  text-link-hover: "#002b36"
  border-subtle: "#e0ecf0"
  border-control: "#3a5058"
  border-strong: "#3a5058"
  focus-ring: "#483f9f"
  action-primary-bg: "#483f9f"
  action-primary-fg: "#fbfeff"
  control-fill: "#483f9f"
  scale-1: "#e9eaf6"
  scale-2: "#d0d2ec"
  scale-3: "#b7bae2"
  scale-4: "#9ea1d8"
  scale-5: "#8589ce"
  scale-6: "#6c71c4"
  scale-fg: "#001820"
  scale-control: "#6c71c4"
  action-secondary-bg: "#e0ecf0"
  action-secondary-bg-hover: "#aec4ca"
  action-secondary-fg: "#002b36"
  action-destructive-bg: "#6d003e"
  action-destructive-fg: "#fbfeff"
  brand-primary: "#6c71c4"
  brand-secondary: "#cb4b16"
  brand-tertiary: "#2aa198"
  brand-tint: "#e0ecf0"
  accent-primary: "#663490"
  accent-secondary: "#1f48ba"
  accent-tertiary: "#2c5347"
  accent-quaternary: "#802770"
  accent-quinary: "#8f2400"
  feedback-success-fg: "#005630"
  feedback-success-bg: "#e4f6e4"
  feedback-warning-fg: "#5b2c00"
  feedback-warning-bg: "#fceeda"
  feedback-danger-fg: "#6d003e"
  feedback-danger-bg: "#ffeaeb"
  feedback-info-fg: "#004e6b"
  feedback-info-bg: "#e6f2ff"
typography:
  display-lg:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "4rem"
    fontWeight: 700
    lineHeight: "4.25rem"
    letterSpacing: "-0.02em"
  display-md:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "3rem"
    fontWeight: 700
    lineHeight: "3.25rem"
    letterSpacing: "-0.015em"
  heading-lg:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "2.25rem"
    fontWeight: 600
    lineHeight: "2.75rem"
    letterSpacing: "-0.01em"
  heading-md:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "1.75rem"
    fontWeight: 600
    lineHeight: "2.25rem"
    letterSpacing: "-0.005em"
  heading-sm:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "1.375rem"
    fontWeight: 600
    lineHeight: "1.75rem"
    letterSpacing: "0em"
  title-md:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "1.125rem"
    fontWeight: 600
    lineHeight: "1.625rem"
    letterSpacing: "0em"
  title-sm:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "1rem"
    fontWeight: 600
    lineHeight: "1.5rem"
    letterSpacing: "0em"
  body-lg:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "1.125rem"
    fontWeight: 400
    lineHeight: "1.75rem"
    letterSpacing: "0em"
  body-md:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "1rem"
    fontWeight: 400
    lineHeight: "1.5rem"
    letterSpacing: "0em"
  body-sm:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "0.875rem"
    fontWeight: 400
    lineHeight: "1.25rem"
    letterSpacing: "0em"
  label-md:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "0.875rem"
    fontWeight: 500
    lineHeight: "1.25rem"
    letterSpacing: "0em"
  label-sm:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "0.75rem"
    fontWeight: 500
    lineHeight: "1rem"
    letterSpacing: "0em"
  caption-sm:
    fontFamily: "Atkinson Hyperlegible Next"
    fontSize: "0.75rem"
    fontWeight: 400
    lineHeight: "1rem"
    letterSpacing: "0em"
  code-md:
    fontFamily: "Hack"
    fontSize: "0.875rem"
    fontWeight: 400
    lineHeight: "1.25rem"
    letterSpacing: "0em"
rounded:
  none: "0px"
  sm: "4px"
  md: "8px"
  lg: "12px"
  xl: "20px"
  full: "9999px"
spacing:
  0: "0px"
  1: "4px"
  2: "8px"
  3: "12px"
  4: "16px"
  5: "20px"
  6: "24px"
  8: "32px"
  10: "40px"
  12: "48px"
  16: "64px"
  24: "96px"
motion:
  duration-fast:
    duration: "120ms"
  duration-medium:
    duration: "200ms"
  duration-slow:
    duration: "280ms"
  easing-enter:
    timingFunction: "cubic-bezier(0.2,0,0,1)"
  easing-exit:
    timingFunction: "cubic-bezier(0.4,0,1,1)"
---

## Overview

Polinom.io design system, theme Polinom.io · Light. Light and dark, Polinom.io and TreatMint, share one token set; this file describes one theme only.

This file is generated from the px-ds tokens and is not edited by hand. The tokens in the repository are the source of truth.

## Colors

Use semantic colour tokens only, never raw values. Text meets WCAG 2.2 AAA (7:1) on the page surfaces; accents meet 4.5:1 on sunken and overlay surfaces. The brand colours decorate and never carry text.

- **surface-page** (#f1f8fa): Page background.
- **surface-sunken** (#e0ecf0): Wells, section bands, input fills behind content.
- **surface-default** (#fbfeff): Cards and panels at elevation 0–1. In dark mode lighter = higher.
- **surface-raised** (#fbfeff): Popovers, menus, sticky headers (elevation 2–3; pair with shadow-2/3).
- **surface-overlay** (#fbfeff): Dialogs and drawers (elevation 4; pair with shadow-4).
- **surface-inverse** (#0f3742): Tooltips, inverse bands. Text on it: color-text-inverse.
- **scrim** (rgba(0, 43, 54, 0.5)): Backdrop behind Modal/Drawer (::backdrop).
- **text-default** (#002b36): Body and headings on every color-surface-* except inverse.
- **text-muted** (#3a5058): Secondary text, helper text, metadata on every color-surface-* except inverse (≥7:1).
- **text-disabled** (#aec4ca): Disabled labels only (exempt from contrast; never for information).
- **text-inverse** (#e0ecf0): Text on color-surface-inverse.
- **text-link** (#483f9f): Inline and standalone links; always underlined inline. Polinom.io: violet (brand fill shades). TreatMint: cyan.
- **text-link-hover** (#002b36): Link hover/pressed.
- **border-subtle** (#e0ecf0): Dividers, card outlines. Decorative only — never the sole boundary of a control.
- **border-control** (#3a5058): Input, checkbox, radio, switch-track outlines (≥3:1 on page and default surfaces).
- **border-strong** (#3a5058): Hover outline of controls; selected outline of cards.
- **focus-ring** (#483f9f): 2px focus ring with 2px offset on every surface (≥3:1), via :focus-visible. Polinom.io: violet. TreatMint: cyan.
- **action-primary-bg** (#483f9f): Primary Button fill, checked Switch track, Checkbox tint. One primary action per view. Hover and press are shown with an opacity-state layer of the label colour, not a separate token.
- **action-primary-fg** (#fbfeff): Label and icon on color-action-primary-bg. Light: neutral-0. Dark: neutral-950.
- **control-fill** (#483f9f): Fill of a control's chosen part: the slider line up to the value, its handle and step marks. Non-text, ≥3:1 on every surface. Polinom.io: same as color-action-primary-bg. TreatMint: Lavender shade.
- **scale-1** (#e9eaf6): Step 1 of 6 of the intensity ramp, one hue from light to strong, the same in light and dark. Only reinforces a value that a number and a word already say. Polinom.io: violet. TreatMint: mint.
- **scale-2** (#d0d2ec): Step 2 of 6 of the intensity ramp, one hue from light to strong, the same in light and dark. Only reinforces a value that a number and a word already say. Polinom.io: violet. TreatMint: mint.
- **scale-3** (#b7bae2): Step 3 of 6 of the intensity ramp, one hue from light to strong, the same in light and dark. Only reinforces a value that a number and a word already say. Polinom.io: violet. TreatMint: mint.
- **scale-4** (#9ea1d8): Step 4 of 6 of the intensity ramp, one hue from light to strong, the same in light and dark. Only reinforces a value that a number and a word already say. Polinom.io: violet. TreatMint: mint.
- **scale-5** (#8589ce): Step 5 of 6 of the intensity ramp, one hue from light to strong, the same in light and dark. Only reinforces a value that a number and a word already say. Polinom.io: violet. TreatMint: mint.
- **scale-6** (#6c71c4): Step 6 of 6 of the intensity ramp, one hue from light to strong, the same in light and dark. Only reinforces a value that a number and a word already say. Polinom.io: violet. TreatMint: mint.
- **scale-fg** (#001820): Drawing on any color-scale step: one dark colour for all six.
- **scale-control** (#6c71c4): The chosen part of a slider that uses the intensity colour: line, step marks and handle. The ramp's hue, lighter in dark so it keeps 3:1 on every surface.
- **action-secondary-bg** (#e0ecf0): Secondary Button fill, selected Tab pill, selected Tag.
- **action-secondary-bg-hover** (#aec4ca): Secondary hover; Ghost hover fill; icon-button hover. Shown together with a state layer.
- **action-secondary-fg** (#002b36): Label on color-action-secondary-bg (both states) and Ghost/Tertiary label on surfaces.
- **action-destructive-bg** (#6d003e): Destructive Button fill: status-danger shade for the mode. Hover and press use the state layer.
- **action-destructive-fg** (#fbfeff): Label on color-action-destructive-bg. Light: neutral-0 (Polinom.io 8.36:1). Dark: neutral-950.
- **brand-primary** (#6c71c4): Brand primary (exact): decorative fills, illustration, chart series 1. Never text. Renamed from color-brand-accent.
- **brand-secondary** (#cb4b16): Brand secondary (exact): decoration and illustration only. Never text.
- **brand-tertiary** (#2aa198): Brand tertiary (exact): decoration and illustration only. Never text.
- **brand-tint** (#e0ecf0): Tinted brand bands and badge backgrounds. Renamed from color-brand-accent-subtle.
- **accent-primary** (#663490): First emphasis tone: tone="primary" (default) on Card edge, Badge, Avatar, Progress. Text-safe: ≥7:1 on page, default and raised; ≥4.5:1 on sunken and overlay. Polinom.io: violet. TreatMint: cyan.
- **accent-secondary** (#1f48ba): Second emphasis tone: tone="secondary". Text-safe: ≥7:1 on page, default and raised; ≥4.5:1 on sunken and overlay. Polinom.io: blue. TreatMint: Lavender shades.
- **accent-tertiary** (#2c5347): Third emphasis tone: tone="tertiary". Text-safe: ≥7:1 on page, default and raised; ≥4.5:1 on sunken and overlay. Polinom.io: teal. TreatMint: sage.
- **accent-quaternary** (#802770): Fourth emphasis tone: tone="quaternary". Text-safe: ≥7:1 on page, default and raised; ≥4.5:1 on sunken and overlay. Polinom.io: magenta.
- **accent-quinary** (#8f2400): Fifth emphasis tone: tone="quinary". Text-safe: ≥7:1 on page, default and raised; ≥4.5:1 on sunken and overlay. Polinom.io: orange. TreatMint: gold.
- **feedback-success-fg** (#005630): Success text and icon, on color-feedback-success-bg or any page surface. Always paired with an icon and a word.
- **feedback-success-bg** (#e4f6e4): Success Alert/Banner and Toast fill: a tint of the success hue (v0.57). Body text color-text-default and success text reach 7:1 on it.
- **feedback-warning-fg** (#5b2c00): Warning text and icon, on color-feedback-warning-bg or any page surface. Always paired with an icon and a word.
- **feedback-warning-bg** (#fceeda): Warning Alert/Banner and Toast fill: a tint of the warning hue (v0.57). Body text color-text-default and warning text reach 7:1 on it.
- **feedback-danger-fg** (#6d003e): Danger / error text and icon, on color-feedback-danger-bg or any page surface. Always paired with an icon and a word.
- **feedback-danger-bg** (#ffeaeb): Danger Alert/Banner and Toast fill: a tint of the danger hue (v0.57). Body text color-text-default and danger text reach 7:1 on it.
- **feedback-info-fg** (#004e6b): Info text and icon, on color-feedback-info-bg or any page surface. Always paired with an icon and a word.
- **feedback-info-bg** (#e6f2ff): Info Alert/Banner and Toast fill: a tint of the info hue (v0.57). Body text color-text-default and info text reach 7:1 on it.

## Typography

Atkinson Hyperlegible Next for interface text and Hack for code. Sizes and line heights are in rem.

- **display-lg**: Hero headline (MKT-01). Clamp down to display-md under 640px. Atkinson Hyperlegible Next, wght 700.
- **display-md**: CTA section and feature headers. Atkinson Hyperlegible Next, wght 700.
- **heading-lg**: Page title (H1). Atkinson Hyperlegible Next, wght 600.
- **heading-md**: Section title (H2). Atkinson Hyperlegible Next, wght 600.
- **heading-sm**: Subsection (H3/H4), FAQ group titles. Atkinson Hyperlegible Next, wght 600.
- **title-md**: Card, Modal, Drawer titles. Atkinson Hyperlegible Next, wght 600.
- **title-sm**: List item primary text, Accordion header. Atkinson Hyperlegible Next, wght 600.
- **body-lg**: Lead paragraph, hero subtext.
- **body-md**: Default paragraphs and descriptions.
- **body-sm**: Dense lists, table cells.
- **label-md**: Buttons, Tabs, form Labels, Menu items. Atkinson Hyperlegible Next, wght 500.
- **label-sm**: Small buttons, Tags/Chips, Badges. Atkinson Hyperlegible Next, wght 500.
- **caption-sm**: Helper/error text, timestamps, metadata.
- **code-md**: Code block, Kbd. Hack — the only role not set in Atkinson Hyperlegible Next.

## Layout

Spacing is a 4px base scale.

- **0** (0px): No gap.
- **1** (4px): Base unit. Icon-to-label gap in small controls.
- **2** (8px): Icon-to-label gap; tight stacks.
- **3** (12px): Control horizontal padding (sm); list item vertical padding.
- **4** (16px): Control horizontal padding (md); card padding on mobile.
- **5** (20px): Control horizontal padding (lg).
- **6** (24px): Card padding; form field stack gap; grid gutter on mobile.
- **8** (32px): Grid gutter on desktop; group spacing inside sections.
- **10** (40px): Spacing between content groups.
- **12** (48px): Section padding on mobile.
- **16** (64px): Section padding on tablet.
- **24** (96px): Section padding on desktop (marketing pages).

## Elevation & Depth

In dark mode a lighter surface is higher. Pair raised and overlay surfaces with their shadow.

- **1**: Elevation 1: interactive cards at rest. Dark mode: rely on color-surface-default tone.
- **2**: Elevation 2: card hover, sticky header.
- **3**: Elevation 3: menus, popovers, tooltips (with color-surface-raised).
- **4**: Elevation 4: modals, drawers (with color-surface-overlay).

## Shapes

- **none** (0px): Full-bleed media, tables.
- **sm** (4px): Checkbox, Tag, Badge, Kbd.
- **md** (8px): Buttons, inputs, menus, tooltips.
- **lg** (12px): Cards, popovers.
- **xl** (20px): Modals, drawers, sheets, hero media.
- **full** (9999px): Pills, Switch, Avatar, Icon button (round).

## Motion

Motion is shared by every theme and mode. Respect the reduced-motion setting.

- **duration-fast**: 120ms
- **duration-medium**: 200ms
- **duration-slow**: 280ms
- **easing-enter**: cubic-bezier(0.2,0,0,1)
- **easing-exit**: cubic-bezier(0.4,0,1,1)

## Do's and Don'ts

- Do use semantic tokens only: `color-*`, text roles, `space-*`, `radius-*`, `shadow-*`.
- Do pair every colour with a contrast-checked partner.
- Do give status and tone an icon, word or label.
- Don't use primitive colours or raw values in a component.
- Don't convey meaning with colour alone.
