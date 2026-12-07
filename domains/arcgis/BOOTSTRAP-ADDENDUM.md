# Bootstrap addendum — ArcGIS domain

> Paste this after the general `BOOTSTRAP-PROMPT.md`. It applies in addition to it.

This is an ArcGIS project. Four pre-seeded memory files were copied into `memory/`:
`arcgis_docs.md`, `arcgis_symbols.md`, `arcgis_principles.md`, `arcgis_python_env.md`.

On the first run, in addition to the general steps:

1. **Index them.** Add one line per file to `memory/MEMORY.md`.
2. **Merge `AGENTS.arcgis.md`** into `AGENTS.md` (its "Running" and "Conventions" items
   go into the matching sections), fill in its placeholders, then delete
   `AGENTS.arcgis.md` and this addendum from the repo.
3. **Fill in `arcgis_python_env.md`** with the actual interpreter path — ask me if it is
   not discoverable.
4. **Build `memory/api_map.md` from the code**, not from the catalog: list only symbols
   this project actually calls, each with its wrapper. Use `arcgis_symbols.md` to fill in
   the "What it does" column and gotchas.
5. **Treat the seeded content as unverified for this installation.** It was observed on
   ArcGIS Pro 3.x and Enterprise 10.7 → 11.5. Line references into library source are
   version-specific — re-check them before quoting.

Ongoing, in addition to the general rule:

| When this happens | Update |
|-------------------|--------|
| A new ArcGIS symbol or endpoint is used | `api_map.md` (with wrapper); add it to `arcgis_symbols.md` if it is missing or its gotcha is new |
| An ArcGIS doc page or library source file was consulted | `arcgis_docs.md` |
| A seeded recipe or fact turns out wrong on this version | correct it in place and note the version |
| A domain rule is learned (what can / cannot be published, migrated, removed) | `arcgis_principles.md` |
| A batch of items is processed one by one (services, maps, databases) | a running `<topic>_inventory.md`: per-item status plus the recurring gotchas, so the same mistake is not repeated on the next item |
