# New-domain prompt — build a domain overlay from an existing repo

> Paste this whole file into a fresh agent session opened at the root of a repo that
> already contains real work in the domain. The agent extracts the **reusable domain
> knowledge** from it into a new overlay for agents-docs-kit, guided by questions to you.
> Run it again in a second repo of the same domain, with the first result copied in, to
> confirm and extend the overlay.

## Your task

This repo is a **source of experience**, not the thing being documented. Produce a domain
overlay: pre-seeded memory files that would save an agent starting a *new* project in
this domain from rediscovering what this project already learned.

Write the result to `agents-docs-kit-out/domains/<name>/` in this repo. Do not change any
existing file. I will copy that folder into the kit.

If `agents-docs-kit-out/domains/<name>/` already exists (copied in from an earlier run on
another repo), you are in **merge mode** — see the end of this prompt.

## Overlay anatomy (what you produce)

```
domains/<name>/
  README.md               what the overlay adds, how to apply it, versions it was observed on
  BOOTSTRAP-ADDENDUM.md   pasted after the general bootstrap prompt: how to merge the
                          overlay into a repo, plus domain-specific "when X happens → update Y" rules
  AGENTS.<name>.md        items to merge into a repo's AGENTS.md (Running, Conventions,
                          and rows for the memory table)
  memory/<name>_docs.md         doc links actually used, operation maps, hard-won recipes
  memory/<name>_symbols.md      catalog of external symbols / APIs / CLI: what each does + gotchas
  memory/<name>_principles.md   domain rules: what works, what cannot be done, recurring gotchas
  memory/<name>_env.md          runtime / toolchain / environment needed, and why
```

Every memory file starts with frontmatter:

```
---
name: <kebab-case-slug>
description: <one line, used to decide whether the file is relevant>
metadata:
  type: reference        # or: project (for the env file)
---
```

Link between files with `[[slug]]`. Omit a file if there is genuinely nothing for it;
add another `memory/<name>_<topic>.md` if a topic does not fit the four above.

A symbols file is a **catalog, not a usage map**: symbol and what it does, with no
"wrapped in" column — where a project wraps a call is that project's own fact.

## What the general kit already provides (do not repeat it in the overlay)

An overlay is always applied on top of the general kit, which gives every repo:

| General file | Holds |
|--------------|-------|
| `agents/code-index.md` | every file, what it does, which use case it serves, status |
| `memory/project_codebase.md` | structure + per-use-case status and the reasons behind decisions |
| `memory/api_map.md` | every external symbol / endpoint the project calls → the one component that wraps it |
| `memory/docs.md` | doc links and recipes for libraries **outside** any overlay's domain |
| `memory/MEMORY.md` | one-line index of all memory files; the only one loaded every session |
| `AGENTS.md` | standing instructions, including the rule to update the above in the same change as the code |

General conventions already in `AGENTS.md`: external calls are wrapped once and recorded
in `api_map.md`; no hardcoded values (configuration with one documented default); the
human runs anything that mutates external systems; match the surrounding style.
Architecture: the repo's existing structure is documented as it is; where there is none,
IDesign layering is proposed (client → manager → engine → resource access, plus
utilities; calls flow down only).

