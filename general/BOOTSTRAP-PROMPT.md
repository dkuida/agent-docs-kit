# Bootstrap prompt — living project docs

> Paste this whole file into a fresh agent session opened at the root of the repo.
> It sets up, and then keeps maintaining, four "living" reference files plus an index.
> Skeletons for every file ship alongside this prompt (`agents/`, `memory/`, `AGENTS.md`,
> `CLAUDE.md`, `.agents/`, `tools/`); if they are already in the repo, fill them in
> instead of recreating them.
> If a domain overlay was copied in as well, paste its `BOOTSTRAP-ADDENDUM.md` after this.

## Your task

Create and then **keep in sync, as the project goes on**, the files below. They exist so
that any future agent session can get oriented in a minute without re-reading the whole
codebase, and so that hard-won knowledge about external libraries is never rediscovered
twice.

| File | Answers the question | Type |
|------|----------------------|------|
| `agents/code-index.md` | "What is every file, what does it do, which use case does it serve?" | file-by-file quick reference |
| `memory/project_codebase.md` | "What is the structure and what works right now?" | narrative state + use-case status |
| `memory/api_map.md` | "Which external symbol/endpoint do we call, and where is it wrapped?" | external API → our code map |
| `memory/docs.md` | "Where is the official documentation, and what did we learn the hard way?" | doc links + verified recipes |
| `memory/MEMORY.md` | "Which memory files exist?" | one-line-per-file index |
| `AGENTS.md` | "How must an agent work in this repo?" | standing instructions |
| `CLAUDE.md` | "How does Claude Code find `AGENTS.md`?" | one line: `@AGENTS.md` |

## Step 1 — First run (do this now)

1. **Survey the repo** before writing anything:
   - entry points (CLI commands, `main` functions, scripts, server start-up, scheduled jobs);
   - package / module layout and the direction dependencies flow;
   - configuration (env files, settings modules, config files, how values are read);
   - dependency manifests (`pyproject.toml`, `requirements*.txt`, `package.json`,
     `*.csproj`, `go.mod`, `pom.xml`, …) plus what is actually imported;
   - every place the code talks to something external (HTTP calls, SDK clients, database
     drivers, message queues, subprocess / CLI, special file formats);
   - how it is built, run, and tested;
   - docs that already exist for agents or humans: `AGENTS.md`, `CLAUDE.md`, `memory/`,
     notes or requirements folders, `.cursorrules`, `.github/copilot-instructions.md`,
     READMEs, ADRs.
2. **Existing notes and instruction files** — sort them before writing anything new:
   - **Notes that are memory** (an earlier agent's or human's notes on the code, the
     libraries, or what was learned): replace stubs copied from another project; move
     every fact into the kit file that owns it (the table above decides), keeping one
     statement of each fact. A fact that contradicts code or another note is shown to me,
     not silently resolved. Then delete the migrated files and list them in the report —
     git keeps them. A file git does not hold in its current form (untracked, ignored, or
     with uncommitted changes) is deleted only after I agree.
   - **AI planning files** (`*-ai.md`: `requirements-ai.md`, `instructions-ai.md`,
     `progress-ai.md`, … in any folder, ignored ones included): the kit replaces them.
     Migrate what is still true, checked against the code, then delete them as above:

     | Found in | Goes to |
     |----------|---------|
     | `requirements-ai.md` — the requirement as understood | the use case's bullet in `memory/project_codebase.md`; an interpretation the human's own requirements do not confirm is an open question in the report |
     | `instructions-ai.md` — planned steps | reasons and design decisions → `memory/project_codebase.md`; library facts and recipes → `memory/docs.md` or the overlay's file; steps not done yet → "What's Next" in `agents/code-index.md`; finished steps are dropped |
     | `progress-ai.md` — checklist | use-case status in `code-index.md` and `project_codebase.md`, from the code and not from the tick; open items → "What's Next" |
     | any other `*-ai.md` | the file that owns each fact (the table above) |

     The human's `requirements.md` next to them stays, and wins where they differ.
   - **The human's own instructions and requirements** (an existing `CLAUDE.md`,
     `instructions.md`, `requirements.md`, rule files for other tools): do not move,
     rewrite, or copy them. Link them from `AGENTS.md` and follow them. If one conflicts
     with this prompt, ask me. Report references in them that no longer resolve. One
     exception needs no question: a rule there to write `*-ai.md` files is superseded by
     this kit. Do not follow it, and quote it in the report so I can remove it.
