---
name: arcgis-docs
description: Official documentation links for arcpy, the arcgis Python API, and the admin REST API, plus the data-store operation map and hard-won verified recipes
metadata:
  type: reference
---

Seeded from real use; keeps growing. See [[arcgis-symbols]] for the symbol catalog and
[[arcgis-principles]] for domain rules. Source line references are from ArcGIS Pro 3.x —
re-check on the installed version.

## ArcGIS Python API (`arcgis`)

### Getting started
| Topic | URL |
|-------|-----|
| Install and set up (Anaconda) | https://developers.arcgis.com/python/latest/guide/install-and-set-up/anaconda/ |
| Administering your GIS | https://developers.arcgis.com/python/latest/guide/administering-your-gis/ |

### Data stores
| Topic | URL |
|-------|-----|
| `DataStoreManager` — Portal (`arcgis.gis`) | https://developers.arcgis.com/python/latest/api-reference/arcgis.gis.toc.html#datastoremanager |
| `DataStoreManager` — Server (`arcgis.gis.server`) | https://developers.arcgis.com/python/latest/api-reference/arcgis.gis.server.html#datastoremanager |
| Data Item (REST schema) | https://developers.arcgis.com/rest/enterprise-administration/server/dataitem.htm |
| Unregister Data Item (REST) | https://developers.arcgis.com/rest/enterprise-administration/server/unregister-data-item/ |
| Federate Data Item (REST) | https://developers.arcgis.com/rest/enterprise-administration/server/federate-data-item/ |
| Manage data store items (portal — register/unregister/refresh) | https://enterprise.arcgis.com/en/portal/latest/use/manage-data-store-items.htm |
| User-managed data store items (concepts) | https://enterprise.arcgis.com/en/portal/latest/use/data-store-items.htm |
| Create item from existing data store | https://enterprise.arcgis.com/en/portal/latest/administer/windows/create-item-from-existing-data-store.htm |

#### Federate / register / remove — operation map

Removing a federated enterprise geodatabase = reverse of register **and** federation.

| Operation | SDK method | REST endpoint | Library source | Reverses |
|-----------|-----------|---------------|----------------|----------|
| Register database (server data store) | `DataStoreManager.add_database` → `_register_data_item` | server admin `…/data/registerItem` | `arcgis/gis/server/admin/_data.py:816` / `:1016` | — |
| Federate (create portal data store item) | `DataStoreManager.federate_data_item` | server admin `…/data/federateDataItem` | `_data.py:445` | — |
| **Unregister** server data item (reference only) | `Datastore.delete()` (`force=True`) | server admin `…/data/unregisterItem` | `_data.py:188` (`DataStoreManager._unregister_data_item` `:1159`) | register |
| **Unfederate** — unbind portal item from a server | `PortalDataStore.unregister(item, server_id)` | portal `…/portals/self/datastores/removeFromServer` | `arcgis/gis/_impl/_datastores/_ds.py:814` | federate |
| Bind portal item to a server | `PortalDataStore.register(item, server_id, bind)` | portal `…/datastores/addToServer` | `_ds.py:270` | — |

- `gis.datastore` → `PortalDataStore`; `hosting_server.admin.datastores` → server `DataStoreManager`.
- `server_id` for `removeFromServer`/`addToServer` comes from
  `gis.admin.federation.servers["servers"]` (pick `serverRole == "HOSTING_SERVER"`).
- The portal item id of a federated enterprise geodatabase is at
  `item['info']['portalProperties']['itemID']`.
- **Safety:** unregister / `removeFromServer` drop *references* only; the source database
  is untouched. Managed (`isManaged=True`) stores are the only ones the server owns —
  databases registered `shared` are safe. `unregisterItem` `force=True` breaks dependent
  services but deletes no data.

### Publishing & service definitions
| Topic | URL |
|-------|-----|
| Publishing SDs, shapefiles and CSVs | https://developers.arcgis.com/python/latest/samples/publishing-sd-shapefiles-and-csv/ |

### Portal / content migration
| Topic | URL |
|-------|-----|
| Clone Portal users, groups and content | https://developers.arcgis.com/python/latest/samples/clone-portal-users-groups-and-content-rn/ |
| Inventory organizational content | https://developers.arcgis.com/python/latest/samples/inventory-organizational-content/ |

