# AGENTS.md — <project-name>

Guidance for AI agents working in this repo. Keep changes small and consistent with the
existing structure; let the human run anything that mutates an external system.

<!-- Placeholders in <angle brackets> are filled in by the agent on the first run
     (see BOOTSTRAP-PROMPT.md) and confirmed by the human. Delete this comment after. -->

## What this project is

<Two or three sentences: what the tool/service does, for whom, against which external
systems.>

## Running

- **Runtime / toolchain:** <interpreter, SDK or environment to use, and why this one>.
- **Working directory:** <e.g. run from the project root so the config file is found>.
- **How flows are launched:** <CLI command / entry files / IDE run configs>.
- **Tests:** <command, or "none yet">.
- Do not run code that mutates external systems (databases, servers, cloud resources,
  sent messages) without explicit permission from the human.

## Architecture

<The layering / packaging rule in one paragraph, and the direction calls are allowed to
flow. If the repo had no architecture, this is IDesign layering — see below.>

```
<path>            <layer / role>
<path>            <layer / role>
```

**Where things go:** <new entry point → …; new use case → …; new way to reach an external
resource → …>.

<!-- IDesign default (keep this block only if the project uses it; otherwise replace the
     section with the repo's own architecture):

Volatility-based layering, kept lightweight. Calls flow down only:
client → manager → engine → resource access; utilities are callable from any layer.

  <entry files>        Clients (Who)  — thin: load config, wire components, call a manager
  <path>/manager/      Managers (What) — one public method = one use case
  <path>/engine/       Engines (How)   — shared business rules; add only when one is shared
  <path>/access/       ResourceAccess  — atomic, one resource per file, no business logic
  <path>/<utility>     Utility         — config, logging, security

Where things go: new caller → Client; new use-case sequence → Manager method; new shared
rule → Engine; new way to reach a resource → access component. Managers don't call
managers; engines don't call engines; nothing calls up.
-->

## Conventions

- **No hardcoded paths/values** — use env vars / config, with one documented default.
- **External calls live in one place** — each external symbol/endpoint is wrapped once
  and recorded in `memory/api_map.md`.
- Match the surrounding code's style.
- <project-specific conventions>

## Configuration

| Var | Used by | Purpose |
|-----|---------|---------|
| `<VAR>` | `<file / function>` | <purpose (default `<value>`)> |

Never write secret values into any doc — names and defaults only.

## Memory / docs — keep in sync

Read `memory/MEMORY.md` first, every session. Detailed references:

| File | Holds |
|------|-------|
| `agents/code-index.md` | every file, what it does, which use case it serves, status |
| `memory/project_codebase.md` | structure + per-use-case status and the reasons behind decisions |
| `memory/api_map.md` | every external SDK symbol / endpoint / query → the component that wraps it |
| `memory/docs.md` | official doc links, operation maps, hard-won verified recipes |

**These are part of the definition of done.** Update them in the same change as the code:

- file added/removed/renamed or responsibility changed → `code-index.md`, `project_codebase.md`
- use case started / finished / verified / broken → status in both
- new external symbol or endpoint called → `api_map.md`
- looked something up in docs or library source → `docs.md`
- something was hard to figure out → a recipe note in `docs.md`, linked from `api_map.md`
- config or dependency changed → the tables in `code-index.md`, `project_codebase.md`,
  this file, and the example config file
- new memory file → one line in `MEMORY.md`

Rules: edit in place (no changelogs — git has the history); delete what is no longer
true; mark status honestly (written ≠ run ≠ verified); record *why*, not only *what*;
absolute dates only. If code and docs disagree, the code wins — fix the doc.
