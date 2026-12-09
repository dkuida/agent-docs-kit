---
name: exb-symbols
description: Catalog of ArcGIS Experience Builder symbols — jimu-core, jimu-ui, jimu-arcgis, jimu-for-builder, Maps SDK classes used inside widgets, manifest properties, and client CLI — with what each does and its gotchas; a reference to draw from when filling api_map.md
metadata:
  type: reference
---

A catalog, not a usage map. `api_map.md` lists what **this widget** calls and where it is
wrapped; when a symbol from here is put to use, add its row there with the wrapper.
Add symbols here as they are learned. Observed on ExB Developer Edition 1.17.0 / Maps SDK
4.32. See [[exb-docs]] for links and recipes, [[exb-principles]] for the rules.

## `manifest.json` (`WidgetManifest`)

| Property | What it does |
|----------|-------------|
| `name` | Widget id — **must equal the folder name** and be unique among all widgets |
| `label` | Default label; the localized one comes from `_widgetLabel` in the translations |
| `version` / `exbVersion` | The widget's own semver / the framework version it targets (not enforced) |
| `properties.hasMainClass` / `hasSettingPage` / `hasConfig` | Derived by the build from `widget.tsx` / `setting.tsx` / `config.json`; forced `false` when the file is missing |
| `properties.canCreateMapView` | Makes the widget selectable in `MapWidgetSelector` (for map-like widgets) |
| `dependency` | `"jimu-arcgis"` loads the Maps SDK before the widget — required to import `esri/*` or `jimu-arcgis` in runtime code |
| `settingDependency` | The same, for the setting page |
| `publishMessages` | Message types the widget publishes; the builder offers these as triggers when the author wires actions (reported) |
| `messageActions[]` | `name`, `label`, `uri`, optional `settingUri` — both relative to `src/`, without extension; `uri` resolves to `.ts` only |
| `dataActions[]` | As above plus `icon`; `uri` resolves to `.ts` or `.tsx` |
| `extensions[]` | `point`, `uri`, `name`, `label` |
| `translatedLocales` | Locales provided, default first |
| `defaultSize` | Initial `width` / `height` when the widget is dropped into an app |
| `urlParameters[]` | Declares URL parameters the widget supports (`name`, `label`, `tooltip`). Not required to read a parameter — `window.location.search` works without it (verified) |
| `requireEnterprise` | Widget needs ArcGIS Enterprise |

## `jimu-core` — widget basics

| Symbol | What it does |
|--------|-------------|
| `React` | Re-exported by `jimu-core`; import it from there |
| `AllWidgetProps<IMConfig>` | Runtime props: `id`, `config`, `intl`, `useMapWidgetIds`, `useDataSources`, `stateProps`, … |
| `ImmutableObject<T>` / `ImmutableArray<T>` / `Immutable(value)` | `seamless-immutable` types and factory; `props.config` is one |
| `config.set(key, v)` / `.setIn(path, v)` / `.getIn(path)` / `.merge(other, { deep: true })` / `.asMutable({ deep: true })` | Produce a changed copy / read a path / unwrap to plain objects |
| `props.intl.formatMessage({ id, defaultMessage }, values)` | Localized string with ICU placeholders |
| `window.jimuConfig.isInBuilder` | Whether the app is running inside the builder (its preview) rather than as a launched app; `isBuilder` is the builder application itself |
| `css`, `jsx` (with `/** @jsx jsx */`), `polished` | Emotion styling helpers; plain `import './file.css'` also works |
| `getAppStore().getState()` | Redux app state (app config, widget JSON, widget runtime state) |
| `getAppStore().dispatch(appActions.widgetStatePropChange(widgetId, key, value))` | Stores a value in a widget's runtime state; arrives as `props.stateProps[key]` (reported) |
| `SessionManager.getInstance().getMainSession()` | The signed-in user's `ArcGISIdentityManager` (`.token`); a token is a credential — never log it or put it in a URL |

## `jimu-core` — data sources

| Symbol | What it does |
|--------|-------------|
| `UseDataSource` | Reference saved in widget JSON: `dataSourceId`, `mainDataSourceId`, `dataViewId`, … |
| `DataSourceTypes.FeatureLayer` / `.FeatureService` / `.SubtypeGroupLayer` / `.SubtypeSublayer` | Type filters for selectors; subtype layers are separate types — include them when the map may contain them |
| `<DataSourceComponent useDataSource widgetId onDataSourceCreated>{(ds, info) => …}</DataSourceComponent>` | Creates / binds a data source; the render function re-runs when its records or selection change. `ds` is undefined until created. Do not set React state unconditionally inside the render function |
| `DataSourceManager.getInstance().getDataSource(id)` | Existing instance or `undefined` — it does not create one |
| `ds.getSelectedRecords()` / `ds.getRecords()` | Currently selected / currently loaded records |
| `ds.selectRecords({ widgetId, records, ids })` / `ds.selectRecordsByIds(ids, records?)` / `ds.clearSelection()` | Change the shared selection; every widget bound to the data source reacts |
| `ds.queryAll(query)` / `ds.queryIds(query)` | Query records / ids (`where`, `outFields`, `returnGeometry`) |
| `ds.getRealQueryParams(query, 'query' \| 'load')` | The query actually sent: the given one combined with the data source's own filters |
| `ds.getSchema()` | Field schema (`fields[name].esriType`, …) |
| `record.getId()` / `record.getData()` / `record.dataSource` | Object id as string / attribute object / owning data source |
| `dataSourceUtils.getArcGISSQL(sqlExpression, ds).sql` | SQL text of an expression built with the SQL expression builder |

## `jimu-core` — messages and actions