---

## ArcPy

### Reference & overview
| Topic | URL |
|-------|-----|
| ArcGIS Pro help (root) | https://pro.arcgis.com/en/pro-app/latest/help/main/welcome-to-the-arcgis-pro-app-help.htm |
| ArcGIS Pro Python reference | https://pro.arcgis.com/en/pro-app/latest/arcpy/main/arcgis-pro-arcpy-reference.htm |
| Introduction to ArcPy | https://pro.arcgis.com/en/pro-app/latest/arcpy/get-started/what-is-arcpy-.htm |
| Alphabetical list of ArcPy functions | https://pro.arcgis.com/en/pro-app/latest/arcpy/functions/alphabetical-list-of-arcpy-functions.htm |
| Alphabetical list of arcpy.mp functions | https://pro.arcgis.com/en/pro-app/latest/arcpy/mapping/alphabeticallistoffunctions.htm |
| Guidelines for arcpy.mp | https://pro.arcgis.com/en/pro-app/latest/arcpy/mapping/guidelines-for-arcpy-mapping.htm |
| Python CIM access | https://pro.arcgis.com/en/pro-app/latest/arcpy/mapping/python-cim-access.htm |

### Sharing & publishing
| Topic | URL |
|-------|-----|
| `CreateSharingDraft` function | https://pro.arcgis.com/en/pro-app/latest/arcpy/sharing/createsharingdraft.htm |
| `MapServiceDraft` class (targetServer, serverFolder, exportToSDDraft) | https://pro.arcgis.com/en/pro-app/latest/arcpy/sharing/mapservicedraft-class.htm |
| `FeatureSharingDraft` class | https://pro.arcgis.com/en/pro-app/latest/arcpy/sharing/featuresharingdraft-class.htm |
| Stage Service (Server toolbox) | https://pro.arcgis.com/en/pro-app/latest/tool-reference/server/stage-service.htm |
| Publish a map service | https://pro.arcgis.com/en/pro-app/latest/help/sharing/overview/publish-a-map-service.htm |
| Warning 24011: data source not registered | https://pro.arcgis.com/en/pro-app/latest/help/sharing/analyzer-warning-messages/24011-data-source-is-not-registered-with-the-server-and-data-will-be-copied-to-the-server.htm |
| Publish a service using a service definition file (Server 11.0) | https://enterprise.arcgis.com/en/server/11.0/develop/linux/example-publish-various-service-types-using-service-definitions.htm |
| ArcGIS Server and ArcPy (Server 11.5) | https://enterprise.arcgis.com/en/server/11.5/develop/windows/scripting-service-publishing-with-arcpy.htm |
| Introduction to sharing web layers (Pro) | https://pro.arcgis.com/en/pro-app/3.5/help/sharing/overview/introduction-to-sharing-web-layers.htm |
| Layers published to federated servers (Portal) | https://enterprise.arcgis.com/en/portal/12.0/use/publish-to-federated-servers.htm |
| Publish a service definition (Portal UI) | https://enterprise.arcgis.com/en/portal/12.0/use/publish-a-service-definition.htm |

**MSD vs MXD → Portal (see [[arcgis-principles]]):** an `.msd` cannot be published to
Portal directly nor converted back to a modern draft. Republish from the original `.mxd`:
`MXD → APRX → map.getWebLayerSharingDraft("FEDERATED_SERVER", "MAP_IMAGE"|"FEATURE", name)
→ exportToSDDraft → arcpy.server.StageService → publish`. Draft options: `portalFolder`,
`serverFolder`, `copyDataToServer`. Reference mode needs the enterprise database
registered with the federated server.

