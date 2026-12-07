---
name: api-map
description: Every external SDK symbol, endpoint, query, and CLI call in use — which component wraps it, what it does
metadata:
  type: project
---

Each external call is wrapped in one place. See [[project-codebase]] for the structure
and [[docs]] for documentation links and recipes.

## `<library / SDK name>` — <area>

| Symbol | Wrapped in | What it does |
|--------|-----------|-------------|
| `<client.method(arg, key=)>` | `<path/file>` `<Class.method>` | <effect, return shape, gotcha> |

**Flow (`<Class.use_case>`):** <a → b → c, and why in that order.>

## Direct REST / HTTP — in `<path/file>` `<Class>`

| Endpoint | Method | What it does |
|----------|--------|-------------|
| `<VERB /path/{param}>` | `<our_method>` | <effect, key response fields> |

## Database / SQL — in `<path/file>`

| Query / object | Wrapped in | What it does |
|----------------|-----------|-------------|
| `<table / statement>` | `<Class.method>` | <effect> |

## Subprocess / CLI / file formats

| Command / format | Wrapped in | What it does |
|------------------|-----------|-------------|
| `<tool --flag>` | `<Class.method>` | <effect> |

## Notes
- <auth / token lifetime and reuse, TLS settings, rate limits, retries, quirks>
