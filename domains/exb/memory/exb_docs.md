---
name: exb-docs
description: ArcGIS Experience Builder documentation links actually used, where the authoritative answers live in the installed SDK, operation maps for settings / maps / data sources / message actions, and recipes for widget development
metadata:
  type: reference
---

Seeded from real use; keeps growing. See [[exb-symbols]] for the symbol catalog,
[[exb-principles]] for the rules, [[exb-env]] for the toolchain. Source references are
into ExB Developer Edition **1.17.0** (Maps SDK 4.32) — re-check on the installed version.

## Experience Builder

### Guides and reference
| Topic | URL |
|-------|-----|
| Install guide (Developer Edition) | https://developers.arcgis.com/experience-builder/guide/install-guide/ |
| Core concepts (start page) | https://developers.arcgis.com/experience-builder/guide/core-concepts/ |
| Extend the base widget | https://developers.arcgis.com/experience-builder/guide/extend-base-widget/ |
| Map and scene views in a widget | https://developers.arcgis.com/experience-builder/guide/core-concepts/map-scene-view/ |
| Use a Map widget from another widget | https://developers.arcgis.com/experience-builder/guide/use-map-widget-in-widget/ |
| API reference (start page) | https://developers.arcgis.com/experience-builder/api-reference/ |
| `WidgetManifest` | https://developers.arcgis.com/experience-builder/api-reference/jimu-core/WidgetManifest/ |
| `JimuMapViewComponent` | https://developers.arcgis.com/experience-builder/api-reference/jimu-arcgis/JimuMapViewComponent/ |
| Storybook — `SettingSection` | https://developers.arcgis.com/experience-builder/storybook/?path=/docs/components-jimu-ui-advanced-setting-components-settingsection--docs |
| Storybook — `SettingRow` | https://developers.arcgis.com/experience-builder/storybook/?path=/docs/components-jimu-ui-advanced-setting-components-settingrow--docs |
| URL parameters of an app (`locale`, …) | https://doc.arcgis.com/en/experience-builder/latest/build-apps/url-parameters.htm |

### Where the truth is in the installation
The online reference follows the latest release. For the installed version, read these
(paths relative to `<exb>/client`, version 1.17.0):

| Question | File |
|----------|------|
| Which manifest properties exist, and their defaults | `jimu-core/lib/types/manifest.d.ts` |
| Which files become entry points; which flags the build forces | `webpack/webpack-extensions.common.js:106` (`getOneWidgetEntries`), `:175` (`fixOneWidgetManifest`) |
| Which files are copied to the output | `webpack/webpack-extensions.common.js:37` (`getOneWidgetToBeCopiedFiles`) |
| How widget folders are found; name checks | `webpack/webpack.common.js:568` (`visitFolder`), `webpack/webpack-extensions.common.js:381`–`405` |
| How an extension repo is recognised | `webpack/webpack-extensions.config.js:10`, `npm-bootstrap-extensions.js` |
| How the widget label is read from translations | `webpack/webpack-extensions.common.js:730` (`getI18nLabelAndDescription`), `:787` (`getValueFromTranslation`) |
| Shared code between widgets | `webpack/webpack-extensions.common.js:471` |
| Theme anatomy | `webpack/webpack-extensions.common.js:837`–`866` |
| Which packages are externals (not bundled) | `webpack/webpack.common.js:519` |
| Maps SDK version shipped | `webpack/webpack.common.js:34`, `package.json` (`@arcgis/*`) |
| Runtime props / widget state props | `jimu-core/lib/types/props.d.ts` (`stateProps` at `:100`) |
| Message and action base types | `jimu-core/lib/message/message-base-types.d.ts` (`AbstractMessageAction` at `:329`), `jimu-core/lib/message-manager.d.ts:26` |
| Data source methods | `jimu-core/lib/data-sources/interfaces/common-data-source-interface.d.ts:936`–`1071` |
| `JimuMapView` | `jimu-arcgis/lib/views/jimu-map-view.d.ts` (`view` at `:116`, `whenJimuMapViewLoaded` at `:355`) |
| `DataSourceSelector` props | `jimu-ui/advanced/lib/data-source-selector/types.d.ts` |
| A `jimu-ui` component's props | `jimu-ui/lib/components/<component>.d.ts` |
| Maps SDK types for the shipped version | `node_modules/@arcgis/core/interfaces.d.ts` |
| Type and path settings | `tsconfig.json` |
| Test resolution and mocks | `jest.config.js`, `__mocks__/`, `jimu-for-test/` |

### Operation maps

**One setting, end to end** — a value the app author sets and the widget uses:

