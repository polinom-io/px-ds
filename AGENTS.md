<!-- Public repo: import public context only. Never add internal Polinom.io details here. -->
# px-ds

Polinom.io Design System: one set of design tokens for two brands (Polinom.io and TreatMint), light and dark, built into platform packages. See README.md for the full guide.

## Shared context
Polinom.io rules are synced into `.ai/` and edited centrally, not here. CLAUDE.md imports `.ai/global.md` and `.ai/engineering/development-workflow.md`. If your harness has not loaded them, read them before any task. Read the other `.ai/` files when their trigger applies:
- `.ai/data-protection.md`: before handling personal or client data, choosing what goes into a prompt, or automating a browser.
- `.ai/engineering/architecture.md`: before designing or reviewing the structure of a product, API, mobile app or AI feature (AI agents: `ai-agents.md`).
- `.ai/engineering/ai-agents.md`: before building, configuring or running an AI agent, adding a RAG index, proposing a learning for shared context, or running an agent above level 2 (section 6, autonomy).
- `.ai/engineering/ai-delegation.md`: before choosing a model, spawning subagents or handing work to another model or harness.
- `.ai/engineering/authentication.md`: before building sign-in, account recovery, passwords, sessions or admin access.
- `.ai/engineering/coding-standards.md`: before writing or reviewing code in any stack (secrets, dependencies, input and logging, design tokens, lint and format).
- `.ai/engineering/testing-guidelines.md`: before writing tests or a PR test plan.
- `.ai/engineering/security-baseline.md`: before touching auth, secrets, dependencies, CI permissions or personal data.
- `.ai/project-overview.md` (repo-owned): before planning, scoping or explaining work in this repo.
- `.ai/business-rules.md` (repo-owned): before changing tokens, components, the token build or contrast pairs.
- `.ai/engineering/tech-stacks/tech-stacks.md`: before writing or reviewing code; read it first, then the stack files below.
- `.ai/engineering/tech-stacks/node-typescript.md`: before writing or reviewing Node or TypeScript code (tools, web package).
- `.ai/engineering/tech-stacks/web.md`: before writing or reviewing web code (React components, CSS, tokens.css).
- `.ai/engineering/tech-stacks/flutter.md`: before writing or reviewing Flutter or Dart code (`packages/flutter`).
- `.ai/engineering/ux-ui.md`: before designing or changing screens, flows, UI copy, accessibility or analytics events (here: tokens, contrast pairs and components).
- `.ai/glossary.md`: before translating or writing Spanish and English text with legal, tax or product terms.
- `.ai/brand.md`: before customer-facing text, documents or visual design.
- `.ai/engineering/cloud-providers/aws-guidance.md`: before AWS work.
- `.ai/company-public.md`: before describing Polinom.io publicly.

<!-- Synced .ai/ files are edited centrally, not here. project-overview.md and business-rules.md belong to this repo. -->

## Agent autonomy
Highest autonomy level allowed in a new repo: level 2 (approved flow: a human approves each output before it is used). Raise it only once the repo has a staging environment and its gates (tests, SAST and the dependency scan) pass. Every agent and its level is declared in the "Agents and autonomy" table of `.ai/project-overview.md`. The levels and their limits are in `.ai/engineering/ai-agents.md`, section 6.

## Layout
- `tokens/` — the only place tokens are edited (`tokens.json`, `motion.tokens.json`, `contrast-pairs.json`)
- `tools/` — token build, Node with no dependencies
- `packages/web/` — `@polinom-io/px-ds-react`, React components; `src/tokens/tokens.css` is generated
- `packages/flutter/` — `px_ds`; `lib/src/tokens/tokens.g.dart` is generated
- `assets/fonts/` — Atkinson Hyperlegible Next and Hack, with licences
- `assets/flags/` — country flags for language controls, copied unchanged from country-flag-icons (MIT)
- `THIRD_PARTY_NOTICES.md` — third-party licences; the build copies it into both packages
- `assets/logos/` — official logo files; trademarks, not MIT. Never edit, redraw or strip their metadata
- `docs/versioning.md` — how releases, the spec revision, the token format and design artifacts are versioned; read it before choosing a PR type for a token or component change, or before updating a design artifact
- `docs/design-references.md` — the design artifacts and documents behind px-ds (titles and purpose only; links stay in the private context); add a row when a new one informs px-ds
- `docs/reference-apps.md` — structure of the apps that show the components on a device (the Flutter example and the native reference apps)
- `docs/spec.md` — design system spec (scope, theming, inventory, a11y, governance); `docs/specs/<name>.md` — one spec per component, with frontmatter that the token build checks (`docs/versioning.md`, rule 3). All specs live here and change by pull request.

