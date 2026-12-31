# Document, Layers, Viewport & Export Commands

This page documents the remaining 12 engine commands covering document lifecycle, CAD layers, and 3D viewport controls, followed by the export/render RPCs and all `hcad` headless CLI subcommands.

## Document Lifecycle Commands (`doc.*`)

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `doc.new` | `new` | Create a new empty part document and reset camera | `{"name":"Untitled Part"}` |
| `doc.sample` | `sample` | Load a built-in sample (`bracket`, `apartment`/`plan`, `flange`, `sketch`/`lbracket`, `gear`) | `{"sample":"bracket"}` |
| `doc.info` | `info` | Summarize features, sketches, triangles, and volume | `{}` |
| `doc.measure` | `measure` | Compute exact volume, surface area, centroid, and bounding box | `{}` |
| `doc.undo` | `undo` | Undo the previous modeling or drafting operation | `{}` |
| `doc.redo` | `redo` | Redo the previously undone operation | `{}` |

```text
new Housing
sample flange
info
measure
undo
redo
```

## Layer Management (`layer.*`)

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `layer.add` | `LA`, `LAYER` | Create (if missing) and activate a named CAD layer | `{"name":"NOTES"}` |

```text
LA WALLS
LA ELECTRICAL
layer.add {"name":"CENTERLINES"}
```

## Viewport & Camera Commands (`view.*`)

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `view.preset` | `view` | Switch camera preset (`iso`, `front`, `back`, `top`, `bottom`, `left`, `right`) | `{"preset":"iso"}` |
| `view.orbit` | *(JSON only)* | Orbit camera by delta yaw and pitch degrees | `{"dyaw":15,"dpitch":10}` |
| `view.zoom` | *(JSON only)* | Zoom camera by multiplicative factor (`<1` zooms in) | `{"factor":0.85}` |
| `view.fit` | `fit`, `ZE`, `zoom` | Zoom Extents — frame camera to fit current solid/drawing extents | `{}` |
| `view.mode` | `mode` | Set viewport shading mode (`shaded`, `edges`, `wireframe`/`wire`, `xray`/`x-ray`, `gooch`) | `{"mode":"edges"}` |

```text
view iso
mode gooch
ZE
view.orbit {"dyaw":30,"dpitch":-10}
view.zoom {"factor":0.8}
```

## Export, Plot & Render RPCs (`export.*`)

File export, inline text export, Paper-Space PDF plotting, and headless PNG rendering are exposed on the `export` OSchema domain (`services/blood_cad/oschemas/export/`):

| RPC Method | Request Fields | Supported Formats / Options |
|---|---|---|
| `export.export_file` | `document_id`, `path`, `format?`, `view?` | `stl`, `stl_ascii`, `obj`, `step`, `threemf`, `dxf`, `svg`, `pdf`, `bcad` |
| `export.export_text` | `document_id`, `format`, `view?` | Returns exported ASCII CAD/SVG/PDF/JSON payload inline |
| `export.render_png` | `document_id`, `path`, `width?`, `height?`, `view?`, `mode?`, `theme?` | Software z-buffered RGBA8 PNG (`dark` or `light` theme) |

In the desktop workbench (`hcad_ui`), press **`⌘E`** for **Export Model** or **`⌘P`** for **Plot PDF Sheet** to plot Paper-Space layouts or 3D views directly.

## Headless CLI Subcommands (`hcad`)

### Daemon & Service Lifecycle Flags

| Flag | Purpose |
|---|---|
| `hcad --server [NAME]` | Run the headless OSchema binary RPC daemon on `rpc_bin.sock` |
| `hcad --start` / `--stop` / `--restart` | Start, stop, or restart the daemon via `hero_proc` (or `screen` fallback) |
| `hcad --status` / `--logs` / `--health` | Inspect daemon status, recent logs, or health metrics |
| `hcad --meta` / `--version` / `--help` | Print embedded OSchema metadata, build version, or CLI usage |

### Modeling, Inspection & Export Subcommands

| Subcommand | Purpose |
|---|---|
| `hcad info <file>` | Inspect a `.bcad`, `.stl`, `.obj`, or `.dxf` file (features, sketches, bounds, volume, area) |
| `hcad new <out.bcad> [--sample NAME]` | Create a new empty or sample (`bracket`, `apartment`, `flange`, `sketch`, `gear`) project |
| `hcad build <in.bcad> [--out FILE]` | Rebuild the parametric feature tree, report errors/mass properties, and optionally export |
| `hcad export <in.bcad> <out> [OPTS]` | Export to `.stl`, `.obj`, `.step`/`.stp`, `.3mf`, `.dxf`, `.svg`, `.pdf`, or `.bcad` |
| `hcad render <in.bcad> <out.png> [OPTS]` | Render a 3D software-rasterized PNG preview |
| `hcad measure <file> [--json]` | Measure volume, surface area, centroid, dimensions, and triangle count |
| `hcad run [OPTS]` | Execute `--cmd` / `--script` commands headlessly, then `--save`, `--export`, and/or `--render` |
| `hcad commands [--json]` | Print all 57 registered engine commands and their JSON parameter schemas |
| `hcad help` | Display full CLI usage summary |

### Common CLI Options

| Option | Applies To | Values / Default |
|---|---|---|
| `--ascii` | `build`, `export`, `run` | Write ASCII STL instead of compact binary STL |
| `--view <preset>` | `build`, `export`, `render`, `run` | `iso` (default), `front`, `back`, `top`, `bottom`, `left`, `right` |
| `--mode <mode>` | `render`, `run` | `edges` (default), `shaded`, `wireframe`, `xray`, `gooch` |
| `--theme <theme>` | `render`, `run` | `dark` (default), `light` |
| `--width <px>` / `--height <px>` | `render`, `run` | Output PNG dimensions (`16`–`4096`, default `800×600`) |
| `--in <file.bcad>` / `--sample <name>` | `run` | Load an existing project or built-in sample before running commands |
| `--cmd '<line>'` / `--script <file.cad>` | `run` | Execute one or more commands (repeatable `--cmd`) or a script file |
| `--save` / `--export` / `--render` | `run` | Persist `.bcad`, export CAD/vector format, and/or render PNG after execution |
