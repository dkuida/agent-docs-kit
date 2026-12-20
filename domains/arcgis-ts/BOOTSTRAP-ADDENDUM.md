# Bootstrap addendum — arcgis-ts

Paste after the general `BOOTSTRAP-PROMPT.md`. If it was not pasted, read and follow
`BOOTSTRAP-PROMPT.md` first: this addendum adds to its steps, rules and conventions and
never replaces them.

## Merging the overlay

1. The seeded files are `memory/arcgis-ts_principles.md`, `memory/arcgis-ts_testing.md`,
   `memory/arcgis-ts_docs.md`, `memory/arcgis-ts_env.md`. Index each in `memory/MEMORY.md`
   (one line each).
2. Merge `AGENTS.arcgis-ts.md` into `AGENTS.md` (Running, Conventions, rows of the memory
   table), then delete `AGENTS.arcgis-ts.md`. Items labelled *default* are the overlay
   author's preferences: keep them unless the repo already does otherwise, and say which
   in the report.
3. Carry every row of the "Ongoing" table below into the "keep in sync" list of
   `AGENTS.md`: this addendum is deleted with the general prompt once the report is confirmed.
4. Build `memory/api_map.md` from the project's own code: every ArcGIS REST endpoint and
   REST JS function it actually calls, with the component that wraps it. Do not copy rows
   from the seeded files.
5. Treat seeded content as **unverified for this installation**: Enterprise version,
   identity store and REST JS version may differ. Mark a fact verified here only after it was
   observed here.
6. Report: which seeded facts the code already confirms, which it contradicts (show both,
   with versions; do not overwrite), and which identities (user token, app token, API key)
   the project uses.

## Ongoing — when X happens → update Y

| When | Update |
|------|--------|
| a new identity or token path is used (user, app, API key, service account) | `arcgis-ts_principles.md`, and the login gate's rules if it changes who may sign in |
| a portal behaviour is observed live that tests depend on | the mock (a check that reproduces it), `arcgis-ts_testing.md` with the Enterprise version |
| a REST JS function or ArcGIS REST endpoint is called for the first time | `api_map.md` with its wrapper |
| a REST JS or Enterprise gotcha cost time | a recipe in `arcgis-ts_docs.md` (verified / reported) |
| an Esri documentation page was used | `arcgis-ts_docs.md`, the specific page |
| Enterprise, REST JS or Node version changes | `arcgis-ts_env.md`, and re-check the facts marked with the old version |