## Commands
- Node: version in `.nvmrc` (`nvm use`); package manager pnpm
- Tokens: `node tools/build.mjs` (regenerate + all checks), `node tools/build.mjs --check` (fail if generated files are stale)
- Web: `pnpm install --frozen-lockfile`, then `pnpm --filter @polinom-io/px-ds-react typecheck|test|build`
- Flutter (in `packages/flutter`, SDK pinned in `.fvmrc`): `fvm install`, then `fvm flutter pub get`, `fvm flutter analyze`, `fvm flutter test --exclude-tags gallery`

## Rules
- Never edit generated files (`tokens.css`, `tokens.g.dart`). Change `tokens/*.json`, run the build, commit both.
- Components use semantic tokens only (`color-*`, text roles, `space-*`, `radius-*`, `shadow-*`), never primitives or raw values.
- Every colour pair a component uses must be in `tokens/contrast-pairs.json` and pass WCAG 2.2 AA in all 4 themes.
- Never convey meaning with colour alone: status and tone always carry an icon, word or label.
- Token changes need core-team review. Releases are made by release-please: merge its release PR. Never bump versions, edit `CHANGELOG.md`, push tags or publish by hand.
- This repo is public: no internal accounts, people, infrastructure or customer data in code, issues, PRs or commits.

<!-- px-ai-index:start. Managed by the Polinom.io context sync from each file's trigger; don't edit inside. -->
Always loaded (read them first if your harness has not):

1. `.ai/global.md`
2. `.ai/engineering/development-workflow.md`

Read on demand, when the trigger applies:

1. `.ai/project-overview.md`: before planning, scoping or explaining work in this repo.
2. `.ai/business-rules.md`: before changing domain logic, data models or validations.
3. `.ai/engineering/tech-stacks/tech-stacks.md`: before writing or reviewing code.
4. `.ai/engineering/tech-stacks/flutter.md`: with `tech-stacks.md`, before writing or reviewing flutter code.
5. `.ai/engineering/tech-stacks/ios-signing.md`: with `tech-stacks.md`, before writing or reviewing ios-signing code.
6. `.ai/engineering/tech-stacks/jvm.md`: with `tech-stacks.md`, before writing or reviewing jvm code.
7. `.ai/engineering/tech-stacks/node-typescript.md`: with `tech-stacks.md`, before writing or reviewing node-typescript code.
8. `.ai/engineering/tech-stacks/web.md`: with `tech-stacks.md`, before writing or reviewing web code.
9. `.ai/engineering/ux-ui.md`: before designing or changing screens, flows, UI copy, accessibility or analytics events.
10. `.ai/engineering/authentication.md`: before building sign-in, account recovery, passwords, sessions or admin access.
11. `.ai/engineering/ai-delegation.md`: before choosing a model, spawning subagents or handing work to another model or harness.
12. `.ai/engineering/testing-guidelines.md`: before writing tests or a PR test plan.
13. `.ai/glossary.md`: before translating or writing Spanish and English text with legal, tax or product terms.
14. `.ai/company-public.md`: before describing Polinom.io publicly.
15. `.ai/engineering/coding-standards.md`: before writing or reviewing code in any stack (secrets, dependencies, input and logging, design tokens, lint and format).
16. `.ai/engineering/architecture.md`: before designing or reviewing the structure of a product, API, mobile app or AI feature (AI agents: `ai-agents.md`), and before writing or changing an ADR.
17. `.ai/data-protection.md`: before handling personal or client data, choosing what goes into a prompt, or automating a browser. In private repos `data-and-security.md` adds the approved tools.
18. `.ai/engineering/security-baseline.md`: before touching auth, secrets, dependencies, CI permissions or personal data; in private repos together with `security-rules.md`.
19. `.ai/brand.md`: before customer-facing text, documents or visual design; in private repos together with `brand-internal.md`.
20. `.ai/engineering/cloud-providers/aws-guidance.md`: before AWS work; in private repos together with `aws.md`.
21. `.ai/engineering/ai-agents.md`: before building, configuring or running an AI agent, adding a RAG index, proposing a learning for shared context, or running an agent above level 2 (section 6, autonomy).
22. `.ai/engineering/documentation.md`: before creating or restructuring a document, README or context file.
23. `.ai/engineering/setup.md`: before creating a repo, changing its standard files (README, `.gitignore`, CODEOWNERS, AGENTS.md, `.ai/`), setting up commit signing or using Claude Code in an IDE.
24. `.ai/engineering/ci-cd.md`: before adding or changing a workflow, a required check, a runner, a git hook, a release setup or a package.
25. `.ai/engineering/roadmap.md`: before adding or changing a roadmap item, a status, a priority or a `blocked` label, and before choosing the next task.
<!-- px-ai-index:end -->
