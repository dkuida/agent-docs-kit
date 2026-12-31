# Living project docs for AI coding agents

A small set of markdown files that an AI agent **creates on its first session in a repo
and then keeps in sync as the project goes on**. They give every later session a fast,
accurate picture of the codebase and of everything learned about the external libraries
it uses — without re-reading the code or rediscovering the same gotchas.

```
init  init.cmd       the initializer command — runs init.ps1 (Windows) or init.sh (bash, WSL)
general/            the kit for any software project
domains/
  NEW-DOMAIN-PROMPT.md   builds a new overlay from an existing repo, guided by questions
  arcgis/           overlay: ArcGIS Enterprise / Pro automation (Python)
  exb/              overlay: ArcGIS Experience Builder custom widgets (TypeScript, per widget)
  arcgis-ts/        overlay: Node / TypeScript backends calling ArcGIS Enterprise (REST JS)
  …                 further overlays are added here (frontend, proof-of-concept, …)
```

The **general** kit defines the structure and the rules and ships empty skeletons.
A **domain overlay** is copied on top of it and pre-seeds the memory with knowledge that
is expensive to rediscover in that domain.

## The problem it solves

An agent starts every session with no memory. Without help it either re-reads the
codebase (slow, expensive, and it still misses the reasons behind decisions) or it guesses
(and undoes things that were done deliberately). Three kinds of knowledge are lost most
often:

1. **Where things are** — which file owns which use case, and what state it is in.
2. **Where the outside world is touched** — which SDK call or endpoint is used, and the
   single place in the code that wraps it.
3. **What was hard** — the library behaviour that contradicted the documentation, the
   recipe that took a day to find. The code shows the final answer but not the obvious
   approaches that fail, so the next agent "simplifies" it back into a bug.

Each file below exists to hold exactly one of these, in a form that is cheap to read and
cheap to keep current.

## The files

| File | Question it answers | Shape | Changes when |
|------|---------------------|-------|--------------|
| `agents/code-index.md` | What is every file, and which use case does it serve? | tables, one row per file | a file is added, removed, or changes role |
| `memory/project_codebase.md` | What is the structure, what works, and why is it built this way? | annotated tree + one bullet per use case | a use case changes status or design |
| `memory/api_map.md` | Which external symbol / endpoint do we call, and where is it wrapped? | tables: symbol → wrapper → effect | a new external call appears or moves |
| `memory/docs.md` | Where is the documentation, and what did we learn the hard way? | link tables + verified recipes | something is looked up or figured out |
| `memory/MEMORY.md` | Which memory files exist, and when should I read each? | one line per file | a memory file is added |
| `AGENTS.md` | How must an agent work here? | standing instructions | conventions change |
| `CLAUDE.md` | (makes Claude Code load `AGENTS.md`) | one line: `@AGENTS.md` | never |
| `.agents/skills/` | Which skills does this repo carry? | one folder per skill, with a `SKILL.md` | a skill is added or changed |
| `tools/link-claude-skill.mjs` | (makes Claude Code find the skills) | links `.agents/skills/*` into `.claude/skills/` | never |

### `agents/code-index.md` — the file map

A lookup table. An agent that needs to change a particular use case finds the file, the
method signature, and its status in one read. It also carries the dependency list,
configuration table, run instructions, and "What's Next", so it doubles as the project's
one-page orientation.

*Why a separate file from the codebase memory:* it is organised **per file** and stays
terse, so it can be scanned. It is also the natural place for a human to look.

### `memory/project_codebase.md` — current state, per use case

A narrative. One bullet per use case: entry point → method, status, how it works, and
**why** the non-obvious choices were made. This is where "this was the hard part" lives
at the design level.

*Why it overlaps with the code index:* the index answers "where"; this answers "what
state and why". Reading the index tells you a method exists; reading this tells you not
to replace its two-step logic with one call. Overlap is accepted, contradiction is not.

### `memory/api_map.md` — the boundary map

Every call that leaves the process — SDK symbols, REST endpoints, SQL, CLI — written the
way it is called, next to the one component that wraps it.

*Why:* it makes the "external calls live in one place" rule checkable. Before adding a
call, the agent looks here and reuses the existing wrapper instead of calling the SDK
inline a second time. It also answers "what breaks if this library changes?" without a
code search, and the **Flow** paragraphs record call sequences that only work in a
particular order.

