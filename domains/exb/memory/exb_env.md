---
name: exb-env
description: Which ArcGIS Experience Builder installation and toolchain this widget is built, run, and tested with, and why it cannot be built on its own
metadata:
  type: project
---

Build and run this widget with the ArcGIS Experience Builder (ExB) Developer Edition
installation at `<exb>` — version `<exbVersion from <exb>/version.json>`, ArcGIS Maps SDK
for JavaScript `<version>`, Node.js `<version>`.

**Why:** a widget has no build of its own. The framework's webpack in `<exb>/client`
discovers extension repos, compiles their widgets, and supplies `jimu-*`, React, and the
Maps SDK as externals at run time. The widget folder is reached through
`<exb>/client/<extension repo>` — `<a real folder | a symlink or junction to the git repo>`.

**How to apply:**

| Task | Where | Command |
|------|-------|---------|
| Install (also runs `npm ci` in the extension repo and in each widget that has a `package-lock.json`) | `<exb>/client` | `npm install` |
| Watch build (development) | `<exb>/client` | `npm start` |
| One-off build | `<exb>/client` | `npm run build:dev` / `npm run build:prod` (output `dist-prod/`) |
| Lint (flat config, `eslint.config.js`) | `<exb>/client` | `npm run lint` |
| Tests | `<exb>/client` | `npm test` (all, `--runInBand`) / `npx jest <path to test>` |
| Serve the builder and apps | `<exb>/server` | `npm start` |

- Builder URL: `<URL>`. Sign-in: `<portal / ArcGIS Online organisation — name only, no credentials>`.
- Build output of this widget: `<exb>/client/dist/widgets/<widget>/`. If it is missing or
  stale after a change, the watch build is not running or needs a restart.
- Restart `npm start` in `client/` after adding a widget folder or an entry file
  (`setting.tsx`, `builder-support.tsx`, an action, an extension).
- Tests resolve `jimu-*` to `<exb>/client/dist/…`, so a build must exist before they run;
  `esri/*` and `@arcgis/core/*` are replaced by a mock. Tests match `*.test.ts(x)` /
  `*.spec.ts(x)`.
- Build switches (environment variables): `TSCHECK=true` type-checks, `IS_DE=true`
  Developer Edition build, `IS_PORTAL=true` portal build, `ARCGIS_JSAPI_URL` overrides the
  Maps SDK URL, `OUTPUT_FOLDER` overrides the output folder.
- Who starts the client and server processes: `<the human | the agent>`.
- How a change is verified: `<in the builder / in the launched app / by tests>`.

Seeded from ExB Developer Edition 1.17.0 (Maps SDK 4.32); re-check `package.json`
`scripts` in `client/` and `server/` on the installed version.
