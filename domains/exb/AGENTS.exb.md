# AGENTS.md additions — ArcGIS Experience Builder domain

Merge these items into the matching sections of the widget's `AGENTS.md`, then delete
this file.

## Running (add)

- **Toolchain:** ArcGIS Experience Builder Developer Edition `<version>` at `<exb>`. The
  widget is compiled by the framework's webpack in `<exb>/client`; there is no build
  inside the widget folder. See `memory/exb_env.md`.
- **Working directory:** doc paths are relative to this widget folder; commands run in
  `<exb>/client` (`npm start` = watch build, `npm run build:dev`, `npm run build:prod`,
  `npm run lint`, `npx jest <path to test>`). The builder is served by `npm start` in
  `<exb>/server`.
- **Restart the watch build** after adding a widget folder or an entry file
  (`setting.tsx`, `builder-support.tsx`, an action, an extension) — entries are collected
  once at start-up.
- **Two places to verify:** the setting page in the builder and the widget in the
  launched app are separate bundles. State which one a status refers to; "it builds" is
  neither.
- <who starts the client / server processes and opens the builder: the human, or the agent>.
- Do not publish or deploy the widget, save or publish an experience, or trigger a call
  that sends or edits data without explicit permission from the human.

## Conventions (add)

- **Entry paths are fixed by the framework** — `manifest.json`, `config.json`, `icon.svg`,
  `src/runtime/widget.tsx`, `src/setting/setting.tsx`, the translation folders, and every
  `uri` / `settingUri` in the manifest. Never rename or move them. The folder name must
  equal `manifest.json` `name`.
- **The manifest is the registry.** A message action, data action, extension, published
  message, locale, or `jimu-arcgis` dependency that is not declared there does not exist
  for the framework.
- **Runtime code never imports `jimu-for-builder`**; code shared by runtime and setting
  lives under `src/` outside both folders.
- **Config is immutable.** Change it with `.set` / `.setIn` and hand it to
  `props.onSettingChange({ id: props.id, config })`; never mutate `props.config`.
- **Defaults are applied on read, from one place in `src/config.ts`.** A saved app may
  predate a key, so `props.config` can lack it. `config.json` carries the same default
  for new instances.
- **Nothing secret in `config.json` or widget config** — both are delivered to the browser.
- **Every user-visible string goes through `props.intl.formatMessage`** with its English
  text in that bundle's `translations/default.ts`, and a matching key in every locale
  file listed in `translatedLocales`.
- **Maps SDK modules are imported as `esri/...`** and the manifest declares
  `"dependency": "jimu-arcgis"` (plus `"settingDependency": ["jimu-arcgis"]` when the
  setting page uses them).
- **Read the installed declarations first** (`<exb>/client/**/*.d.ts`,
  `<exb>/client/node_modules/@arcgis/core/interfaces.d.ts`); online "latest" documentation
  may describe a newer SDK than the one this ExB version ships.
- **Nothing but shippable code under `src/`**, no agent docs in `doc/`, and no
  `.ts` / `.tsx` file in a notes folder.
- **This widget folder is the unit.** Its living docs (`AGENTS.md`, `CLAUDE.md`, `agents/`,
  `memory/`) stay in this folder — never at the extension-repo root or in `<exb>/client`.
- **A sibling widget is not documented, indexed, or edited from here**; it is recorded
  only as a collaborator in `memory/project_codebase.md`.
- Another widget is reached only through messages, data source selection, or shared code
  in `widgets/shared-code/` — never by importing from its folder.

## Preferences (add under Conventions; defaults of the human, not rules of ExB)

- **Preference — function components with hooks** for new runtime and setting code.
  Class components only where existing code is one or a framework base class requires it
  (`AbstractMessageAction`, an existing `BaseWidgetSetting` subclass).
- **Preference — mappers and contract types at every boundary.** SDK objects, data
  records, and backend payloads are mapped to plain contract types before they reach a
  component or leave the widget; internal shapes are not leaked into an external
  contract. Child components receive a `formatMessage` function rather than `intl` or the
  widget props.
- **Preference — per-feature requirement folders.** Each feature has a folder
  `<notes dir>/<feature>/` (outside `src/`) with the human's `requirements.md`. Before
  changing code, write or regenerate `requirements-ai.md` (the requirement as understood),
  `instructions-ai.md` (the planned steps), and `progress-ai.md` (a minimal checklist),
  then stop for review. This is the standing request that permits these planning files;
  what stays true after the feature is finished is carried into the living docs.

## Manual (add as its own section; a deliverable the human wants, not a rule of ExB)

`manual/manual.md` is this widget's user manual — how to configure it in the builder and
how to use it in the app — with its pictures in `manual/images/`. It grows gradually: a
capability is written up in the same change that builds or alters it.

- **Markdown is the source of truth for content, the PDF for look.** `manual/manual.pdf`
  is generated from `manual.md` and `images/` with Claude Design. Content is changed in
  `manual.md`, never in the PDF. Style and layout are decided in the PDF, so `manual.md`
  stays plain markdown — headings, numbered steps, tables, images; no HTML, no inline
  styling, no page-layout workarounds. Do not generate or edit the PDF unless asked; after
  changing `manual.md` or an image, say that the PDF is out of date.
- **Written for the user, not the developer**, in <language — English unless the human
  says otherwise>. Two readers, two parts: the app author (**Configuration** — the setting
  page in the builder) and the end user (**Usage** — the widget in the app). No file
  names, code identifiers, config keys, or internal terms. A control is named by its
  label exactly as shown (the text in `translations/default.ts`), in bold.
- **Task-shaped.** One section per capability: when to use it, numbered steps, what the
  user sees when it worked. Every control of the setting page has a row: label, what it
  changes for the end user, default. What the user can run into goes under Troubleshooting.
- **Only what exists.** Planned or broken capabilities are not in the manual; a removed or
  changed one is corrected in the same change. A section written from the code alone,
  before it was seen working in the builder or the app, carries `<!-- unverified -->`
  under its heading until it has been, and is listed in the report.
- **Images** are PNG files in `manual/images/`, named in lowercase kebab-case with the
  prefix `config-` or `use-` (`config-layer-selection.png`), and referenced relatively with
  alt text that says what the picture shows: `![…](images/use-….png)`. Never link an image
  that does not exist and never fabricate one: where a picture is needed, leave
  `<!-- image needed: images/<name>.png — <what it must show> -->` at that spot and list
  it in the report. A screenshot is stale once the UI it shows has changed — flag it.
- **Nothing confidential** in text or screenshots: no secrets, private host names, or real
  customer data.
- The manual is for users, not agents: it is not indexed in `MEMORY.md`, and nothing is
  moved between it and `agents/` or `memory/`. Like every doc it lives beside `src/`.

## Memory / docs (add to the table)

| File | Holds |
|------|-------|
| `memory/exb_docs.md` | ExB and Maps SDK doc links, where the truth lives in the installed SDK, operation maps, recipes |
| `memory/exb_symbols.md` | catalog of `jimu-*` / `esri/*` symbols, manifest properties, and CLI with their gotchas |
| `memory/exb_principles.md` | dictated widget anatomy, what the build decides, runtime vs setting, config and messaging rules, layering map |
| `memory/exb_env.md` | which ExB installation and toolchain to build and run with |