| Step | Where | What |
|------|-------|------|
| Type | `src/config.ts` | key on `Config`; `IMConfig = ImmutableObject<Config>` |
| Default | `src/config.ts` | one constant / getter that also rejects invalid stored values |
| Initial value | `config.json` | same default, for new instances |
| Control | `src/setting/setting.tsx` | inside `SettingSection` / `SettingRow`; on change → `props.onSettingChange({ id, config: props.config.set(key, value) })` |
| Label | `src/setting/translations/default.ts` + locale files | via `props.intl.formatMessage` |
| Use | `src/runtime/…` | read through the getter, never `props.config.key` directly |

**Using a Map widget:**

| Step | Where | What |
|------|-------|------|
| Declare | `manifest.json` | `"dependency": "jimu-arcgis"`; add `"settingDependency": ["jimu-arcgis"]` if the setting page reads the map |
| Choose | `setting.tsx` | `<MapWidgetSelector useMapWidgetIds onSelect>` → `onSettingChange({ id, useMapWidgetIds })` |
| Obtain | runtime and / or setting | `<JimuMapViewComponent useMapWidgetId={props.useMapWidgetIds?.[0]} onActiveViewChange>` |
| Guard | same | wait for `whenJimuMapViewLoaded()`; check `jimuMapView.mapWidgetId` |
| Undo | setting | clearing the selection sets `useMapWidgetIds` empty; runtime must show a "select a map" state |

**Using a data source:**

| Step | Where | What |
|------|-------|------|
| Choose | `setting.tsx` | `<DataSourceSelector types useDataSources mustUseDataSource onChange>` |
| Save | `setting.tsx` | `onSettingChange({ id, useDataSources, config })` — list it in `useDataSources`; keep its role in `config` if there is more than one |
| Bind | runtime | `<DataSourceComponent useDataSource widgetId>{(ds, info) => …}</DataSourceComponent>` |
| Read | runtime | `ds.getSelectedRecords()` / `ds.getRecords()` → map to contract types |
| Fields | `setting.tsx` | `<FieldSelector>` for field names; store names in `config`, never assume them |

**A message action:**

| Step | Where | What |
|------|-------|------|
| Register | `manifest.json` `messageActions[]` | `name`, `label`, `uri: "message-actions/<file>"`, `settingUri` |
| Class | `src/message-actions/<file>.ts` (`.ts` only) | default export extends `AbstractMessageAction` |
| Setting | `src/message-actions/<file>-setting.tsx` | component with `ActionSettingProps<IMConfig>`; its config type is the action's, not the widget's |
| Label | translations | `_action_<name>_label` |
| Connect | builder | the app author adds the action to a trigger on the publishing widget |
| Deliver | action class | change a data source selection, or `widgetStatePropChange(this.widgetId, key, value)` |
| Clean up | action class | `onRemoveListen` — clear whatever the action stored |

## Recipes

**Get the selected map's view and act on it (verified)**
Obvious approach: grab the view once in `onActiveViewChange` and use it immediately — it
may belong to a previously selected Map widget or not be loaded yet.
1. Keep the `JimuMapView` in state, set by `onActiveViewChange`.
2. In an effect keyed on `[view, mapId, …]`, return early unless
   `view && view.mapWidgetId === mapId`.
3. `await view.whenJimuMapViewLoaded()`.
4. Guard every `await` with a `cancelled` flag set in the effect's clean-up.
5. In a setting page, `setView(null)` when the author selects another map.

**Locale files (reported)**
Obvious approach: write every locale as a TypeScript module — only `default.ts` is one.
```
// translations/default.ts
export default {
  "_widgetLabel": "My Widget",
  "greeting": "Hello {name}"
}
// translations/<locale>.js
System.register([], function (exports) { return { execute: function () { exports({
  "_widgetLabel": "…",
  "greeting": "… {name}"
}) } } })
```
1. One pair per bundle (`src/runtime/translations/`, `src/setting/translations/`).
2. Keep `"_widgetLabel": "…"` on a single line — the build reads it by line.
3. List every locale in `manifest.json` `translatedLocales`, default first.
4. Typed helper in a function component:
   `const t = React.useCallback((id: keyof typeof defaultMessages, values?) => props.intl.formatMessage({ id, defaultMessage: defaultMessages[id] }, values), [props.intl])`.
5. Components below the entry receive that function as a `formatMessage` prop.
6. Test with `?locale=<code>` appended to the app URL (before any `#` fragment).

**List the layers of a map, including grouped layers and map image sublayers (reported)**
Obvious approach: walk group layers recursively and expect sublayers among the layers.
1. `view.map.allLayers.toArray()` — already flat, group children included.
2. For `layer.type === 'map-image'`: `await layer.load()` (use `Promise.allSettled` so one
   failing service does not hide the rest), then `layer.allSublayers`, keeping leaves
   (`!sublayer.sublayers?.length`).
