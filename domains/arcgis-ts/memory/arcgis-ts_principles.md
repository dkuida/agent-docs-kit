---
name: arcgis-ts-principles
description: Auth patterns for a backend calling ArcGIS Enterprise — which identity each request uses, how a login gate decides, whether its result is cached, which tokens count as read-only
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

- **People's live GIS reads run with their own token** (verified: paged feature reads with a
  Viewer's token). Portal sharing then decides what each person sees; no shared service account is
  needed for people, and no user seat or password for jobs. For the other design, a local copy, see
  "Who reads the data".
- **Jobs use an app token** (verified: the same reads with a client-credentials token). The
  client secret lives in the credential store; the token is short-lived (`duration` / `expiration`
  in minutes) and re-requested, never stored.
- **A login gate must require a `username` and an allowed group** (verified, 8 cases: member
  passes; no token, invalid token, app token, non-member, empty or wrong allow-list refused).
  A successful `community/self` is not enough: an app token gets HTTP 200 with `appInfo` and no
  user. Judge the reply body: any `error` member means unauthenticated, whatever the HTTP status.
  Compare **group ids**, not titles (titles are not unique and can be renamed).
- **Pass the caller's identity down** to the component that calls ArcGIS; never let it pick an
  identity of its own.
- **Whether a gate result is cached is a project decision**, asked when the kit is initialized:
  see "Gate result: check every request or cache".
- **Changing a user's type (e.g. Creator → Viewer) revokes their tokens** (verified). A revoked
  token can look unexpired to the client, so only the portal can say whether it still works.

## Gate result: check every request or cache

The human decides; the choice and its reason are recorded in `AGENTS.md`.

| | Check every request | Cache per token |
|--|---------------------|-----------------|
| Revoked token, or user removed from the group | refused on the next request | still admitted until the entry expires |
| Cost | one `community/self` round trip per request | one per token per cache lifetime |
| Portal down | every request is refused (`503`) | cached users continue until their entry expires |
| Fits | personal or sensitive data, few users | many small requests, where a short delay in revocation is acceptable |

- **No decision yet → check every request.** It is the safe side and caching can be added later.
- **If cached:** the key is a hash of the token, never the raw token; the lifetime is one
  documented setting, short, and never longer than the token's own expiry; cache successes only,
  never a failure or a portal outage.
- **Either way, never share an identity between users.** The backend's own app token is a separate
  matter: reuse it until shortly before it expires.

## Who reads the data

| | Live read with the user's token | Scheduled copy read with an app token |
|--|---------------------------------|---------------------------------------|
| Who decides what a person sees | portal sharing, per layer | **only the login gate**: the copy does not inherit portal sharing |
| Portal or server down | reads fail | the copy still exists, but the gate cannot check users, so refuse |
| Freshness | live | as of the last complete copy; return that time with the data |
| Status | verified | app-token reads verified; the scheduled copy (reported, tested against a mock) |

With a copy, confirm that everyone the gate admits may see everything the app can read. The app
token never answers for a person, not even as a fallback when the user check fails.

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
