# AGENTS.md additions — ArcGIS domain

Merge these items into the matching sections of `AGENTS.md`, then delete this file.

## Running (add)

- **Interpreter:** use a **cloned** ArcGIS Pro Python environment: `<path to clone>\python.exe`.
  Pro's default environment (`C:\Program Files\ArcGIS\Pro\bin\Python\envs\arcgispro-py3`)
  blocks package installs, so project dependencies cannot be added to it.
  See `memory/arcgis_python_env.md`.
- `GIS("pro")` uses the signed-in ArcGIS Pro session — Pro must be signed in to the
  intended portal before a flow runs.
- <TLS: state whether certificate verification is disabled for self-signed servers, and where>.

## Conventions (add)

- **`arcpy` is imported only in the resource-access modules that need it**, so flows that
  only use the `arcgis` API or REST never pay its load time or licence check.
- **Every use case that mutates a portal or server takes `dry_run`** and prints what it
  *would* do; the checked-in entry point defaults to the safe preview.
- **Removal and federation act on registrations / references only** — never delete a
  source database. Register enterprise geodatabases as `shared` (not managed).
- **`.sde` connection files are produced outside the code** (ArcGIS Pro UI or
  `arcpy.management.CreateDatabaseConnection`); the code only consumes them.
- **Resolve a service's source document through its manifest**, never by name.

## Memory / docs (add to the table)

| File | Holds |
|------|-------|
| `memory/arcgis_docs.md` | ArcGIS doc links, data-store operation map, verified recipes |
| `memory/arcgis_symbols.md` | catalog of `arcgis` / `arcpy` / REST symbols and their gotchas |
| `memory/arcgis_principles.md` | domain rules for publishing, migration, and safe removal |
| `memory/arcgis_python_env.md` | which Python environment to run with |
