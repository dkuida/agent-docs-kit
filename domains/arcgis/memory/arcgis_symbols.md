---
name: arcgis-symbols
description: Catalog of arcgis Python API, arcpy, and admin REST symbols with what each does and its gotchas — a reference to draw from when filling api_map.md
metadata:
  type: reference
---

A catalog, not a usage map. `api_map.md` lists what **this project** calls and where it
is wrapped; when a symbol from here is put to use, add its row there with the wrapper.
Add symbols here as they are learned. See [[arcgis-docs]] for links and recipes.

## `arcgis` Python API — portal

| Symbol | What it does |
|--------|-------------|
| `GIS("pro")` | Session via the ArcGIS Pro signed-in user — no credentials in code |
| `GIS(url, client_id=, client_secret=)` | OAuth app login to a portal |
| `gis.content.search("", item_type="Web Map", sort_field=, sort_order=, max_items=)` | Search items; free text over-matches — post-filter on exact title |
| `item.get_data()` → `operationalLayers` / `baseMap.baseMapLayers` | A web map's layers (`title`, `url`, `itemId`, `layerType`) |
| `gis.content.add({type: "Service Definition", …}, data=sd).publish(overwrite=True)` | **Portal-direct publish** of a staged `.sd` — routes to the federated server and creates the item |
| `gis.content.get(id)` / `item.delete()` | Fetch / delete a portal item |
| `gis.hosting_servers[0]` | First federated hosting server |
| `gis.admin.federation.servers` | Federation list — pick `serverRole == "HOSTING_SERVER"` for its id |
| `gis.datastore` (`PortalDataStore`) | Portal-side data store manager |
| `gis.datastore.unregister(item, server_id)` | `removeFromServer` — unbind a portal data store item from a server |

## `arcgis` Python API — server data stores

| Symbol | What it does |
|--------|-------------|
| `hosting_server.admin.datastores` | Server `DataStoreManager` handle |
| `dsm.search(ancestor_path="/enterpriseDatabases", types="egdb")` | List enterprise-geodatabase data items |
| `dsm.get(path)` | Get one data item |
| `dsm.generate_connection_string(sde)` | Encrypted connection string from an `.sde` file |
| `dsm.add_database(name, conn, client_conn, "shared")` | Register an enterprise geodatabase (`registerItem`) |
| `dsm.federate_data_item(path)` | Federate → creates the portal data store item |
| `Datastore.delete()` | `unregisterItem` (force) — reference only, database untouched |
| `Datastore.validate()` / `.properties.path` | Validate a registration / read its path |
| `Server(url, user, pass, token_url)` | SDK connection to a standalone server |
| `server.content.admin.services.list(folder)` | List services in a folder |

The portal item id of a federated enterprise geodatabase is at
`item["info"]["portalProperties"]["itemID"]`.

## Admin REST (ArcGIS Server)

| Endpoint | What it does |
|----------|-------------|
| `POST /admin/generateToken` | username + password → short-lived token; reuse it across a batch |
| `GET /admin/services` | Root services + folder names |
| `GET /admin/services/{folder}` | Services in a folder (skip `System`, `Utilities`) |
| `GET /admin/services/{folder}/{name}.{type}` | Full service configuration |
| `GET /admin/services/{folder}/{name}.{type}/iteminfo/manifest/manifest.json` | Manifest → `resources[0].onPremisePath` / `serverPath` (source `.mxd`/`.msd`), `databases` (connection strings) |

## `arcpy` — projects and data sources

| Symbol | What it does |
|--------|-------------|
| `arcpy.GetInstallInfo()["InstallDir"]` | Pro install directory — a blank `.aprx` ships under it and can serve as the base template |
| `arcpy.mp.ArcGISProject(path)` | Opens a `.aprx` (or `"CURRENT"`) only — never an `.mxd` |
| `ArcGISProject.importDocument(mxd, log_files=)` | Import an `.mxd`'s maps/layouts into an already-open project. Raises `OSError` on `.msd` |
| `ArcGISProject.save()` / `saveACopy(path)` | Save in place / to a new file |
| `ArcGISProject.updateDatabases([{databasePath, isDefaultDatabase}])` | Replace the project's database list |
| `ArcGISProject.updateFolderConnections([{connectionString, isHomeFolder}])` | Replace folder connections |
| `ArcGISProject.defaultToolbox = path` | Set the default toolbox |
| `ArcGISProject.listBrokenDataSources()` | Layers/tables whose source does not resolve |
| `arcpy.management.CreateFileGDB` | Create a file geodatabase |
| `layer.dataSource` / `layer.connectionProperties` | Current source; `connection_info.database`, `dataset`. A join layer returns a list of dicts |
| `layer.updateConnectionProperties(current, new, validate=)` | Repoint one layer. `validate=True` silently declines when the dataset cannot be resolved; `validate=False` forces it. Recipe in [[arcgis-docs]] |
| `arcpy.da.Walk(workspace, datatype="FeatureClass")` | Traverse a workspace **including feature datasets** (`ListFeatureClasses` skips them) |
| `arcpy.Describe(sde).connectionProperties` | `.branch` / `.version` of an `.sde` connection |

## `arcpy` — sharing and staging

| Symbol | What it does |
|--------|-------------|
| `map.getWebLayerSharingDraft("FEDERATED_SERVER", "MAP_IMAGE", name)` | Modern federated/portal sharing draft |
| `draft.serverFolder` / `portalFolder` / `copyDataToServer` / `overwriteExistingService` | Draft options |
| `draft.exportToSDDraft(path)` | Write the `.sddraft` (XML — editable, e.g. to enable Feature access) |
| `arcpy.server.StageService(sddraft, sd)` | Stage to `.sd`; analyzer warning 24011 = data not registered |
| `arcpy.sharing.CreateSharingDraft("STANDALONE_SERVER", "MAP_SERVICE", …)` | Older standalone-server draft |
| `arcpy.GetMessages(1)` | Warnings from the last tool run |