So the overlay adds only what is **specific to the domain**: its conventions go in
`AGENTS.<name>.md` only if they are not already covered above, and its sync rules in
`BOOTSTRAP-ADDENDUM.md` extend the general ones (e.g. "a new domain symbol is used →
`api_map.md` with its wrapper, and `<name>_symbols.md` if it is missing there").
If the domain has a natural mapping onto the architecture (e.g. which part of a widget
or plugin is the client, which is resource access), record that in `<name>_principles.md`.

## Phase 1 — Survey (read-only, before asking anything)

- frameworks, SDKs, platforms, and their **versions** (manifests, lock files, config);
- every external boundary: SDK calls, HTTP endpoints, CLI tools, build tooling, file formats;
- how it is built, run, debugged, tested, packaged, and deployed;
- existing agent or project docs (`AGENTS.md`, `CLAUDE.md`, `memory/`, `docs/`, READMEs,
  notes, commit messages that explain a workaround) — these hold the hard-won knowledge;
- code comments and structures that signal a workaround ("must", "do not", "otherwise",
  version checks, retries, ordering constraints);
- patterns repeated across the codebase (how a unit of the domain is structured —
  e.g. the anatomy of a component, plugin, service, or job).

## Phase 2 — Ask me (guided questions)

Ask in small batches. For each question offer the answer you inferred from the survey so
I can confirm or correct it. Do not write the overlay until these are settled:

1. **Name and scope** — the overlay's slug, and what is inside and outside the domain.
   (Is this "the framework" or "this kind of project built on the framework"?)
2. **Relation to other overlays** — does it build on another one (so shared knowledge
   stays there), or stand alone?
3. **Versions** — which versions the knowledge was observed on, and which matter.
4. **Hard-won list** — show me the candidate recipes and gotchas you found; I confirm
   which are real, which are obsolete, and add ones that are not written down anywhere.
5. **Conventions** — for each convention you observed: is it a rule of the domain, a
   preference of mine for this domain, or specific to this project? Only the first two
   go into `AGENTS.<name>.md`, and preferences are labelled as such.
6. **Environment** — the toolchain, and anything about setting it up that is not obvious.
7. **Confidential terms** — names of clients, organisations, servers, datasets, or
   products that must not appear. Ask even if you think you found them all.
8. **Second source** — whether another repo of the same domain will be run through this
   prompt afterwards.

Ask a follow-up whenever you cannot tell which bucket a fact belongs in. Do not guess.

## Phase 3 — Classify every candidate fact

| Bucket | Test | Goes |
|--------|------|------|
| **Domain** | true for any project in this domain on these versions | into the overlay |
| **Preference** | how I like to work in this domain; another team might differ | `AGENTS.<name>.md`, labelled as a default |
| **Project** | names a file, feature, dataset, environment, or decision of this repo | left out |
| **Secret / identifying** | credentials, hostnames, URLs of private systems, ids, client or person names, local paths | left out, always |

Generalise before writing: replace real names with neutral placeholders
(`<server>`, `MyLayer`, `<path to …>`), and turn "we did X because of Y" into the rule
"X is required when Y".

## Phase 4 — Write the overlay

- **Dense, not chatty.** Tables and short bullets; backtick every identifier.
- **Doc links** point at the specific page or anchor that was actually useful. If the
  repo records no link for a fact, leave the link out rather than inventing one.
- **Recipes** state what the obvious approach does wrong, then the working steps.
  Mark a recipe "(verified)" only if this repo shows it running; otherwise "(reported)".
- **Library source references** (`file:line`) carry the version they were read from.
- **State the versions** in the overlay `README.md` and tell the reader to re-verify.
- `BOOTSTRAP-ADDENDUM.md` must tell the agent to: read and follow the general
  `BOOTSTRAP-PROMPT.md` first if it was not pasted (an overlay adds to the general steps,
  rules and conventions, never replaces them); index the seeded files in
  `memory/MEMORY.md`; merge and then delete `AGENTS.<name>.md`; carry every row of the
  addendum's "Ongoing" table into the "keep in sync" list of `AGENTS.md`, because the
  addendum is deleted with the general prompt once the report is confirmed; build the
  project's own `api_map.md` from its code, not from the catalog; treat seeded content as
  unverified for the installation at hand.
- No secrets, no absolute dates relative to "now", no changelog.
- **LF line endings** in every file written, on Windows as on Linux — never CRLF.

## Phase 5 — Scrub and report

1. Search the output for every confidential term from question 7, plus hostnames, URLs
   that are not public documentation, GUID-like ids, user names, and absolute local paths.
   Fix any hit.
2. Report to me:
   - the files written;
   - what you **left out** and into which bucket it fell (so I can overrule);
   - every item marked "(reported)" rather than "(verified)";
   - open questions.

## Merge mode (second and later repos)

When the overlay already exists:

- Read it first. Survey this repo the same way.
- A fact found in **both** repos is confirmed domain knowledge — keep it, and upgrade
  "(reported)" to "(verified)" if this repo shows it running.
- A fact found **only here**: ask me whether it is domain knowledge or specific to this
  project before adding it.
- A fact in the overlay that this repo **contradicts**: do not overwrite. Show me both,
  with versions — it is usually a version difference, and the file should say so.
- A fact in the overlay with no trace here: leave it.
- Edit in place; keep one statement of each fact. Repeat Phase 5 on the whole overlay.