3. **Make the instructions findable.** Claude Code loads `CLAUDE.md`, not `AGENTS.md`:
   keep the shipped `CLAUDE.md` (only `@AGENTS.md`) next to `AGENTS.md`, or, if a
   `CLAUDE.md` already existed, add the line `@AGENTS.md` to it and change nothing else.
   When the docs live below the folder sessions are opened in (a package or plugin of a
   larger repo), this nested `CLAUDE.md` is what makes Claude Code load them when it works
   on files there. Add the equivalent for any other agent I use that does not read
   `AGENTS.md`.

   **Skills** live in `.agents/skills/<name>/` and are linked into `.claude/skills/` for
   Claude Code. If the repo has real skill folders in `.claude/skills/`, propose moving
   them to `.agents/skills/` (`git mv` when tracked) and do it once I agree. Then run
   `node tools/link-claude-skill.mjs` and fill in the Skills table in `AGENTS.md`. If the
   script refuses a path, report it; do not delete what is there. If the repo already
   links its skills with a script of its own, keep that one, delete the shipped one, and
   correct the Skills section to match.
   If the repo has a `package.json`, propose the command as its `postinstall` script.
4. **Architecture.**
   - If the repo already has a recognisable architecture, **document it as it is**. Do
     not restructure. You may note in your report where IDesign layering would differ.
   - If it has none (new or unstructured project), **propose IDesign layering** (see
     below) and wait for my confirmation before recording it as the rule.
5. **Fill in the skeletons** with what is actually there. Never invent: if something is
   unknown, write `TBD` or leave the row out. Mark status honestly
   (`Done` / `Working` / `WIP` / `Not started` / `Broken`) — and only call something
   "verified" if it was actually run and observed.
6. **Rename nothing in the code** and change no behaviour. This step is documentation only.
7. **Fill in the placeholders in `AGENTS.md`** (project description, how to run,
   architecture, conventions, env-var table) from the survey. Ask me about anything you
   cannot determine from the code — especially the runtime / toolchain to use and which
   operations are destructive or touch external systems.
8. Report back: what you wrote, which existing files you migrated and deleted, broken
   references found in the human's files, and a short list of open questions.
9. **When I have confirmed the report** and the open questions are settled, delete
   `BOOTSTRAP-PROMPT.md` — and an overlay's `BOOTSTRAP-ADDENDUM.md`, if one was pasted —
   from the repo. Not before: until then they are the reference for what is still open.
   First check that `AGENTS.md` holds the Step 2 rule and the style rules below, because
   after this it is the only copy in the repo; the kit keeps the originals.

### IDesign layering (the default when the repo has no architecture)

Volatility-based decomposition (Juval Löwy, *Righting Software*). Components are grouped
by what is likely to change, in closed layers:

```
Client          Who   — entry points; thin: load config, wire components, call a manager
Manager         What  — one public method = one use case; orchestrates the sequence
Engine          How   — a business rule / algorithm, reusable across managers (optional)
ResourceAccess  Where — atomic access to one resource; no business logic
Resource              — the database, service, file system, external API itself
Utility               — cross-cutting: config, logging, security; callable from any layer
```

Calls flow **down only**: clients call managers; managers call engines and resource
access; engines call resource access. No calling up, and no sideways calls between
managers or between engines. For a small tool keep it lightweight — one class per file,
no contract/registry split or DI container — and skip the Engine layer until a rule is
actually shared.

**Where things go:** new caller or entry point → Client; new use-case sequence → Manager
method; new shared rule → Engine; new way to reach an external resource → ResourceAccess.

## Step 2 — Ongoing rule (every later session)

Treat these files as part of the definition of done. In the **same change** as the code:

| When this happens | Update |
|-------------------|--------|
| File added / removed / renamed / given a new responsibility | `agents/code-index.md` file map; `memory/project_codebase.md` tree |
| A use case is started, finished, verified, or found broken | status in both `code-index.md` and `project_codebase.md` |
| A new external symbol, endpoint, CLI, or query is called (or moved to another wrapper) | `memory/api_map.md` |
| You looked something up in official docs or library source | `memory/docs.md` (link, or `path:line` for source) |
| Something took real effort to figure out (a gotcha, a non-obvious recipe, a library fact that contradicts intuition) | a **"hard-won" recipe note** in `memory/docs.md`, cross-linked from `api_map.md` |
| Config / env var added, removed, or default changed | config tables in `code-index.md`, `project_codebase.md`, `AGENTS.md`, and the example config file |
| Dependency added / removed | Dependencies table in `code-index.md` |
| A new memory file is created | one line in `memory/MEMORY.md` |
| A skill is added / removed | the Skills table in `AGENTS.md`; run the link script |
| A planned item is done or a new one appears | "What's Next" in `code-index.md` |

At the start of a session read `memory/MEMORY.md`, then the files it points to that are
relevant to the task. Before relying on a file, function, or flag named in these docs,
check it still exists — the code wins over the docs, and a mismatch means fix the doc.

## File specifications

### `agents/code-index.md` — the file map

Terse and tabular. One row per file. Sections, in order:

