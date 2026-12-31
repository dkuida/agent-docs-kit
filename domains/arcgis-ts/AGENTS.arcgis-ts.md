# AGENTS.arcgis-ts.md — merge into AGENTS.md, then delete

## Running (merge into "Running")

- **Runtime:** Node ≥ 22.18. *Default:* run `.ts` directly through Node's type stripping, no
  build step to run; `tsc` only to typecheck and to build `dist/` for consumers. Erasable
  TypeScript only (no enums, namespaces, parameter properties); relative imports end in `.ts`.
- **Tests never call the live portal.** They start a mock portal in-process (see
  `memory/arcgis-ts_testing.md`). Calls to the real portal (live checks, recording) are run
  only when the human asks, with a read-only token.

## Conventions (merge into "Conventions")

- **Every ArcGIS call carries an explicit identity.** Calls made for a person run with that
  person's token; work with no person (scheduled jobs, post-processing) runs with an app
  token from client credentials. Never a shared user account for people. See
  `memory/arcgis-ts_principles.md`.
- **A login gate requires a `username` and membership in an allowed group**; a token the
  portal accepts is not enough (an app token is accepted and has no user).
- **Gate result:** <check every request | cache per token for `<setting>` = <lifetime>>, decided by
  <who>, <YYYY-MM-DD>, because <reason>. Do not change it without asking. Trade-offs:
  `memory/arcgis-ts_principles.md`.
- *Default:* **secrets by name only.** Tokens, client secrets and passwords live in `.env`
  (git-ignored) or the credential store. Docs and `.env.example` hold names and defaults,
  never values; scripts and logs print no token values; tokens travel in POST bodies or
  headers, not URLs.

## Memory table (add rows)

| File | Holds |
|------|-------|
| `memory/arcgis-ts_principles.md` | identities, login gate, check every request vs cache, user token vs app token, read-only tokens |
| `memory/arcgis-ts_testing.md` | mock-portal testing, record / replay rules |
| `memory/arcgis-ts_docs.md` | Esri doc pages used, recipes: token expiry, app token, errors, full-layer reads |
| `memory/arcgis-ts_env.md` | runtime and toolchain |
