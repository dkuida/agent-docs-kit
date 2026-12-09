---
name: exb-principles
description: Domain rules for ArcGIS Experience Builder custom widgets — the file structure the framework dictates, what the build decides from it, runtime vs setting bundles, config, i18n, messaging and map rules, the layering map, and what cannot be done
metadata:
  type: reference
---

Rules for a custom widget in an Experience Builder (ExB) Developer Edition extension repo.
Structural rules were read from the ExB **1.17.0** build scripts and declarations
(`<exb>/client/webpack/webpack-extensions.common.js`, `webpack.common.js`,
`jimu-core/lib/types/manifest.d.ts`); widgets built against them in the source project.
See [[exb-docs]] for links and recipes, [[exb-symbols]] for the calls, [[exb-env]] for
the toolchain.

## Where a widget lives
- An **extension repo** is any direct subfolder of `<exb>/client` whose `manifest.json`
  has `"type": "exb-web-extension-repo"`. It may be a symlink or junction to a git repo
  elsewhere. The build reads only its `widgets/` and `themes/` subfolders.
- Under `widgets/`, **every folder that contains a `manifest.json` is a widget**; folders
  without one are searched recursively, so widgets may be grouped in subfolders. Nothing
  inside a widget folder is searched further.
- Consequence: a folder under `widgets/` that holds a `manifest.json` for any other
  reason is taken for a widget; inside a widget folder a nested one is harmless.
- `widgets/.ignore` (gitignore syntax) excludes widget folders from the build.
- **Folder name must equal `manifest.json` `name`**, and the name must not repeat a
  built-in or already-registered widget — otherwise the build logs an error and silently
  skips the widget.

## Dictated anatomy of a widget

| Path (relative to the widget folder) | Required | What the framework does with it |
|--------------------------------------|----------|---------------------------------|
| `manifest.json` | yes | identity, capabilities, registry of actions / messages / locales / dependencies |
| `src/runtime/widget.tsx` | for a visible widget | runtime entry, default export; missing → `hasMainClass` forced `false` |
| `src/setting/setting.tsx` | for a setting page | builder entry, default export; missing → `hasSettingPage` forced `false` |
| `config.json` | for config | initial config of a new instance; missing → `hasConfig` forced `false` |
| `icon.svg` | expected | widget-list icon (`icon.png` is referenced when there is no `icon.svg`) |
| `src/runtime/translations/default.ts` + `<locale>.js` | for i18n | runtime strings; also the source of the widget's label and description in the widget list |
| `src/setting/translations/default.ts` + `<locale>.js` | for i18n | setting-page strings |
| `src/<uri>.ts` | per `messageActions[].uri` | message action class — **must be `.ts`**; `settingUri` → `src/<settingUri>.tsx` |
| `src/<uri>.ts` or `.tsx` | per `dataActions[].uri`, `extensions[].uri` | data action / extension class; `settingUri` → `.tsx` |
| `src/runtime/builder-support.tsx` | optional | sets `hasBuilderSupportModule` |
| `src/setting/item-setting.tsx`, `src/guide/guide.tsx` or `src/guide/steps.json` | optional | layout-item setting, widget guide |
| `src/runtime/assets/`, `src/setting/assets/` | optional | copied as is |
| `tests/` | optional | Jest tests (tests may also sit beside the source) |
| `package.json` + `package-lock.json` | optional | extra npm dependencies; `npm ci` runs here during `npm install` in `client/` |
| `doc/`, `dist/`, `copy-files.json`, `download-files-filter.js` | optional | copied to output / control what is copied |

Everything else in the folder (other folders, `*.md`) is ignored by the build (verified:
a development build of a widget with `memory/` and a notes folder produced only
`manifest.json`, `config.json`, `icon.svg`, and `dist/runtime/…`, `dist/setting/…`). A theme
folder (`themes/<theme>/`) has `manifest.json`, `variables.json`, `thumbnail.png`,
`style.scss` or `style.ts`, optional `assets/` and `translations/` (reported — read from
the build script, no theme in the source project).

## What the build decides for you
- `properties.hasMainClass`, `hasSettingPage`, `hasConfig` cannot be switched on in the
  manifest alone — the build forces them to `false` when the file is missing.
- Entry points are collected **once, when webpack starts**. A new widget folder or entry
  file is not picked up by a running watch build (reported).
- The widget's label and description per locale are extracted from the translation files
  by a **line-based** read of the keys `_widgetLabel` / `_widgetDescription`: key and
  value must be on one line, value in quotes. `manifest.json` `label` is the fallback.
- A production build made with `IS_DE` set copies each custom widget's whole `src/` and
  `tests/` into the output. Treat everything under `src/` (a README, a data sample) as
  shipped (reported).
- `<exb>/client/tsconfig.json` includes all of `your-extensions/widgets` and excludes only
  `**/*.js`: a stray `.ts` / `.tsx` anywhere in a widget folder joins the IDE's
  TypeScript project and shows up in its errors. The `widgets/*` path alias and that `include` are
  hard-wired to the folder name `your-extensions`.
- `exbVersion` is declarative; the version check is not enforced as of 1.17.0.

## Two bundles: runtime and setting
- `widget.tsx` runs in the app and inside the builder's preview; `setting.tsx` runs only
  in the builder. They are separate entries and are verified separately.
- Runtime code does not import `jimu-for-builder` (builder-only; reported not to be
  available in a published app). Setting code may import runtime-neutral code.