3. Sublayers have numeric ids that are unique only within their layer: identify one as a
   compound `<map layer id>:<sublayer id>`.
4. Refresh on `map.allLayers.on('change', …)`; remove the handle on clean-up.

**Find one feature by object id or GlobalID without dropping the layer's filter (verified for object id; GlobalID reported)**
Obvious approach: build `where` from scratch with a field called `GlobalID`.
1. `await target.load()`; `const query = target.createQuery()`.
2. Object id: `query.objectIds = [id]`.
3. GlobalID: take the field with `type === 'global-id'` from `target.fields`; validate the
   value as a GUID before interpolating it; normalise to upper case in braces; then
   ``query.where = `(${query.where || '1=1'}) AND ${field.name} = '${guid}'` ``.
4. `query.returnGeometry = true`, `query.outFields = ['*']`,
   `query.outSpatialReference = view.spatialReference`; `await target.queryFeatures(query)`.
5. The same code works for a `FeatureLayer` and for a map image `Sublayer`.

**Show a popup for a feature queried from a map image sublayer (reported)**
Obvious approach: `view.openPopup({ features: [feature] })` — the popup is empty because
the graphic has no `layer`.
1. `if (!feature.layer) feature.popupTemplate = sublayer.popupTemplate ?? sublayer.createPopupTemplate()`.
2. Then `view.openPopup({ features: [feature] })`.

**Navigate only after the map has settled (verified)**
Obvious approach: `goTo` right after the view is available — on app start it competes
with layer loading and the first draw, and can be interrupted.
1. `await Promise.allSettled(view.map.allLayers.toArray().map(l => l.load()))`.
2. `await reactiveUtils.whenOnce(() => !view.updating)`.
3. Race both against a timeout so a permanently busy map does not block the use case.
4. 2D: `view.goTo({ target: geometry, zoom })`; 3D: `view.goTo(feature)`.
5. Treat a rejected `goTo` with `error.name === 'AbortError'` as "interrupted", not failed.

**Run a use case when the app opens, driven by URL parameters (verified)**
Obvious approach: look for a manifest flag that loads the widget at start — there is none.
1. Tell the app author to place the widget on the page, not in a Widget Controller
   (say so in the setting page).
2. Give it a small `defaultSize`; render only the `JimuMapViewComponent` and a status
   element (`role="status"`).
3. Read `new URLSearchParams(window.location.search)` in the effect; parameters are read
   when the widget mounts or its view changes, so a changed URL needs a reload.
4. Validate every parameter before it reaches a query; report problems in the status
   element and the console.

**Read config that was saved before a key existed (reported)**
Obvious approach: `props.config.newKey` — `undefined` in every app saved earlier.
1. Keep one default per key in `src/config.ts`.
2. Flat config: a getter per key that also rejects invalid values
   (`getX(value) => valid(value) ? value : DEFAULT_X`).
3. Nested config: deep-merge the stored config over one default object; call
   `.asMutable({ deep: true })` on the immutable config before merging with plain code.
4. In a setting page, build the first value from the same default
   (`(props.config || Immutable(defaults)).set(key, value)`).

**Link records of one data source to another through a message action (reported)**
Obvious approach: query and select the related records inside the widget on every
selection event.
1. The publishing widget lists `DATA_RECORDS_SELECTION_CHANGE` in `publishMessages`.
2. The action accepts it in `filterMessageDescription`; its setting stores the trigger
   and the target `UseDataSource` and how the two are related.
3. In `onExecute`: resolve both with `DataSourceManager.getInstance().getDataSource(id)`
   (either may not exist yet); no records → `target.clearSelection()`.
4. Build the `where`, pass it through `target.getRealQueryParams(query, 'query')`, query,
   then `target.selectRecords({ widgetId, records, ids })`.
5. The widget shows the result through `<DataSourceComponent>` and `getSelectedRecords()`.
6. Nothing happens until the app author connects the action in the builder — record that
   dependency in `project_codebase.md`.

## ArcGIS Maps SDK for JavaScript (inside a widget)

| Topic | URL |
|-------|-----|
| `Map` (`allLayers`) | https://developers.arcgis.com/javascript/latest/references/core/Map/ |
| `FeatureLayer` (`createQuery`, `queryFeatures`) | https://developers.arcgis.com/javascript/latest/references/core/layers/FeatureLayer/ |
| `MapView` (`goTo`, `openPopup`) | https://developers.arcgis.com/javascript/latest/references/core/views/MapView/ |

These pages describe the latest SDK. ExB 1.17.0 ships 4.32: when a page and
`node_modules/@arcgis/core/interfaces.d.ts` disagree, the installed declarations win.
