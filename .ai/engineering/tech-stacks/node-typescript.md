<!-- Polinom.io shared AI context v1.40.0. Managed centrally; don't edit it here. -->

# Node.js, TypeScript and JavaScript

Applies to web apps and sites (Astro + React), serverless backends and shared npm packages.

## Versions and packages
1. Node 26 LTS (Lithium, LTS since 2026-10-28, supported until 2029-04-30) is the standard: `.nvmrc` holds `lts/lithium` or an exact 26.x, and `engines.node` is `>=26`. Move a repo still on Node 24 when it next touches its toolchain.
2. Pin Node in `.nvmrc` and set `engines.node`; pin pnpm with the `packageManager` field (`pnpm@x.y.z`). Never npm or yarn lockfiles.
3. pnpm's shared store saves disk across repos and worktrees; never commit or copy `node_modules`.
4. Monorepos use pnpm workspaces (`pnpm-workspace.yaml`) with apps and shared packages as separate workspace packages.

## Language
1. TypeScript is the one language for new code (`strict: true`); never mix new JavaScript files into a TypeScript project. JavaScript stays only in legacy code; convert a file when you change it substantially.
2. No `any` without a comment saying why; validate external input (HTTP bodies, env vars, third-party responses) at the boundary with a schema.

## CI
1. `actions/setup-node` with `node-version-file: .nvmrc` and `cache: pnpm`, after `pnpm/action-setup`; both pinned by full commit SHA.
2. `pnpm install --frozen-lockfile`, then typecheck, lint, test and build as separate steps.

## Backend (serverless on AWS)
1. Follow the patterns in the org's serverless API showcase repo: one handler per function, infrastructure as code next to the code, least-privilege IAM per function.
2. Configuration from environment and secret stores, never hard-coded; secrets never in the repo or in plain environment files.
3. Deploy from CI with OIDC, never from a laptop.
4. Instrument with OpenTelemetry (see `tech-stacks.md`, Telemetry); no vendor SDK as the instrumentation API.

## Supply chain
1. Before adding a dependency: it exists on the official registry under the expected name, is maintained, and its install scripts are understood. Ask before adding one.
2. Dependabot proposes updates as PRs; review them like any change.
3. GitHub creates no Dependabot alerts or security updates for pnpm 12 lockfiles, so CI runs `pnpm audit --audit-level high` (dev dependencies included) on PRs that change `package.json`, `pnpm-lock.yaml` or `pnpm-workspace.yaml`, on every push to `main` and weekly (`schedule`).
4. Publish only to GitHub Packages under `@polinom-io`, from GitHub Actions (see `engineering.md`, Releases).
