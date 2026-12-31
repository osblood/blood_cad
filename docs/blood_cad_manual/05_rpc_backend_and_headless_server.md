# OSchema RPC Backend and Headless Server

Blood CAD splits cleanly into two Hero binaries: **`hcad`** (`server/`, headless binary RPC daemon + CLI with zero GUI/GPU libraries) and **`hcad_ui`** (`ui/`, native GPU PoraUI desktop workbench). This lets `hcad` run on headless Linux servers, containers, CI nodes, and agent workstations over `rpc_bin.sock` without X11, Wayland, Vulkan, or EGL.

## Contract Layout (`services/blood_cad/`)

The service contract is defined in `services/blood_cad/` and embedded directly into the `hcad` binary via `oschema meta` (`--meta` and `hero_router` introspection):

```text
services/blood_cad/
├── service.otoml              # hero.service/1 manifest (hcad --server)
├── oschema -> oschemas        # symlink for hero_router discovery
└── oschemas/
    ├── intent.otoml           # module-level intent for blood_cad
    ├── document/              # 8 RPCs: create, open, list, info, save, close, undo, measure
    ├── model/                 # 26 RPCs: primitives, sketch (rect/circle/polygon/slot), solve, extrude, revolve, loft, hole, booleans, transforms, params, commands
    ├── export/                # 3 RPCs: export_file, export_text, render_png
    └── system/                # 2 RPCs: ping, health
```

## RPC Domains and Methods (39 Total)

Every mutating or read method checks caller identity via `rpcbin.Caller.who()` (accepting local Hero `box`, `admin`, or authenticated `user_key` callers), while `system/ping` is `@auth(public)`.

### `blood_cad.document` (8 methods)

| Method | Request | Response | Purpose |
|---|---|---|---|
| `document_create` | `DocumentCreate { name?, sample? }` | `DocumentInfo` | Create an empty or sample (`bracket`, `flange`, `sketch`, `gear`) part in memory |
| `document_open` | `DocumentOpen { path }` | `DocumentInfo` | Load a `.bcad` project file from disk into the workspace |
| `document_list` | *(none)* `@readonly` | `[DocumentInfo]` | List all open documents in the daemon |
| `document_info` | `document_id: str` `@readonly` | `DocumentDetails` | Return feature tree, sketches, mass properties, and rebuild errors |
| `document_save` | `DocumentSave { document_id, path? }` | `str` | Persist document as pretty-printed `.bcad` JSON |
| `document_close` | `DocumentClose { document_id }` | `bool` | Close an open document and release its workspace slot |
| `document_undo` | `DocumentUndo { document_id, redo? }` | `DocumentInfo` | Undo or redo the latest parametric modeling edit |
| `document_measure` | `document_id: str` `@readonly` | `MassProperties` | Compute exact volume, surface area, centroid, and bounding box |

### `blood_cad.model` (26 methods)

| Category | Methods |
|---|---|
| 3D Primitives | `add_box`, `add_cylinder`, `add_sphere`, `add_cone`, `add_torus`, `add_chamfer_box` |
| 2D Sketching | `sketch_rect`, `sketch_circle`, `sketch_polygon`, `sketch_slot`, `sketch_solve` |
| Sketch-to-Solid | `extrude`, `revolve`, `loft` |
| Booleans & Modifiers | `boolean_op` (`union`/`subtract`/`intersect`), `add_hole`, `transform`, `mirror`, `linear_pattern`, `circular_pattern`, `shell` |
| Feature Tree, Params & Engine | `feature_suppress`, `feature_delete`, `param_set`, `run_command`, `list_commands` (`@readonly`) |

### `blood_cad.export` (3 methods)

| Method | Request | Response | Purpose |
|---|---|---|---|
| `export_file` | `ExportFileReq { document_id, path, format?, view? }` | `ExportFileResult` | Write binary/ASCII STL, OBJ, STEP, 3MF, DXF, SVG, or `.bcad` to disk |
| `export_text` | `ExportTextReq { document_id, format, view? }` `@readonly` | `str` | Return ASCII STL, OBJ, STEP, 3MF, DXF, SVG, or `.bcad` directly in the RPC reply |
| `render_png` | `RenderImageReq { document_id, path, width?, height?, view?, mode?, theme? }` | `RenderImageResult` | Render a software z-buffered 3D PNG preview headlessly |

### `blood_cad.system` (2 methods)

| Method | Auth | Response | Purpose |
|---|---|---|---|
| `ping` | `@auth(public)` | `bool` | Liveness check |
| `health` | `@readonly` | `Health` | Version, uptime, open document count, total features, total triangles, and RPC call count |

## Running Headless

`hcad` obeys the standard Hero one-binary contract (`command_line.standard`):

```bash
# Run in the foreground on ~/hero/var/sockets/local/blood_cad/rpc_bin.sock
hcad --server

# Run under an isolated test service name (socket: .../test_blood_cad/rpc_bin.sock)
hcad --server test_blood_cad

# Manage via hero_proc (or screen fallback)
hcad --start
hcad --status
hcad --health
hcad --logs
hcad --stop

# Inspect embedded OSchema metadata and commit stamp
hcad --meta
hcad --version
```

On `SIGTERM` or `SIGINT`, `rpcbin.serve_until_told` closes the listener and removes `rpc_bin.sock` cleanly.
