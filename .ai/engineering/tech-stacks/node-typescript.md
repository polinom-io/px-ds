---
px-visibility: public
---
<!-- Polinom.io shared AI context v2.1.0. Managed centrally; don't edit it here. -->

# Node.js, TypeScript and JavaScript

## 1. Scope

1.1 Applies to web apps and sites (Astro + React), serverless backends and shared npm packages.

## 2. Versions and packages

2.1 Node 26 LTS (Lithium, LTS since 2026-10-28, supported until 2029-04-30) is the standard: `.nvmrc` holds `lts/lithium` or an exact 26.x, and `engines.node` is `>=26`. Move a repo still on Node 24 when it next touches its toolchain.

2.2 Pin Node in `.nvmrc` and set `engines.node`; pin pnpm with the `packageManager` field (`pnpm@x.y.z`). Never npm or yarn lockfiles.

2.3 pnpm's shared store saves disk across repos and worktrees; never commit or copy `node_modules`.

2.4 Monorepos use pnpm workspaces (`pnpm-workspace.yaml`) with apps and shared packages as separate workspace packages.

## 3. Language

3.1 TypeScript is the one language for new code (`strict: true`); never mix new JavaScript files into a TypeScript project. JavaScript stays only in legacy code; convert a file when you change it substantially.

3.2 No `any` without a comment saying why. Validate external input at the boundary (`coding-standards.md` 4.1).

## 4. CI

4.1 `actions/setup-node` with `node-version-file: .nvmrc` and `cache: pnpm`, after `pnpm/action-setup`; both pinned by full commit SHA.

4.2 `pnpm install --frozen-lockfile`, then typecheck, lint, test and build as separate steps.

## 5. Backend (serverless on AWS)

5.1 Follow the patterns in the org's serverless API showcase repo and `architecture.md` section 5.

5.2 Configuration and secrets follow `coding-standards.md` section 2; never keep secrets in plain environment files.

5.3 Deploy from CI with OIDC, never from a laptop (`architecture.md` 5.4).

5.4 Instrument with OpenTelemetry (`architecture.md` section 8); no vendor SDK as the instrumentation API.

## 6. Supply chain

6.1 Before adding a dependency, follow `coding-standards.md` section 3.

6.2 Dependabot proposes updates as PRs; review them like any change.

6.3 GitHub creates no Dependabot alerts or security updates for pnpm 12 lockfiles, so CI runs `pnpm audit --audit-level high` (dev dependencies included) on PRs that change `package.json`, `pnpm-lock.yaml` or `pnpm-workspace.yaml`, on every push to `main` and weekly (`schedule`).

6.4 Publish only to GitHub Packages under `@polinom-io`, from GitHub Actions (see `engineering.md`, Releases).
