---
name: arcgis-principles
description: Domain rules for ArcGIS automation — what can and cannot be published, how map documents and services migrate between Enterprise versions, and what removal operations actually delete
metadata:
  type: reference
---

Rules learned migrating services and web maps between ArcGIS Enterprise versions.
See [[arcgis-docs]] for links and recipes, [[arcgis-symbols]] for the calls.

## MSD vs MXD — the core rule
- **An `.msd` cannot be published to Portal directly**, and cannot be turned back into a
  modern publishing draft — it is a compiled legacy (ArcGIS 10.x server) artifact. Portal
  publishes web-layer items, normally from an `.sd`, an ArcGIS Pro document, or a service
  on a federated server.
- Convert from the **original `.mxd`**: `importDocument` reads `.mxd` but raises `OSError`
  on `.msd`. A service-manifest export pairs each `.msd` with its `.mxd`, so convert an
  `.msd` via its sibling `.mxd`.
- `arcpy` has no "open an `.mxd` as a project" call. A base `.aprx` is required: copy a
  blank template, open it, `importDocument(mxd)`, save.

## Publishing workflow
```
Original MXD → APRX (data sources repointed) → web-layer sharing draft → SD → publish via Portal
```
- Use `map.getWebLayerSharingDraft("FEDERATED_SERVER", "MAP_IMAGE"|"FEATURE", name)`, not
  the older `arcpy.sharing.CreateSharingDraft("STANDALONE_SERVER", "MAP_SERVICE")`.
- Then `exportToSDDraft` → `arcpy.server.StageService` → publish **through the portal**
  (`gis.content.add({type: "Service Definition"}, data=sd).publish(overwrite=True)`).
  Portal-direct publishing routes the service to the federated server and creates the
  item; prefer it over uploading to a specific server.
- To reproduce a source service, match its name, `serverFolder`, and capabilities.
  Feature access is enabled by editing the `.sddraft` XML (`TypeName == FeatureServer` →
  `Enabled = true`).
- **Reference-mode publishing** (`copyDataToServer=False`) requires the enterprise
  database to be registered with the federated server first. Analyzer warning 24011 means
  it is not, and data would be copied.
- Whether to reference or copy data is a **project decision** — record it, with the
  reason, in `project_codebase.md`.

## Recurring migration gotchas (check for every map / service batch)
1. **Not every service is backed by an enterprise geodatabase.** Some layers use a file
   geodatabase or rasters bundled with the service. Copying only `.mxd`/`.msd` leaves
   them behind; the converted project then has broken layers and staging fails with
   `ERROR 001272 … "Layer's data source is inaccessible"`. Identify these up front and
   decide: copy the data, register a data store, or drop as legacy.
2. **Legacy duplicates.** A web map often carries an old and a new version of the same
   service. The old one is usually the file-based one that breaks — check whether a newer
   equivalent already exists on the target before fixing the old one.
3. **Document name ≠ service name.** Resolve a service's source document via its
   **manifest**, never by name.
4. **Match web maps by exact title.** A free-text search pulls in unrelated maps.
5. **When checking whether a service already exists on the target, search by the
   repointed (target) URL**, not the source URL — otherwise nothing is ever detected.
6. **`ConvertWebMapToArcGISProject` aborts on the first unreachable service**, and
   anonymous reachability probes fail on secured services. Convert, drop the offending
   layer(s), retry.
7. **A project-level `updateConnectionProperties` over-matches.** It matches by
   server/instance, so a map spanning several databases on one server gets all of them
   repointed to the same target. Repoint per layer. Recipe in [[arcgis-docs]].

## Removal safety
- Unregistering a data item or unbinding it from a server (`removeFromServer`,
  `unregisterItem`) drops **references only**; the underlying database is untouched.
- Only **managed** stores (`isManaged=True`) are owned by the server. Enterprise
  geodatabases registered `shared` are safe to unregister.
- `unregisterItem` with `force=True` breaks dependent services but deletes no data.
- Match data stores by exact name (case-insensitive) so auto-suffixed managed stores
  (`*_ds_xxxx`) are left alone.
