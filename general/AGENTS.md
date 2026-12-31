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
- **LF line endings** — every file an agent writes ends its lines with LF, on Windows as
  on Linux, never CRLF; these docs included. An existing CRLF file is reported, not
  converted as a side effect of another change.
- <project-specific conventions>

## Configuration

| Var | Used by | Purpose |
|-----|---------|---------|
| `<VAR>` | `<file / function>` | <purpose (default `<value>`)> |

Never write secret values into any doc — names and defaults only.

## Skills

Skills are kept in `.agents/skills/<name>/SKILL.md`, shared by every agent. Claude Code
reads `.claude/skills/`, which holds only generated links that git ignores: edit and add
skills under `.agents/skills/`, never through `.claude/`. After a fresh clone or a new
skill, run `node tools/link-claude-skill.mjs` (any OS, safe to repeat; it stops rather
than replace something else).

After removing or renaming a skill, delete its old link in `.claude/skills/` by hand.

| Skill | Use when |
|-------|----------|
| `<name>` | <task that should trigger it> |

## Memory / docs — keep in sync

Read `memory/MEMORY.md` first, every session. The human's own instructions and
requirements: <paths, or "none"> — follow them; do not move or rewrite them.
Detailed references:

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
- skill added/removed → the Skills table in this file, then run the link script
- planned item done, or a new one appears → "What's Next" in `code-index.md`

Rules for these files:

- **Edit in place** — no changelogs, git has the history; delete what is no longer true.
- **Keep each file's shape** — its sections, tables and columns stay as they are; new
  facts go into the existing row or section.
- **Dense, not chatty** — tables and short bullets; every path, class, method, config key
  and literal value in backticks.
- **Honest status** — written ≠ run ≠ verified; never upgrade a status without evidence.
- **Record *why***, not only *what*. Absolute dates only (`2026-01-31`).
- **Recipes** in `docs.md` — bold title, "(verified)" only if it was run and observed;
  what the obvious approach does wrong, then the working steps, numbered.
- **A new memory file** holds one topic and has the same frontmatter as the existing ones
  (`name`, `description`, `metadata.type`); link files with `[[name]]`. Typical ones:
  `runtime.md`, `working_preferences.md`, `<topic>_principles.md`, `<topic>_inventory.md`.
- **No other planning or analysis documents** unless the human asks for them.
- **No `*-ai.md` files** (`requirements-ai.md`, `instructions-ai.md`, `progress-ai.md`, …):
  these docs replace them, even where an older instruction asks for them. If one turns up,
  move what is still true here: requirement and reasons → `project_codebase.md`, status →
  `code-index.md` and `project_codebase.md`, recipes → `docs.md`, open steps → "What's Next".
  Then delete it, asking first if git does not hold its current content. The human's
  `requirements.md` stays.
- **The code wins.** Before relying on a file, function or flag named in these docs, check
  it still exists; a mismatch means fix the doc.