| Symbol | What it does |
|--------|-------------|
| `MessageManager.getInstance().publishMessage(message)` | Publishes to the actions the app author connected; needs the type in `publishMessages` |
| `new DataRecordsSelectionChangeMessage(widgetId, records, dataSourceIds)` | "Selection changed" message |
| `MessageType.DataRecordsSelectionChange` / `.ExtentChange` | Message type ids; `ExtentChangeMessage` has `extent` and `stationary` (ignore while `false`) |
| `AbstractMessageAction` | Base class of a message action: `filterMessageDescription(description)` (which message types are offered in the builder), `filterMessage(message)`, `onExecute(message, actionConfig)`, `onRemoveListen(messageType, messageWidgetId)`, optional `getSettingComponentUri(…)`; has `widgetId`, `intl` |
| `ActionSettingProps<IMConfig>` | Props of an action's setting component (`config`, `onSettingChange`, `intl`, …) |

## `jimu-for-builder` (setting bundle only)

| Symbol | What it does |
|--------|-------------|
| `AllWidgetSettingProps<IMConfig>` | Setting props: `id`, `config`, `savedConfig`, `useMapWidgetIds`, `useDataSources`, `intl`, `onSettingChange` |
| `props.onSettingChange({ id, config?, useMapWidgetIds?, useDataSources? })` | Saves widget JSON; pass only what changed plus `id` |
| `BaseWidgetSetting` | Base class for a class-component setting page |

## `jimu-ui`

| Symbol | What it does |
|--------|-------------|
| `SettingSection` / `SettingRow` (`jimu-ui/advanced/setting-components`) | Standard setting-page layout. The name is `SettingSection`, not `SettingsSection` |
| `MapWidgetSelector` (`jimu-ui/advanced/setting-components`) | `useMapWidgetIds`, `onSelect(ids)` — lets the author pick a Map widget |
| `DataSourceSelector` (`jimu-ui/advanced/data-source-selector`) | `types` (immutable list), `useDataSources`, `mustUseDataSource`, `isMultiple`, `onChange(useDataSources)` |
| `FieldSelector` (`jimu-ui/advanced/data-source-selector`) | Pick fields of a selected data source |
| `SqlExpressionBuilderPopup` (`jimu-ui/advanced/sql-expression-builder`) | Dialog that builds an `IMSqlExpression` |
| `NumericInput` | `value`, `min`, `max`, `step`, `precision`, `onChange(number \| undefined)` — `undefined` while the field is empty |
| `Button`, `TextInput`, `Switch`, `Icon` | Basic controls |
| `withTheme` (`jimu-theme`) | Injects `theme` into a class component |
| root element `className="jimu-widget"` + utility classes (`p-3`, `m-2`, `d-flex`, …) | Conventional widget root and spacing / flex utilities |

## `jimu-arcgis`

| Symbol | What it does |
|--------|-------------|
| `<JimuMapViewComponent useMapWidgetId onActiveViewChange>` | Renders nothing; reports the Map widget's active `JimuMapView`, again whenever it changes |
| `JimuMapView.view` | The Maps SDK `MapView` or `SceneView` |
| `JimuMapView.mapWidgetId` | Which Map widget the view belongs to — compare before using a stale view |
| `JimuMapView.whenJimuMapViewLoaded()` | Resolves with the `JimuMapView` once it is loaded; layers may still be loading and drawing afterwards |

## Maps SDK (`esri/*`, global types `__esri.*`)

| Symbol | What it does |
|--------|-------------|
| `import X from 'esri/…'` | Alias of `@arcgis/core/…`; not bundled — supplied at run time, so the manifest needs `dependency: "jimu-arcgis"` |
| `map.allLayers` | Flattened collection: operational, basemap, ground, groups and their children; has a `change` event. Map image sublayers are not in it |
| `layer.load()` / `.loaded` / `.loadStatus` / `.loadError` | Load metadata; fields and sublayers are unknown before this |
| `MapImageLayer.allSublayers` / `.findSublayerById(id)` | Flattened sublayers (after `load()`); a group sublayer has a non-empty `sublayers` |
| `FeatureLayer.createQuery()` / `Sublayer.createQuery()` | Query pre-filled with the layer's definition expression |
| `target.queryFeatures(query)` / `layer.queryFeatureCount({ where })` | Query the service; a sublayer queries its own REST endpoint, no `FeatureLayer` needed |
| `target.fields` → `field.type === 'global-id'` / `target.objectIdField` | Find id fields from metadata |
| `sublayer.popupTemplate ?? sublayer.createPopupTemplate()` | Popup for a sublayer feature (its query results carry no `layer`) |
| `view.goTo({ target: geometry, zoom })` / `sceneView.goTo(feature)` | Navigate; rejects with an `AbortError` when interrupted; map constraints can limit the zoom reached |
| `view.openPopup({ features })` | Open the popup for given features |
| `reactiveUtils.whenOnce(() => !view.updating)` (`esri/core/reactiveUtils`) | Resolves when the view has finished drawing |
| `view.spatialReference` → `query.outSpatialReference` | Return geometry in the view's spatial reference |

## Client CLI (run in `<exb>/client`)

| Command | What it does |
|---------|-------------|
| `npm start` | Development watch build of all extension repos |
| `npm run build:dev` / `npm run build:prod` | One-off build (`dist/`) / minified build (`dist-prod/`) |
| `npm test` / `npx jest <path>` | Jest (`jsdom`); `jimu-*` resolved from `dist/`, `esri/*` mocked |
| `npm run lint` | ESLint, flat config |
| `npm install` | Also `npm ci` in each extension repo and in each widget that has a `package-lock.json` |
