# Bootstrap addendum — ArcGIS Experience Builder domain

> Paste this after the general `BOOTSTRAP-PROMPT.md`. It applies in addition to it, and
> where the two differ about *where things are*, this one wins.
> If the general prompt was not pasted in this session, read `BOOTSTRAP-PROMPT.md` (copied
> next to this file) and follow it first: every general step, rule and convention holds
> here too. Merging `AGENTS.exb.md` adds to `AGENTS.md`; it replaces nothing in it.

This is an ArcGIS Experience Builder (ExB) custom widget. Four pre-seeded memory files
were copied into `memory/`: `exb_docs.md`, `exb_symbols.md`, `exb_principles.md`,
`exb_env.md`. Read `exb_principles.md` before the survey — it lists the structure the
framework dictates.

## The unit is this widget folder

- Wherever the general prompt says "the repo" or "repo root", read **this widget folder**
  (`<extension repo>/widgets/<widget>/`, the one holding the widget's `manifest.json`).
  All doc paths are relative to it.
- Do not create living docs at the extension-repo root or in `<exb>/client`. Do not
  document, index, or edit a sibling widget; record it only as a collaborator (see below).
- The toolchain is **outside** the unit: build, lint, and test commands run in
  `<exb>/client`, the builder is served from `<exb>/server`. Record both in `exb_env.md`.
- If the session was opened above the widget folder, read `widgets/<widget>/AGENTS.md` and
  `widgets/<widget>/memory/MEMORY.md` before touching that widget.
- That instruction disappears with this addendum, and sessions are usually opened at the
  extension-repo root, where per-widget docs keep nothing. The general prompt's
  `CLAUDE.md` pointer therefore goes **in the widget folder** — it is what lets a
  root-level session find this widget's docs.
- A theme folder (`themes/<theme>/`) is a unit in the same way; its anatomy is in
  `exb_principles.md`.

## The structure is dictated — document it, never reshape it

The framework finds entry files by fixed path and derives capabilities from which files
exist. In the survey, read in this order: `manifest.json` → `config.json` and
`src/config.ts` → `src/runtime/widget.tsx` → `src/setting/setting.tsx` → every `uri` /
`settingUri` named in the manifest → everything else under `src/` → `tests/`.

- Never rename or move a file listed as dictated in `exb_principles.md`, and never propose
  it in the report.
- The general prompt's architecture step applies **only below the entry files**. If the
  code under `src/` already has a recognisable structure, document it. If it has none,
  propose the IDesign mapping from `exb_principles.md` and wait for my confirmation.
- Docs live beside `src/`, never inside it and never in `doc/` (both can be copied into
  build output). Do not put a `.ts` / `.tsx` file in any doc or notes folder.

## First run — in addition to the general steps

1. **Index the seeded files.** Add one line per `exb_*.md` file to `memory/MEMORY.md`.
   When migrating existing notes (general step 2), framework and Maps SDK behaviour goes
   into the matching `exb_*.md` file — only if it is missing there; a contradiction with
   the seeded text is shown to me, not overwritten. Widget facts go to
   `project_codebase.md` / `api_map.md`; libraries outside ExB to `docs.md`.
2. **Merge `AGENTS.exb.md`** into `AGENTS.md` (its "Running", "Conventions", and memory
   table items go into the matching sections; preferences keep their "Preference" label;
   "Manual" becomes a section of its own), fill in its placeholders, then delete
   `AGENTS.exb.md`.
3. **Carry the "Ongoing" table at the end of this addendum into `AGENTS.md`**: one bullet
   per row in its "keep in sync" list, nothing dropped or summarised away. This addendum is
   deleted together with `BOOTSTRAP-PROMPT.md` (general step 9), and after that `AGENTS.md`
   is the only place these rules live.
4. **Fill in `exb_env.md`** with the actual ExB installation, its version (from
   `<exb>/version.json`), the Maps SDK version, and how the extension repo is linked into
   `client/`. Ask me for anything not discoverable. Never write a credential or a private
   host name; a local install path belongs only in this file.
5. **Build `memory/api_map.md` from the code**, not from the catalog: list only what this
   widget actually calls, each with its wrapper. Use `exb_symbols.md` to fill in the
   "What it does" column and gotchas.
6. **Treat the seeded content as unverified for this installation.** It was observed on
   ExB Developer Edition 1.17.0 with Maps SDK 4.32. Compare `manifest.json` `exbVersion`
   and `<exb>/version.json` with that; references into `<exb>/client` source are
   version-specific — re-check them before quoting.
7. **Start the manual.** `manual/manual.md` and `manual/images/` were copied in as a
   skeleton; the rules are the "Manual" section now in `AGENTS.md`. If a manual or user
   guide already exists elsewhere in the widget, show it to me before moving anything.
   Otherwise fill in the title (the widget's label), the purpose, "Before you start", and
   the Configuration tables — one row per control of the setting page, labels from
   `src/setting/translations/default.ts`, defaults from `src/config.ts`. Write a Usage
   section for each use case that is finished, marked `<!-- unverified -->` unless its
   status says it was seen working in the app; leave out what is planned or broken. Mark
   every picture that is needed with the `<!-- image needed: … -->` comment. Remove
   skeleton sections that have nothing to say yet. Do not generate the PDF. In the report:
   the sections written, the unverified ones, and the pictures needed.
8. **Ask me**, in addition to the general questions: which ExB edition and version the
   widget must run on (Developer Edition only, or deployed to Enterprise / Online); which
   locales are required; which other widgets it is expected to work with; how I verify a
   change (builder, published app, tests); the manual's language, and who takes its
   screenshots.

## How each general file is shaped for a widget

### `agents/code-index.md`

- **Project Purpose** — add a line with `name`, `version`, `exbVersion` from the manifest.
- **Architecture** — the dictated skeleton first, then the layering under it.
- **File Map** — one table per area, in this order; omit an area that does not exist:

  | Section | Rows |
  |---------|------|
  | Manifest | one row per manifest property that is set and what it switches on (`dependency`, `settingDependency`, `publishMessages`, `messageActions`, `dataActions`, `extensions`, `translatedLocales`, `properties.*`, `defaultSize`, `urlParameters`) |
  | Runtime — `src/runtime/` | `widget.tsx` first, then components, hooks, mappers, clients |
  | Setting — `src/setting/` | `setting.tsx` first, then its components |
  | Actions / extensions | each class with the manifest entry that registers it, its setting file, the message types it accepts |
  | Shared — `src/` outside runtime and setting | `config.ts`, contracts, utilities used by both bundles |
  | Translations | per bundle: `default.ts` key count, locale files present |
  | Tests | file → what it covers, and whether it has been run |

- **Safety notes** — every outbound call that changes something (a backend POST, an edit
  to a feature service, a message that triggers another widget's action), and anything
  that patches a global (`window.fetch`, prototypes) with how it is restored.
- **Configuration** — one table for *everything that configures the widget*, with a
  `Kind` column: `config` (a key of `Config` — give the default and the setting control
  that writes it), `widget JSON` (`useMapWidgetIds`, `useDataSources`), `action config`,
  `manifest`, `URL parameter`.
- **Run / tooling** — commands and their working directory (`<exb>/client`), what forces a
  restart of the watch build, how the builder and the app are opened.
- **Dependencies** — framework packages actually imported (`jimu-core`, `jimu-ui`,
  `jimu-arcgis`, `jimu-for-builder`, `jimu-theme`, `esri/*`) with the ExB and Maps SDK
  versions; npm packages the widget adds through its own `package.json`.

### `memory/project_codebase.md`

- A **use case** is something an end user or an app author can do with the widget.
  Give each the bundle it lives in (runtime / setting / action) and three separate
  statuses where they differ: builds · seen in the builder · verified in the app.
- Add a **Collaborators** section: other widgets this one expects, named by widget
  `name`, with the channel (message type published or consumed, shared data source
  selection, a Map widget chosen in settings) and what breaks without them.
- Add a **Messages and actions** table when the manifest declares any:
  `Direction` · `Message type / action` · `Declared in manifest as` · `Handled in`.

### `memory/api_map.md`

One section each, as needed: `jimu-core` (managers, data sources, messages, session,
store), `jimu-arcgis` (map views), `esri/*` (Maps SDK classes and their queries), setting
components that **write widget JSON** (`MapWidgetSelector`, `DataSourceSelector`,
`FieldSelector`), HTTP endpoints, and browser APIs that need permission or touch global
state (`window.location`, clipboard, media devices, patched globals). Do not list
presentational `jimu-ui` components (`Button`, `TextInput`, …) or React itself.

### `AGENTS.md`

- **Running** comes from `exb_env.md`.
- **Configuration** is the same table as in the code index. `config.json` is delivered
  to the browser: names and defaults only, and never a secret in the file itself.

## Ongoing — in addition to the general rule

Carried into `AGENTS.md` in first-run step 3; this table leaves the folder with the addendum.

| When this happens | Update |
|-------------------|--------|
| `manifest.json` changed (any property) | Manifest table in `code-index.md`; `project_codebase.md` if a capability, message, or locale changed |
| A key is added to, removed from, or re-defaulted in `Config` | in the same change: `src/config.ts` (type + the one default), `config.json`, the setting control, both translation dictionaries if it has a label; then the Configuration tables |
| A user-visible string is added or changed | `translations/default.ts` of the bundle that shows it **and** every locale file listed in `translatedLocales`; Translations table |
| A locale is added | `translatedLocales`, one file per bundle, Translations table |
| A new `jimu-*` / `esri/*` symbol or endpoint is used | `api_map.md` (with wrapper); add it to `exb_symbols.md` if it is missing or its gotcha is new |
| A message is published or consumed, or an action / extension is added | `manifest.json`, the Messages and actions table, Collaborators |
| An entry file is added (`setting.tsx`, `builder-support.tsx`, an action, an extension) | File Map; note in the report that the watch build must be restarted |
| A URL parameter is read or added | Configuration table (`Kind` = URL parameter) |
| An ExB doc page, storybook page, or a file under `<exb>/client` was consulted | `exb_docs.md` (link, or `path:line` with the ExB version) |
| A seeded recipe or fact turns out wrong on this version | correct it in place, note the version, and tell me — the same file exists in sibling widgets and in the kit |
| A framework rule is learned (what the builder, the build, or a manifest flag can / cannot do) | `exb_principles.md` |
| The widget is moved to another ExB version | `exbVersion` in the manifest, `exb_env.md`, then re-verify every "(verified)" mark that depends on the framework |
| A use case was seen working in the builder or the app | its status in `code-index.md` and `project_codebase.md` — say which of the two it was seen in |
| A capability the end user can see is added, changed, or removed | its Usage section in `manual/manual.md`; `<!-- unverified -->` until it was seen working in the app |
| A control of the setting page is added, removed, relabelled, or re-defaulted | its row in the Configuration tables of `manual/manual.md` |
| A user-visible label or message changes | every mention of it in `manual/manual.md`; flag each image in `manual/images/` that shows the old text |
| `manual/manual.md` or an image in `manual/images/` changed | tell me `manual/manual.pdf` is out of date — do not regenerate it unless asked |
