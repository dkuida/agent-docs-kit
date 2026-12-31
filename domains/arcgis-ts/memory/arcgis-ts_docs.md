---
name: arcgis-ts-docs
description: Esri documentation pages actually used, and REST JS / Enterprise recipes (token expiry, app token, errors, full-layer reads) for a TypeScript backend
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

## Layers

| Topic | URL |
|-------|-----|
| Query a feature service layer (`returnIdsOnly`, `resultOffset`, `exceededTransferLimit`) | https://developers.arcgis.com/rest/services-reference/enterprise/query-feature-service-layer/ |

## Recipes

REST JS 5.1.0 on Enterprise 11.5. "(verified)" ran against a live portal; "(reported)" ran only
against a mock. More in [[arcgis-ts-principles]] and [[arcgis-ts-testing]].

**`ArcGISIdentityManager.fromToken` needs a real, future `tokenExpires` (verified).** Leaving it out
looks fine on portal calls, but the first call to a federated server throws `reading 'getTime'`.
A past value silently drops the token: requests go out unauthenticated (portal
`COM_0019 Not logged in`, server `499`).
1. Have the front end send the expiry with the token, and check that it is in the future before
   building the identity. Do not invent one.
2. If the backend only checks who the user is, skip `fromToken`: POST `community/self` with
   `X-Esri-Authorization: Bearer <token>`, which needs no expiry (reported).

**App token on Enterprise (verified).** `ApplicationCredentialsManager.fromCredentials({ clientId,
clientSecret, portal, duration })`: set `portal` to `<portal>/sharing/rest` (the default is ArcGIS
Online); `duration` is in **minutes**.

**`ApplicationCredentialsManager` never recovers from a failed token request (verified in 5.1.0
with a simulated outage).** `refreshToken` clears `_pendingTokenRequest` only on success, so after
one failure every `getToken` returns the same rejection without contacting the portal, even once
the portal is back. A long-running job stays broken until restart.
1. When getting a token fails, discard the manager and build a new one with `fromCredentials` for
   the next attempt.
2. Or request `oauth2/token` directly and cache only a successful grant.
3. Test it: fail the first token request, let the second succeed, and expect a token. Re-check after
   a REST JS upgrade.

**Minting user tokens with `generateToken` from Node (verified: both fail).** `client=referer`
fails; `client=requestip` passes the portal but fails the federated-server exchange. Use the token
from the person's normal portal sign-in.

**Telling an outage from a rejected token (reported).** On an HTTP error, REST JS puts the status in
`code` as a string (`HTTP 503 …`) and the ArcGIS body in `response`. Reading the body code first can
turn an outage into a sign-in failure.
1. `code` matches `HTTP 5xx` → outage (`503`).
2. Otherwise use `response.error.code`, then the HTTP status. This keeps a `498` sent inside HTTP
   `200`.
3. No usable code (network error, timeout) → outage, never "not signed in".

**Reading a whole layer without silent gaps (reported).** Paging until a short page can lose or
repeat rows if the layer changes meanwhile, and a failed page can pass for the end.
1. Query `returnIdsOnly=true`; check the ID field is the expected one and the IDs are unique.
2. Page with `resultOffset`, `resultRecordCount` and `orderByFields=<OID> ASC`. Reject an unknown
   or repeated ID, an empty page, or an `exceededTransferLimit` that disagrees with the rows left.
3. Query the IDs again and reject the read if they changed.
4. Replace stored data only after all of this passes, in one transaction; on failure keep the last
   good copy. Matching IDs do not prove that attributes stayed the same during the read.
