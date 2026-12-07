# Code Index — <project-name>

> Quick-reference for every file, what it does, and which use case it serves.

---

## Project Purpose

<What the project does, in two or three lines.>

**Planned phases:**
1. <phase> (<status>)
2. <phase> (<status>)

---

## Architecture

<Layering rule and allowed call direction, one paragraph.>

```
<layer>     <paths>          (<role>)
<layer>     <paths>          (<role>)
```

---

## File Map

### <Layer / package 1> (e.g. entry points)

| File | Use case | Status |
|------|----------|--------|
| `<file>` | `<function(args=defaults)>` → `<what it calls>` | <Done / Working / WIP / Not started> |

### <Layer / package 2>

| File | Class | Wraps / does |
|------|-------|--------------|
| `<file>` | `<Class>` | <responsibility; key methods> |

### Config / utilities

- `<file>` — <what it provides>

---

## Safety notes

<One short section per mutating/destructive use case: what it touches, what it never
touches, and why that is guaranteed.>

---

## Configuration

| Variable | Used by | Purpose |
|----------|---------|---------|
| `<VAR>` | `<file / function>` | <purpose (default `<value>`)> |

---

## Run / tooling

- Runtime / toolchain: **`<interpreter, SDK or environment>`** (<why>).
- <working directory, launch method, test command>

---

## Dependencies

| Package | Why |
|---------|-----|
| `<package>` | <what we use it for> |

---

## What's Next

1. <next item>