1. **Project Purpose** — two or three lines, plus numbered planned phases with status.
2. **Architecture** — the layering/call-direction rule in one paragraph and a small
   code-block diagram mapping layers to paths.
3. **File Map** — one table per layer/package. Columns: `File` · what it holds
   (class/functions with the key signatures, including defaults for important parameters)
   · `Status`. Bold the things a reader must not miss.
4. **Safety notes** — one short section per destructive/mutating use case: what exactly
   it touches and what it never touches.
5. **Configuration** — `Variable` · `Used by` · `Purpose` (include the default).
6. **Run / tooling** — runtime, working directory, how flows are launched, tests.
7. **Dependencies** — `Package` · `Why`.
8. **What's Next** — short numbered list.

### `memory/project_codebase.md` — current state

Frontmatter (`name: project-codebase`, `description`, `metadata.type: project`), then:

- **Purpose** — one or two lines.
- **Architecture** — the rule plus an annotated tree: every module with a one-line role.
- **Use-case status** — one bullet per use case: entry point → method, status, and a
  compact description of *how it works* including the non-obvious decisions and **why**
  they were made (the "this was the hard part" notes). Link to the other memory files
  with `[[name]]`.
- **Notes** — operational facts (how to run, safe defaults, known non-bugs).
- **Configuration** — same table as the code index.

Difference from the code index: the code index is a lookup table per *file*; this file is
a narrative per *use case*. Overlap is fine, contradiction is not.

### `memory/api_map.md` — external API → our code

Frontmatter (`name: api-map`, `metadata.type: project`). One section per external
library / service / protocol. Each is a table:

| Symbol / endpoint | Wrapped in | What it does |
|-------------------|-----------|--------------|

- **Symbol** is written the way it is called, with the arguments that matter
  (e.g. `client.search(q, sort=, limit=)`, `POST /admin/generateToken`,
  `SELECT … FROM information_schema.tables`).
- **Wrapped in** is `path/to/file` + `Class.method` — the one place in our code that
  calls it. If a symbol is called from more than one place, that is worth a note.
- Add a **Flow** paragraph after a table when several symbols only make sense in
  sequence (`a → b → c`, with the reason for the order).
- End with **Notes**: auth/token behaviour, TLS settings, rate limits, retries, quirks.

Include everything that crosses the process boundary: SDK calls, REST endpoints, SQL,
subprocess/CLI invocations, special file formats. Do not list the standard library or
purely internal helpers.

### `memory/docs.md` — documentation links + verified recipes

Frontmatter (`name: docs`, `metadata.type: reference`). Group by library, then by topic.
Tables of `Topic` · `URL`. Populate **incrementally** — only links that were actually
used, each landing on the specific page/anchor, not the library home page.

Alongside the link tables, keep the knowledge the docs do *not* give you:

- **Operation maps** — when one logical operation spans layers
  (SDK method ↔ REST endpoint ↔ library source `file:line` ↔ what reverses it).
- **Hard-won recipes** — bold title ending in "(verified)" only if verified; what the
  obvious approach does wrong, then the working steps, numbered.
- **Library facts verified in source** — cite the installed library file and line.
- **Safety facts** — what an operation does and does not delete/modify.

### `memory/MEMORY.md` — index

No frontmatter. One line per memory file:
`- [Title](file.md) — one-line hook saying when to read it`.
Never put content here.

### Other memory files (create when the need appears)

One fact/topic per file, same frontmatter, indexed in `MEMORY.md`. Typical ones:
`runtime.md` (which interpreter / toolchain / environment to run with, and why),
`working_preferences.md` (how the human wants the agent to work — record corrections
with the reason), and domain files (`<topic>_principles.md`, `<topic>_inventory.md`).

## Style rules for all of these files

- **Dense, not chatty.** Tables and short bullets; no introductions or summaries.
- **Precise names.** Backtick every path, class, method, config key, and literal value.
- **Record the why.** A decision without its reason gets undone by the next agent.
- **Status is honest.** Distinguish written / run / verified. Never upgrade a status
  without evidence.
- **No secrets.** Config *names* and defaults only — never values of credentials,
  tokens, or connection strings.
- **Absolute dates** (`2026-01-31`), never "last week".
- **Edit in place.** Update the existing row or bullet; do not append a changelog. Delete
  what is no longer true — git history is the changelog.
- **LF line endings**, on Windows as on Linux — never CRLF, in these files and in anything
  else you write. If git would check them out as CRLF (`core.autocrlf=true` and no
  `.gitattributes` rule covering them), say so in the report and propose the rule
  (`* text=auto eol=lf`); do not change git settings yourself.
- **Do not create other planning/analysis documents** unless I ask for them, and never
  `*-ai.md` files: plans are discussed in the session, and what stays true goes into the
  files above.
