# Domain overlay — ArcGIS from TypeScript (arcgis-ts)

Adds starting knowledge for **backend / Node projects that call ArcGIS Enterprise from
TypeScript** (ArcGIS REST JS): how people and jobs authenticate, how a login gate decides,
and how to test against a mock portal instead of the live one.

Out of scope: browser map UIs (Maps SDK for JavaScript), Experience Builder (`exb` overlay),
Enterprise administration and publishing (`arcgis` overlay, Python). This overlay stands
alone; apply `arcgis` as well if the project also administers the portal.

## What it adds

| File | Holds |
|------|-------|
| `BOOTSTRAP-ADDENDUM.md` | paste after the general bootstrap prompt: how to merge this overlay, and the ongoing sync rules |
| `AGENTS.arcgis-ts.md` | items to merge into the repo's `AGENTS.md` (Running, Conventions, memory-table rows) |
| `memory/arcgis-ts_principles.md` | auth patterns: identities, login gate, user token vs app token, read-only tokens |
| `memory/arcgis-ts_testing.md` | testing against a mock portal: what to reproduce, record / replay rules |
| `memory/arcgis-ts_docs.md` | Esri documentation pages that were actually used |
| `memory/arcgis-ts_env.md` | runtime and toolchain, and why |

Not yet included, on purpose: a REST JS symbol catalog and the list of Enterprise REST
quirks. The first source only showed them through a mock and two spikes; they are added when
a second repo with real code against a real portal confirms them (merge mode).

## How to apply

1. Copy the contents of `general/` into the repo root.
2. Copy `domains/arcgis-ts/memory/*` into the repo's `memory/`, and `AGENTS.arcgis-ts.md` and
   `BOOTSTRAP-ADDENDUM.md` into the repo root.
3. In an agent session, paste `BOOTSTRAP-PROMPT.md` followed by `BOOTSTRAP-ADDENDUM.md`.

`init arcgis-ts <repo root>`, run from the kit root, does steps 1–2 (once the overlay is in the kit).

## Versions

| | Observed on | Docs range (reported) |
|--|-------------|-----------------------|
| ArcGIS Enterprise | 11.5 (portal reports `currentVersion` `2025.1`), portal + federated server, built-in identity store | app authentication (client credentials, item-access privileges) and API keys: Enterprise **11.4+** |
| ArcGIS REST JS | 5.1.0 (`@esri/arcgis-rest-request`, `-portal`, `-feature-service`) | — |
| Node.js | 22.18+ (type stripping), runs on 24 | — |

Everything here is a starting point. Verify against the installed versions before relying
on it, and correct the file when it differs.

## How it relates to the general files

- `memory/api_map.md` stays the single map of what **this project** calls and where it is
  wrapped; build it from the project's code.
- `memory/docs.md` stays for non-ArcGIS libraries; ArcGIS links go in `arcgis-ts_docs.md`.