- Code used by both lives under `src/` **outside** `runtime/` and `setting/`
  (`src/config.ts`, `src/common/…`, contracts, utilities).
- Each bundle has its own translation dictionary. An action's setting component uses the
  setting dictionary.
- Runtime props are `AllWidgetProps<IMConfig>`; setting props are
  `AllWidgetSettingProps<IMConfig>`. Child components do not receive `intl` or widget
  props unless they are passed down.

## Config and widget JSON
- `props.config` is an immutable object (`seamless-immutable`). Produce a new one with
  `.set` / `.setIn` / `.merge` and pass it to `props.onSettingChange({ id, config })`.
  Call `.asMutable({ deep: true })` before handing it to code that mutates or spreads deeply.
- **Three things are saved per widget instance, and only one of them is `config`:**
  `config` (the widget's own keys), `useMapWidgetIds` (the Map widget chosen in settings),
  `useDataSources` (data sources the framework must create for the widget). The last two
  are written with the same `onSettingChange` call, as top-level properties.
- A data source the widget reads is listed in `useDataSources`, even when the widget
  also keeps a reference to it inside `config` to remember its role (reported).
- `props.config` of a saved app does not gain keys added later. Apply defaults on read
  (a getter per key, or a deep merge with one default object in `src/config.ts`), and
  treat an invalid stored value like a missing one.
- `config.json` and every saved config are sent to the browser — no secrets.
- `strictNullChecks` is off in the framework's `tsconfig.json`; the compiler will not flag
  a missing config key or an absent view.

## Localization
- English text lives in `translations/default.ts` (`export default { key: "text" }`);
  each other locale is `translations/<locale>.js` in the `System.register` form shown in
  [[exb-docs]]. Locale files are copied, not compiled.
- `manifest.json` `translatedLocales` lists the locales, default first. A locale file that
  is not listed is not used (reported).
- Conventional keys: `_widgetLabel`, `_widgetDescription`, `_action_<action name>_label`,
  `_ext_<extension name>_label`.
- Read strings with `props.intl.formatMessage({ id, defaultMessage: defaultMessages[id] }, values)`;
  placeholders are ICU (`{name}`).
- The app language is chosen with the `locale` URL parameter (`?locale=<code>`).
- In a right-to-left locale, give identifiers, URLs, and code samples an explicit
  `dir="ltr"`; leave titles that come from the map or the data unchanged.

## Working with a Map widget
- A widget does not own a map. The app author picks a Map widget in the setting page
  (`MapWidgetSelector` → `useMapWidgetIds`); both bundles obtain the view through
  `JimuMapViewComponent`.
- The active view can change (a Map widget with two sources, 2D ↔ 3D). Re-run view-
  dependent work when `onActiveViewChange` fires, and ignore a view whose `mapWidgetId`
  is not the selected one.
- `JimuMapView.view` is a Maps SDK `MapView` or `SceneView`; branch on `view.type`.
- `map.allLayers` is already flattened (group children included) but never contains the
  sublayers of a map image layer.
- A layer's own filter (definition expression) is part of `layer.createQuery()`; add
  conditions to it with `AND`, do not replace `where`.
- Find special fields from layer metadata (`fields` by `type`), never by assumed name.

## Talking to other widgets
- Supported channels: **messages** (declared in `publishMessages`, sent through
  `MessageManager`), **message actions** (a class in this widget that another widget's
  message triggers, wired by the app author in the builder), and **shared data source
  selection** (select records on a data source; every widget rendering it re-renders).
- A message action only receives the message types its `filterMessageDescription`
  accepts, and only after the app author connected it in the builder — a correct class
  with no connection does nothing.
- An action runs outside the widget's React tree. It hands results to its widget through
  the app store (`widgetStatePropChange`) or by changing a data source selection.
- Code shared by several widgets goes in `widgets/shared-code/` (each `.ts` / `.tsx`
  directly in it is an entry, imported as `widgets/shared-code/<file>`) (reported).

## Layering inside a widget (IDesign mapping)
The dictated entry files are the clients; layering applies beneath them. Calls flow down.

| Layer | In a widget | Notes |
|-------|-------------|-------|
| Client | `runtime/widget.tsx`, `setting/setting.tsx`, action and extension classes, presentational components | thin: read props / config, render, call one use-case function |
| Manager | one function or hook per use case (`src/runtime/…`, `src/setting/…`) | owns the sequence, cancellation, and status reporting |
| Engine | pure rules: mappers, validators, id parsers, config getters | no `jimu-*` / `esri/*` objects in or out — plain contract types |
| ResourceAccess | one module per resource: a map view / layer query, a data source, the message bus, the session, a backend client | the only place a `jimu-*` manager, `esri/*` query, or `fetch` is called |
| Utility | `src/config.ts`, translations, logging | callable from any layer |

A small widget may keep manager and resource access in `widget.tsx`; split them when a
second use case or a second bundle needs the same call.

## What cannot be done (1.17.0)
- No manifest flag loads a widget at app start. A widget placed on a page loads with the
  page; a widget inside a Widget Controller loads only when the user opens it.
- A widget cannot be built, type-checked, or tested outside `<exb>/client`.
- Entry file names and locations cannot be changed, and a message action cannot be `.tsx`.

## Where the docs go
Beside `src/`, in the widget folder: `AGENTS.md`, `agents/`, `memory/`, `manual/` (the
user manual and its `images/`), and any notes folder. Never under `src/` or `tests/` (can be shipped by a production build), never in `doc/`
(copied to output), and no `.ts` / `.tsx` in them (they join the TypeScript project).