### Data sources & connections
| Topic | URL |
|-------|-----|
| **Updating and fixing data sources** (`updateConnectionProperties`: dict form, `connection_info`/`dataset`/`workspace_factory`, `validate`) | https://pro.arcgis.com/en/pro-app/3.6/arcpy/mapping/updatingandfixingdatasources.htm |
| **`arcpy.da.Walk`** (traverses feature datasets) | https://pro.arcgis.com/en/pro-app/3.6/arcpy/data-access/walk.htm |
| **`ListFeatureClasses`** (standalone feature classes only, unless `feature_dataset` given) | https://pro.arcgis.com/en/pro-app/3.6/arcpy/functions/listfeatureclasses.htm |
| `ArcGISProject` class | https://pro.arcgis.com/en/pro-app/latest/arcpy/mapping/arcgisproject-class.htm |
| `Layer` class | https://pro.arcgis.com/en/pro-app/latest/arcpy/mapping/layer-class.htm |
| `AddDataStoreItem` | https://pro.arcgis.com/en/pro-app/latest/arcpy/functions/adddatastoreitem.htm |
| `CreateAGSServerConnection` | https://pro.arcgis.com/en/pro-app/latest/arcpy/functions/createagsserverconnection.htm |
| Connect to a GIS server (Pro UI) | https://pro.arcgis.com/en/pro-app/latest/help/projects/connect-to-a-gis-server.htm |

**SQL Server → PostgreSQL repoint recipe (hard-won, verified):** a single
`updateConnectionProperties(mssql.sde, pg.sde)` does NOT cleanly migrate an
enterprise-geodatabase layer. `validate=False` keeps SQL Server's traditional `version`
(`dbo.DEFAULT`), which is invalid on a branch-versioned PostgreSQL geodatabase → broken
layer. `validate=True` silently *declines* (leaves the layer on SQL Server) when the
dataset cannot be auto-resolved: owner changes (`DBO` → `sde`), database-name case
folding (`MyDb` → `mydb`), or feature classes nested in feature datasets.
Working two-pass fix, **per layer**:
1. **Force** `layer.updateConnectionProperties(mssql.sde, pg.sde, validate=False)` — this
   brings the PostgreSQL connection **with its credentials** (a hand-built dict loses the
   password).
2. Match the real feature class via `arcpy.da.Walk(pg.sde, datatype="FeatureClass")`
   (case-insensitive, including feature datasets), set `connection_info['version']` to
   the `.sde`'s own versioning — `arcpy.Describe(pg.sde).connectionProperties.branch`,
   else `.version`, else `sde.DEFAULT` — then
   `updateConnectionProperties(current, fixed, validate=True)`. (A feature class
   `Describe` has no version; it comes from the workspace connection.)

Per layer, not per project: a project-level `updateConnectionProperties` matches by
server/instance and repoints every sibling database on that server to the same target.

**arcpy facts (verified in `<Pro install>\Resources\ArcPy\arcpy\_mp.py`, Pro 3.x):**
- `ArcGISProject(path)` accepts only a `.aprx` (or `"CURRENT"`). There is **no**
  open-mxd-as-project call. mxd → aprx = open a base `.aprx`, `importDocument(mxd)`, save.
- `importDocument` `:1169`, `listBrokenDataSources` `:1224`, `saveACopy` `:1359`,
  `updateConnectionProperties(current, new, auto_update_joins_and_relates=True,
  validate=True, ignore_case=False)` `:1372`, `getWebLayerSharingDraft` `:5183`.

### Server administration
| Topic | URL |
|-------|-----|
| Script ArcGIS Server administration (11.5) | https://enterprise.arcgis.com/en/server/11.5/develop/windows/scripting-arcgis-server-administration.htm |
| ArcGIS Server command line utilities (11.5) | https://enterprise.arcgis.com/en/server/11.5/develop/windows/arcgis-server-command-line-utilities.htm |

---

## ArcGIS Server REST API (admin)

| Topic | URL |
|-------|-----|
| Service Manifest | https://developers.arcgis.com/rest/enterprise-administration/server/servicemanifest/ |
| Export Site | https://developers.arcgis.com/rest/enterprise-administration/server/exportsite/ |
| Item Information | https://developers.arcgis.com/rest/enterprise-administration/server/iteminfo/ |

---

## Portal for ArcGIS / Enterprise

| Topic | URL |
|-------|-----|
| Sample Python scripts (Portal admin) | https://enterprise.arcgis.com/en/portal/latest/administer/windows/sample-python-scripts.htm |
| Scripting with the ArcGIS REST API (Portal) | https://enterprise.arcgis.com/en/portal/latest/administer/windows/scripting-with-the-arcgis-rest-api.htm |
| Scripting with ArcGIS API for Python (Portal) | https://enterprise.arcgis.com/en/portal/latest/administer/windows/scripting-with-the-arcgis-python-api.htm |
