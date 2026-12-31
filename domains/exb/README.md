# Domain overlay — ArcGIS Experience Builder (custom widgets, Developer Edition)

Adds Experience Builder (ExB) starting knowledge on top of the general kit, for projects
that build custom widgets (and themes) in an ExB Developer Edition extension repo with
`jimu-core`, `jimu-ui`, `jimu-arcgis`, `jimu-for-builder` and the ArcGIS Maps SDK for
JavaScript.

ExB differs from an ordinary project in one way that shapes everything here: **the
framework dictates the file structure**. Entry files are found by fixed path, capabilities
are derived from which files exist, and a widget cannot be built outside the framework's
`client/` folder. The general kit assumes a repo it can describe freely; this overlay
tells the agent what is fixed, where the living docs fit inside that structure, and what
is expensive to rediscover.

## The unit is one widget

The living docs are kept **per widget**: each `widgets/<widget>/` folder gets its own
complete set, and is treated as "the repo" by the general prompt.

```
<exb>/client/<extension repo>/          manifest.json  ("type": "exb-web-extension-repo")
  widgets/<widget>/
    manifest.json  config.json  icon.svg  src/…  tests/     ← dictated by the framework
    AGENTS.md  CLAUDE.md (only "@AGENTS.md")                ← living docs (never shipped)
    agents/code-index.md
    .agents/skills/  .claude/  tools/link-claude-skill.mjs  ← skills and their linker (never shipped)
    memory/MEMORY.md  project_codebase.md  api_map.md  docs.md  exb_*.md
    manual/manual.md  images/  (manual.pdf, generated)      ← user manual (never shipped)
```

The seeded `exb_*.md` files are therefore repeated in every widget. That is accepted: a
widget folder stays self-describing when it is copied to another repo.

## What it adds

| File | Holds |
|------|-------|
| `BOOTSTRAP-ADDENDUM.md` | paste after the general bootstrap prompt — the per-widget unit, how each general file is shaped for a widget, extra sync rules |
| `AGENTS.exb.md` | sections to merge into the widget's `AGENTS.md` (running, conventions, labelled preferences) |
| `memory/exb_docs.md` | doc links actually used, where the truth lives in the installed SDK, operation maps, recipes |
| `memory/exb_symbols.md` | catalog of `jimu-*` / `esri/*` symbols, manifest properties, CLI: what each does and its gotchas |
| `memory/exb_principles.md` | the mandatory widget anatomy, what the build decides, runtime vs setting, config and messaging rules, layering map, what cannot be done |
| `memory/exb_env.md` | which ExB installation and toolchain to build and run with, and why |
| `manual/manual.md`, `manual/images/` | skeleton of the widget's user manual: configuration for the app author, usage for the end user |

## How to apply

For each widget that should carry living docs:

1. Copy the contents of `general/` into `widgets/<widget>/` (not into the extension-repo
   root and not into `<exb>/client`).
2. Copy `domains/exb/memory/*` into `widgets/<widget>/memory/`, `domains/exb/manual/` to
   `widgets/<widget>/manual/`, and `AGENTS.exb.md` and `BOOTSTRAP-ADDENDUM.md` into
   `widgets/<widget>/`.
3. Open an agent session at `widgets/<widget>/` and paste `BOOTSTRAP-PROMPT.md` followed
   by `BOOTSTRAP-ADDENDUM.md`.

`init exb <path to widgets/<widget>>`, run from the kit root, does steps 1–2 for one widget.

A session opened higher up (extension-repo root or `<exb>/client`) does not load a
widget's `AGENTS.md` automatically; the addendum tells the agent to read it first.

## The user manual

Each widget carries a manual for the people who use it, built up gradually as capabilities
are finished: `manual/manual.md`, with screenshots in `manual/images/`.

- **The markdown is the source of truth for content.** It is plain and unstyled, written
  for the app author (configuration in the builder) and the end user (usage in the app).
- **The PDF is the source of truth for look.** `manual/manual.pdf` is generated from the
  markdown and the images with Claude Design; nobody edits its content by hand. The agent
  keeps the markdown current and says when the PDF is out of date; it does not generate it
  unless asked.
- A picture that does not exist yet is not linked: the markdown holds an
  `<!-- image needed: … -->` comment at that spot, and the agent lists it in its report.

The rules are the "Manual" section of `AGENTS.exb.md`; the sync rules are rows of the
addendum's "Ongoing" table. Both end up in the widget's `AGENTS.md`.

## How it relates to the general files

- `memory/api_map.md` stays the single map of what **this widget** calls and where it is
  wrapped. `exb_symbols.md` is a reference catalog: when the widget starts using a symbol,
  its row is added to `api_map.md` with the wrapper filled in.
- `memory/docs.md` stays for libraries outside ExB (a backend API, an npm package the
  widget adds). ExB and Maps SDK links and recipes go in `exb_docs.md`.
- The general architecture stance still holds, but only **below** the framework's entry
  files: their paths cannot be moved to fit a layering. The mapping is in
  `exb_principles.md`.

## Versions

Observed on **ArcGIS Experience Builder Developer Edition 1.17.0** (ArcGIS Maps SDK for
JavaScript 4.32, React function and class components, `seamless-immutable` config).
Structural facts were read from that version's build scripts and type declarations;
source references carry the version. Recipes are marked "(verified)" only where the
source project showed them running, otherwise "(reported)". Verify against the installed
version before relying on any of it, and correct the file when it differs.

Not covered: Utility Network tracing, custom themes beyond their file anatomy, data
actions, extensions, version managers, deployment to a portal. Add them when a project
supplies real experience.
