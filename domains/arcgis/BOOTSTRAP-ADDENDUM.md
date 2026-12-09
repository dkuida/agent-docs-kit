# Bootstrap addendum — ArcGIS domain

> Paste this after the general `BOOTSTRAP-PROMPT.md`. It applies in addition to it.
> If the general prompt was not pasted in this session, read `BOOTSTRAP-PROMPT.md` (copied
> next to this file) and follow it first: every general step, rule and convention holds
> here too. Merging `AGENTS.arcgis.md` adds to `AGENTS.md`; it replaces nothing in it.

This is an ArcGIS project. Four pre-seeded memory files were copied into `memory/`:
`arcgis_docs.md`, `arcgis_symbols.md`, `arcgis_principles.md`, `arcgis_python_env.md`.

On the first run, in addition to the general steps:

1. **Index them.** Add one line per file to `memory/MEMORY.md`.
2. **Merge `AGENTS.arcgis.md`** into `AGENTS.md` (its "Running", "Conventions", and memory
   table items go into the matching sections), fill in its placeholders, then delete
   `AGENTS.arcgis.md`.
3. **Carry the "Ongoing" table below into `AGENTS.md`**: one bullet per row in its "keep in
   sync" list, nothing dropped or summarised away. This addendum is deleted together with
   `BOOTSTRAP-PROMPT.md` (general step 9), and after that `AGENTS.md` is the only place
   these rules live.
4. **Fill in `arcgis_python_env.md`** with the actual interpreter path — ask me if it is
   not discoverable.
5. **Build `memory/api_map.md` from the code**, not from the catalog: list only symbols
   this project actually calls, each with its wrapper. Use `arcgis_symbols.md` to fill in
   the "What it does" column and gotchas.
6. **Treat the seeded content as unverified for this installation.** It was observed on
   ArcGIS Pro 3.x and Enterprise 10.7 → 11.5. Line references into library source are
   version-specific — re-check them before quoting.

Ongoing, in addition to the general rule (carried into `AGENTS.md` in step 3):

| When this happens | Update |
|-------------------|--------|
| A new ArcGIS symbol or endpoint is used | `api_map.md` (with wrapper); add it to `arcgis_symbols.md` if it is missing or its gotcha is new |
| An ArcGIS doc page or library source file was consulted | `arcgis_docs.md` |
| A seeded recipe or fact turns out wrong on this version | correct it in place and note the version |
| A domain rule is learned (what can / cannot be published, migrated, removed) | `arcgis_principles.md` |
| A batch of items is processed one by one (services, maps, databases) | a running `<topic>_inventory.md`: per-item status plus the recurring gotchas, so the same mistake is not repeated on the next item |
