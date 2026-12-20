---
name: arcgis-ts-env
description: Runtime and toolchain for TypeScript projects calling ArcGIS Enterprise, and why
metadata:
  type: project
---

| Need | Why |
|------|-----|
| **Node ≥ 22.18** | type stripping on by default: `.ts` runs without a build step; `process.loadEnvFile` reads `.env` (does not override shell variables) |
| npm | dependencies; REST JS v5 is ESM-only, so `"type": "module"` |
| GitHub SSH access | only when dependencies are installed from private git tags (npm resolves them to `git+ssh`) |
| `openssl` | only to make a self-signed certificate for a local HTTPS mock (Node cannot create X.509 certificates); Git for Windows ships one |
| network path to the portal | only for live checks and recording, never for unit tests |

**Git Bash on Windows:** arguments that start with `/` are rewritten to Windows paths
(`/portal` → `C:/Program Files/Git/portal`). Set `MSYS_NO_PATHCONV=1` when passing URL
paths on the command line.