### `memory/docs.md` — links and hard-won recipes

Two things the code cannot hold:

- **Deep links** to the exact documentation page or anchor that was actually used, added
  incrementally. Not a bookmark dump — only what proved relevant.
- **Recipes and verified facts**: what the obvious approach does wrong, the working
  steps, and library facts confirmed by reading the installed source (`file:line`).
  Operation maps tie together SDK method ↔ REST endpoint ↔ library source ↔ what
  reverses the operation.

*Why:* this is the most expensive knowledge to regenerate and the easiest to lose.
A recipe marked "(hard-won, verified)" stops the next session from retrying the
approaches that already failed.

### `memory/MEMORY.md` — the index

One line per memory file with a hook saying when it is relevant. It is the only file
loaded every session; the rest are read on demand. Keeping it content-free keeps the
per-session cost constant as the memory grows.

### Other memory files

One topic per file, added when the need appears: `runtime.md` (which interpreter or
toolchain to run with, and why), `working_preferences.md` (how the human wants the agent
to work, with reasons), and domain files — `<topic>_principles.md` for rules, and
`<topic>_inventory.md` for a running per-item record when work proceeds through a batch,
so the same mistake is not repeated on the next item.

### `AGENTS.md` — what makes it "living"

Most agents read `AGENTS.md` automatically; Claude Code reads `CLAUDE.md`, so the kit
ships a one-line `CLAUDE.md` that imports it. A nested one also lets Claude Code find
docs kept for a sub-folder (a package or plugin) when the session is opened higher up.
The "keep in sync" section of `AGENTS.md` turns the files from a one-off snapshot into
part of the definition of done: the docs are updated in the same change as the code, by
the agent that made the change.

### `.agents/skills/` — one copy of each skill, linked for Claude Code

Skills are kept once, in `.agents/skills/<name>/`, where Codex and other agents find them.
Claude Code reads `.claude/skills/`, so `node tools/link-claude-skill.mjs` links each skill
there. It needs only Node, no packages, and is the same command on every OS.

It makes a directory junction on Windows and a relative symlink elsewhere. Run it after a
fresh clone and after adding a skill. Working links are kept, and anything else already at
the destination stops the script before it changes something. The links are ignored by the
shipped `.claude/.gitignore`, because git would otherwise add a junction's files as a
second copy. `agents/` (without the dot) is separate: it holds the code index.

## Architecture stance

The kit documents whatever architecture a repo already has. When a repo has none, it
proposes **IDesign** layering (volatility-based decomposition: client → manager → engine →
resource access, plus utilities; calls flow down only), kept lightweight for small tools.
IDesign is the default, not a requirement — an existing structure always wins.

## Default conventions

Shipped in `general/AGENTS.md`; a project can remove any of them:

- **External calls wrapped once** — each external symbol / endpoint has one wrapper,
  recorded in `api_map.md`.
- **No hardcoded values** — paths and settings come from configuration with one
  documented default.
- **The human runs mutations** — the agent does not run code that changes external
  systems without explicit permission.
- **Match the surrounding style** — small changes, consistent with what is there.
- **LF line endings** — every file the agent writes uses LF, on Windows as on Linux, never
  CRLF. The kit itself is pinned to LF by `.gitattributes`, and the initializer copies its
  files byte for byte.

## Design rules (what a tool or skill should enforce)

- **One question per file.** If a fact could go in two places, the table above decides.
- **Index is loaded, content is on demand.** Only `MEMORY.md` is always in context.
- **Frontmatter on memory files** (`name`, `description`, `metadata.type`) so a file's
  relevance can be judged from its description alone; `[[name]]` links between them.
- **Dense over readable.** Tables and backticked identifiers; the reader is an agent
  looking something up.
- **Record the why.** A decision without its reason gets undone.
- **Honest status.** Written ≠ run ≠ verified.
- **Edit in place, no changelog.** Git is the history; the docs describe now.
- **Code wins.** A doc that disagrees with the code is a doc bug — verify before relying.
- **No secrets.** Configuration names and defaults only.
- **Populate incrementally.** Skeletons start nearly empty; rows are added when something
  is actually built, called, or looked up.

## How to use

