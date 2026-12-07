---
name: arcgis-python-env
description: Which Python interpreter to use for running this project's ArcGIS code
metadata:
  type: project
---

Run this project's scripts with a cloned ArcGIS Pro environment: `<path to clone>\python.exe`.

**Why:** code that uses `arcpy` or `GIS("pro")` (the ArcGIS Pro signed-in session) must
run in an ArcGIS Pro Python environment. Pro's default environment
(`C:\Program Files\ArcGIS\Pro\bin\Python\envs\arcgispro-py3`) does **not** allow
installing packages, so project dependencies are missing there. A clone has them.

**How to apply:** use the clone for any script importing `arcgis` / `arcpy` plus project
modules. Do not use the default `arcgispro-py3` environment. Run from the project root if
configuration is loaded from a file there.
