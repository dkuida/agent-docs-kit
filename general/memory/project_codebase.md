---
name: project-codebase
description: Current state of the <project-name> codebase — structure, what each component does, which use cases work
metadata:
  type: project
---

## Purpose
<One or two lines.>

## Architecture
<Layering rule and call direction. Why it is shaped this way.>

```
<root>/
  <package>/     <role>
    <file>      <Class / functions>   (<one-line responsibility>)
  <file>      <role>
```

## Use-case status
- **<use case>** (`<entry point>` → `<Class.method>`) — <status>. <How it works, in a few
  dense sentences: the steps, the non-obvious decisions and **why** they were made, what
  was verified and how.> See [[api-map]] / [[docs]].

## Notes
- <how to run; safe defaults; known non-bugs>

## Configuration
| Variable | Used by | Purpose |
|----------|---------|---------|
| `<VAR>` | `<file / function>` | <purpose (default `<value>`)> |
