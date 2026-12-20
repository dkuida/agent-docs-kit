---
name: arcgis-ts-testing
description: Testing ArcGIS Enterprise clients against a mock portal — what the mock must reproduce, how to record and replay a real portal safely
metadata:
  type: reference
---

The overlay author uses a private mock-portal tool (not public); the rules below hold for any
mock. See [[arcgis-ts-principles]] for the identities tested.

## Rules

- **Unit tests never call the live portal.** Start the mock in-process on port `0` (free port),
  with the **same path prefixes as the target site** (e.g. `/<portal path>`, `/<server path>`), and
  point the code at the mock's URLs. Close it at the end.
- **A mock reproduces a behaviour only after it was observed on a real Enterprise**, with the
  version recorded and a check that asserts it. Esri's docs and the server disagree in places;
  never "correct" a mocked behaviour to the docs without a live check.
- The mock needs fixed identities for every path the code uses: a group member, a non-member,
  a read-only user, a write-capable user, an app (client id + secret → token), an API key, an
  invalid token, and a way to revoke a token mid-test.

## Recording a real portal (verified)

Record mode = a proxy in front of the real portal and server that saves replies for offline
replay. What the obvious proxy gets wrong, and the working rules:

1. **Rewrite URLs in both directions, in every form.** Clients send URLs inside requests (the
   federated token exchange sends `serverUrl`; the `Referer` header), and replies carry URLs
   plain, URL-encoded and without a scheme (a host-name field). Rewrite all three forms, longest
   first: `https://host/gis` is a prefix of `https://host/gisportal`.
2. **Store placeholders** (`{{portal}}`, `{{server}}`, and a host-only form) instead of the
   mock's own URL, so a recording replays on any port and prefix.
3. **Never save:** token endpoints (`generateToken`, `oauth2/token`), `community/self`,
   `community/users/*`, the `user` block of `portals/self` (the real person's profile), token
   parameters in the replay key, JSON keys named like secrets. Feature attributes are real data:
   redact chosen fields, and keep recordings out of git.
4. **Key** = method + path + sorted parameters minus `token`, `callback`, `_ts`. Save binary
   replies (`f=pbf`) as base64.
5. **Replay keeps the auth rules:** a reply recorded with a token is served only to a valid
   mock token, so tests of refusals still work offline. Auth endpoints always come from the mock.
6. **Read-only by default, decided by operation, not HTTP method.** Clients POST reads (REST JS
   POSTs `…/info`; long queries go as POST), so "GET only" breaks recording. Refuse known write
   operations (`applyEdits`, `addFeatures`, `deleteItems`, `share`, …), `/admin` and `/portaladmin`,
   PUT / DELETE / PATCH, and POSTs that are not a known read. Forward writes only on an explicit
   per-run flag, never from a settings file.
7. **Admit read-only tokens only** (the check in [[arcgis-ts-principles]]); the write-block list
   can miss an operation, a token that cannot write cannot do damage.

## Packaging a TypeScript test tool from git (verified)

- Node does not strip types under `node_modules`, so a TypeScript library installed from a git
  tag must ship JavaScript: `"prepare": "tsc"` builds `dist/` on install; point `exports` / `bin`
  at `dist/`.
- After changing the tag in `package.json`, `npm install` keeps the commit locked in
  `package-lock.json`. Upgrade with `npm install -D github:<owner>/<repo>#vX.Y.Z`, then check with
  `npm ls <package>`. A package with `exports` hides its `package.json` from `require`.
