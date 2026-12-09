# Domain overlay — ArcGIS (Enterprise / Pro, Python)

Adds ArcGIS-specific starting knowledge on top of the general kit, for projects that
automate ArcGIS Enterprise (Portal, Server, data stores) or ArcGIS Pro with the `arcgis`
Python API, `arcpy`, and the admin REST API.

The general kit starts with empty skeletons. This overlay pre-seeds the memory with what
is expensive to rediscover in this domain: documentation deep links, the operation map
for registering / federating / removing data stores, verified recipes, and a catalog of
symbols with their gotchas.

## What it adds

| File | Holds |
|------|-------|
| `BOOTSTRAP-ADDENDUM.md` | paste after the general bootstrap prompt — tells the agent how to merge this overlay |
| `AGENTS.arcgis.md` | sections to merge into the repo's `AGENTS.md` (running, conventions) |
| `memory/arcgis_docs.md` | documentation links, operation maps, hard-won recipes |
| `memory/arcgis_symbols.md` | catalog of SDK / arcpy / REST symbols: what each does and its gotchas |
| `memory/arcgis_principles.md` | domain rules: map-document publishing, service migration gotchas, removal safety |
| `memory/arcgis_python_env.md` | which Python environment to run with, and why |

## How to apply

1. Copy the contents of `general/` into the repo root.
2. Copy `domains/arcgis/memory/*` into the repo's `memory/`, and `AGENTS.arcgis.md` and
   `BOOTSTRAP-ADDENDUM.md` into the repo root.
3. In an agent session, paste `BOOTSTRAP-PROMPT.md` followed by `BOOTSTRAP-ADDENDUM.md`.

`init arcgis <repo root>`, run from the kit root, does steps 1–2.

## How it relates to the general files

- `memory/api_map.md` stays the single map of what **this project** calls and where it is
  wrapped. `arcgis_symbols.md` is a reference catalog: when the project starts using a
  symbol, its row is added to `api_map.md` with the wrapper filled in.
- `memory/docs.md` stays for non-ArcGIS libraries. ArcGIS links and recipes go in
  `arcgis_docs.md`, which keeps growing as the project goes on.
- Everything here is a starting point observed on specific versions (ArcGIS Pro 3.x,
  Enterprise 10.7 → 11.5). Verify against the installed version before relying on it, and
  correct the file when it differs.
