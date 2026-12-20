---
name: arcgis-ts-docs
description: Esri documentation pages actually used for ArcGIS Enterprise authentication from a TypeScript backend
metadata:
  type: reference
---

Only pages that were used. See [[arcgis-ts-principles]] for what was learned from them.

## Authentication

| Topic | URL |
|-------|-----|
| App authentication (client credentials) | https://developers.arcgis.com/documentation/security-and-authentication/app-authentication/ |
| API key authentication | https://developers.arcgis.com/documentation/security-and-authentication/api-key-authentication/ |
| Developer credentials on Enterprise | https://developers.arcgis.com/documentation/security-and-authentication/developer-credentials/developer-credentials-enterprise/ |
| REST authentication operations (`generateToken`, `oauth2/token`) | https://developers.arcgis.com/documentation/security-and-authentication/reference/rest-authentication-operations/ |
| `community/self` | https://developers.arcgis.com/rest/users-groups-and-items/self/ |

The `community/self` page does not say what an app token or API key gets back; the answer
(`appInfo`, no user) was observed, see [[arcgis-ts-principles]].

## Recipes

None yet beyond those in [[arcgis-ts-principles]] and [[arcgis-ts-testing]].