1. Run the initializer from this folder with a kit and a target folder; it asks for
   whichever is left out:

   ```
   init general <repo root>
   init arcgis  <repo root>
   init arcgis-ts <repo root>
   init exb     <extension repo>/widgets/<widget>
   ```

   `general` copies the contents of `general/`; a domain name copies `general/` and then
   that overlay on top. The target is the root of the repo — or the folder an overlay
   names as the unit (for `exb`, each widget folder); it is created when missing. Files
   already there are kept, so an existing `CLAUDE.md` or `AGENTS.md` is never
   overwritten — the bootstrap prompt merges into them.

   The command is the same everywhere: `.\init` in PowerShell runs `init.ps1`, in cmd
   `init.cmd` runs the same script, and `./init` in bash (WSL, Linux, macOS, Git Bash)
   runs `init.sh`. `init -h` lists the kits. By hand, the same result is the contents of
   `general/` plus the copies listed in the overlay's `README.md`.
2. Open an agent session at the target folder and paste `BOOTSTRAP-PROMPT.md` — followed
   by `BOOTSTRAP-ADDENDUM.md` if an overlay was copied.
3. The agent surveys the repo, folds notes that already exist into the kit's files,
   including `*-ai.md` planning files, which the kit replaces (your own instruction and
   requirement files are linked, never rewritten), fills in the
   skeletons and the `AGENTS.md` placeholders, and reports open questions (runtime, which
   operations are destructive, …).
4. Once you have confirmed the report, the agent deletes `BOOTSTRAP-PROMPT.md` and the
   addendum. From then on `AGENTS.md` carries the rule — the overlay's `AGENTS.<name>.md`
   and its ongoing sync rules were merged into it — and no further prompting is needed.

## Domain overlays

An overlay never replaces the general files; it adds to them.

| Overlay | For | Adds |
|---------|-----|------|
| [`domains/arcgis`](domains/arcgis/README.md) | ArcGIS Enterprise / Pro automation with `arcgis`, `arcpy`, admin REST | doc links, data-store operation map, verified recipes, symbol catalog, domain rules, Python-environment note |
| [`domains/arcgis-ts`](domains/arcgis-ts/README.md) | Node / TypeScript backends calling ArcGIS Enterprise with ArcGIS REST JS | auth patterns (user token, app token, API key, login gate, read-only tokens), a question at setup on whether login checks may be cached, REST JS / Enterprise recipes, mock-portal testing and safe record / replay, Esri doc links, toolchain note. REST JS catalog still to come |
| [`domains/exb`](domains/exb/README.md) | ArcGIS Experience Builder custom widgets (Developer Edition) with `jimu-*` and the Maps SDK for JavaScript | per-widget doc layout, user-manual skeleton and rules, dictated widget anatomy and build rules, doc links and where answers live in the installed SDK, operation maps, recipes, symbol catalog, toolchain note |

### Anatomy of an overlay

```
domains/<name>/
  README.md               what it adds and how to apply it
  BOOTSTRAP-ADDENDUM.md   pasted after the general prompt: how to merge, extra sync rules
  AGENTS.<name>.md        sections to merge into the repo's AGENTS.md
  memory/<name>_*.md      pre-seeded memory files (docs, symbols, principles, environment)
  .agents/skills/<skill>/ optional: skills for the domain
```

The initializer copies every file of an overlay except its `README.md`, keeping the folder
layout, so a new overlay that follows this anatomy is picked up without changing a script.

### Building a new overlay

Open an agent session in a repo that already holds real work in the domain and paste
[`domains/NEW-DOMAIN-PROMPT.md`](domains/NEW-DOMAIN-PROMPT.md). The agent surveys the
repo, asks guided questions (scope, versions, which gotchas are real, which conventions
are domain rules versus personal preference, which names are confidential), sorts every
fact into domain / preference / project / secret, and writes the overlay to
`agents-docs-kit-out/domains/<name>/` for copying into this kit. Running it in a second
repo of the same domain, with the first result copied in, confirms what is shared and
questions what appears in only one.

Rules for overlay content:

- **Domain knowledge only** — nothing about a particular project, client, server, or
  dataset. Project facts belong in that project's own `project_codebase.md`.
- **A catalog is not a usage map.** An overlay may list symbols and their gotchas;
  `api_map.md` still records only what the project actually calls.
- **State the versions** the knowledge was observed on, and tell the agent to re-verify.
