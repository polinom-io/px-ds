<!-- Polinom.io shared AI context v1.40.0. Managed centrally; don't edit it here. -->

# Web: Astro, React, TypeScript and CSS

The default web stack is Astro + React islands + TypeScript + CSS with px-ds tokens, for apps and sites alike, instrumented with OpenTelemetry. TypeScript, Node and pnpm rules are in `node-typescript.md`.

## Astro and React
1. Astro is the default framework for web apps and sites; another one only through a PR to `tech-stacks.md` that says why. React is the only UI component library, used as Astro islands and through the px-ds React package. Never add a second UI framework to an app.
2. Static output by default; use server rendering or client islands only where a page needs them, and hydrate the smallest component that needs interactivity.
3. Apps that handle user data (sign-in, forms, health data) follow `data-and-security.md` and validate input on the server. Public sites collect no personal data without review.

## HTML and CSS
1. Colours, type, spacing and radii come from px-ds tokens (CSS variables), never hard-coded values.
2. Semantic HTML first; meet WCAG 2.2 AA (contrast, keyboard access, labels, focus states).
3. Browser support: Baseline widely available features are safe to use. A Baseline newly available or limited feature is allowed only behind feature detection (`@supports`, `in` checks) with graceful degradation. No polyfills; if core behaviour needs such a feature, redesign or write a small fallback instead.
4. No CSS framework or UI kit that duplicates px-ds; ask before adding one.
5. Customer-facing text in the customer's language (usually Spanish, Chile); dates as DD-MM-YYYY in that text.

## Analytics
1. Google Analytics 4 only, loaded after consent, with no personal or health data in events (see `tech-stacks.md`, Analytics and personal data).
2. No other third-party scripts (trackers, chat widgets, fonts from external CDNs) without review.

## CI
1. Typecheck, lint and build on every PR (see `node-typescript.md`, CI).
