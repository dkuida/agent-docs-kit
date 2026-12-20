---
name: arcgis-ts-principles
description: Auth patterns for a backend calling ArcGIS Enterprise — which identity each request uses, how a login gate decides, which tokens count as read-only
metadata:
  type: reference
---

Observed on Enterprise 11.5 with REST JS 5.1.0 unless marked (reported). See
[[arcgis-ts-docs]] for the pages, [[arcgis-ts-testing]] for testing these paths.

## Identities

| Identity | How it is obtained | `community/self` answers | Use for |
|----------|--------------------|--------------------------|---------|
| **user token** | the person signs in to the portal; the front end passes the token to the backend | the user: `username`, `groups`, `userLicenseTypeId`, `role`, `privileges` | every request made on a person's behalf |
| **app token** | OAuth 2.0 client credentials: `POST <portal>/sharing/rest/oauth2/token` with `client_id`, `client_secret`, `grant_type=client_credentials` from a developer-credentials item | `appInfo` only, **no `username`**; `appInfo.privileges` lists item access as `portal:app:access:item:<itemId>` | work with no person: scheduled sync, post-processing, analysis |
| **API key** | generated on a developer-credentials item | `appInfo` only, **no `privileges` listed** | avoid where rights must be checked (see below) |

App authentication and API keys on Enterprise: 11.4+ (reported, Esri docs).

## Rules

- **People's requests run with their own token** (verified: paged feature reads with a Viewer's
  token). Portal sharing then decides what each person sees; no shared service account is needed
  for people, and no user seat or password for jobs.
- **Jobs use an app token** (verified: the same reads with a client-credentials token). The
  client secret lives in the credential store; the token is short-lived (`duration` / `expiration`
  in minutes) and re-requested, never stored.
- **A login gate must require a `username` and an allowed group** (verified, 8 cases: member
  passes; no token, invalid token, app token, non-member, empty or wrong allow-list refused).
  A successful `community/self` is not enough: an app token gets HTTP 200 with `appInfo` and no
  user. Judge the reply body: any `error` member means unauthenticated, whatever the HTTP status.
  Compare **group ids**, not titles (titles are not unique and can be renamed).
- **Pass the caller's identity down** to the component that calls ArcGIS; never let it pick an
  identity of its own. Cache an identity per token (hash of the token as key, never the raw
  token): building one costs at least one portal round trip.

## Read-only tokens (verified)

To decide whether a token can change anything (e.g. before letting a tool forward its calls),
ask `community/self` with it:

1. User with `userLicenseTypeId` starting `viewer` (observed: `viewerUT`) → read-only.
2. Other user: refuse if any privilege matches `features:user:edit|fullEdit|manageEditing`,
   `portal:user:createItem`, `portal:user:shareTo*`, `portal:publisher:*`, `portal:admin:*`.
3. `appInfo` with privileges that are **all** `portal:app:access:item:*` → read-only.
4. `appInfo` with **no privileges** (an API key): its rights are set on its developer-credentials
   item and are not visible here → cannot be checked → refuse. An empty list means "not shown",
   not "nothing allowed".
5. A server token obtained by exchanging a portal token inherits that token's verdict.

## Mapping onto the architecture (one source; reported)

Login gate = a security utility at the entry point, run before any manager. GIS calls live in
resource-access components that take the identity as an argument. The scheduler-side manager
owns the app-token identity; client-facing managers pass the user's.
