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
4. **Ask the human to decide how the login gate treats a token** (skip only if the project has no
   user sign-in; then delete the "Gate result" item from `AGENTS.md`). Show what the code does now,
   if anything, and ask:

   > Should every request be checked with the portal, or may the result be cached?
   > - **Check every request:** a revoked token or removed group member is refused at once. Costs
   >   one portal call per request.
   > - **Cache per token:** fewer portal calls, but a revoked token keeps working until the entry
   >   expires. If so, for how long?

   Fill in the "Gate result" item in `AGENTS.md` with the answer, who decided, the date and the
   reason. Do not choose for them: without an answer, write "check every request (default, not
   decided)" and list it as an open question in the report. If the code does something else,
   report the difference; do not change the code during the bootstrap.
5. Build `memory/api_map.md` from the project's own code: every ArcGIS REST endpoint and
   REST JS function it actually calls, with the component that wraps it. Do not copy rows
   from the seeded files.
6. Treat seeded content as **unverified for this installation**: Enterprise version,
   identity store and REST JS version may differ. Mark a fact verified here only after it was
   observed here.
7. Report: the gate decision from step 4; which seeded facts the code already confirms, which it contradicts (show both,
   with versions; do not overwrite), and which identities (user token, app token, API key)
   the project uses.

## Ongoing — when X happens → update Y

| When | Update |
|------|--------|
| a new identity or token path is used (user, app, API key, service account) | `arcgis-ts_principles.md`, and the login gate's rules if it changes who may sign in |
| the gate decision (check every request / cache, or its lifetime) changes | the "Gate result" item in `AGENTS.md`, with who, when and why |
| a portal behaviour is observed live that tests depend on | the mock (a check that reproduces it), `arcgis-ts_testing.md` with the Enterprise version |
| a REST JS function or ArcGIS REST endpoint is called for the first time | `api_map.md` with its wrapper |
| a REST JS or Enterprise gotcha cost time | a recipe in `arcgis-ts_docs.md` (verified / reported) |
| an Esri documentation page was used | `arcgis-ts_docs.md`, the specific page |
| Enterprise, REST JS or Node version changes | `arcgis-ts_env.md`, and re-check the facts marked with the old version |
