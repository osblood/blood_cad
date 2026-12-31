# CLI, Desktop Workbench, and Export Formats

`hcad` provides the headless binary RPC server and complete CLI, while `hcad_ui` provides the native GPU PoraUI desktop workbench with both **2D Drafting** (Draw, Hatch, Blocks, Modify, Dimensions, Leaders, Schedule Tables, CAD Layers, Precision Status Bar `GRID`/`SNAP`/`ORTHO`/`POLAR`/`OSNAP`, and Paper-Space Layouts with Plot to PDF) and **3D Parametric Modeling** (Primitives, Sketches, Extrude, Revolve, Loft, Hole, CSG Booleans, Section Plane Cut, Mass Properties, and Parametric Variables).

## CLI Subcommands

| Command | Purpose |
|---|---|
| `hcad_ui` | Open the native GPU 3D CAD PoraUI desktop window |
| `hcad --server [NAME]` | Run the headless OSchema binary RPC daemon on `rpc_bin.sock` |
| `hcad info <file>` | Inspect a `.bcad`, `.stl`, `.obj`, or `.dxf` file (features, triangles, bounds, volume, area) |
| `hcad new <out.bcad> [--sample NAME]` | Create an empty or sample (`bracket`, `apartment`, `flange`, `sketch`, `gear`) parametric project |
| `hcad build <in.bcad> [--out FILE]` | Rebuild the parametric feature tree, report errors/mass properties, and optionally export |
| `hcad export <in.bcad> <out> [OPTS]` | Export to `.stl` (binary or `--ascii`), `.obj`, `.step`/`.stp`, `.3mf`, `.dxf`, `.svg`, or `.pdf` |
| `hcad render <in.bcad> <out.png> [OPTS]` | Render a software-rasterized 3D preview PNG (`--width`, `--height`, `--view`, `--mode`, `--theme`) |
| `hcad measure <file> [--json]` | Output volume, surface area, centroid, dimensions, and triangle count |
| `hcad run [OPTS]` | Execute `--cmd` / `--script` commands headlessly, then `--save`, `--export`, and/or `--render` |
| `hcad commands [--json]` | Print every registered engine command and its JSON parameter schema |

## Interactive Command-Line Syntax

Both the bottom command bar in the desktop UI and `hcad run --cmd` / `--script` accept either JSON payloads (`feature.box {"w":40,"d":30,"h":12}`) or concise CADCraft-style commands:

```text
# Build a drilled mounting plate
box 60 40 12
cylinder 9 24
subtract 1 2
view iso
mode edges
measure
```

## Supported File Formats (`lib/cad_io`)

| Format | Extension | Direction | Notes |
|---|---|---|---|
| Blood CAD Project | `.bcad`, `.json` | Read & Write | Pretty-printed JSON serialization of `CadDocument` (sketches + feature tree) |
| Binary STL | `.stl` | Read & Write | Standard 80-byte header + `u32` count + 50-byte little-endian `f32` triangle records |
| ASCII STL | `.stl` (`--ascii`) | Read & Write | Auto-detected on read; human-readable `solid ... endsolid` format |
| Wavefront OBJ | `.obj` | Read & Write | Exports vertices, face normals, and triangle indices; imports triangles and N-gon fans |
| AutoCAD DXF | `.dxf` | Read & Write | ASCII R2000 (`AC1015`) `LINE`, `CIRCLE`, `ARC`, and `LWPOLYLINE` 2D sketch entities |
| STEP AP214 | `.step`, `.stp` | Write | ISO 10303-21 `FACETED_BREP` with `CLOSED_SHELL`, `FACE_OUTER_BOUND`, `POLY_LOOP`, `CARTESIAN_POINT` |
| 3D Manufacturing Format | `.3mf` | Write | Standard 3MF XML 3D model (`unit="millimeter"`, vertices, triangles, build item) |
| Technical SVG | `.svg` | Write | Vector orthographic or isometric projection with shaded faces, grid, and sketch overlay |
| Vector PDF Plot | `.pdf` | Write | Standalone PDF 1.4 A3 landscape engineering drawing with border, dashed margin, and title block |
| Preview PNG | `.png` | Write | Software z-buffered RGBA8 viewport encoded via Blood's first-party `image` package |

## Example Headless Pipeline

```bash
hcad run \
  --cmd "box 50 30 10" \
  --cmd "cylinder 6 20" \
  --cmd "subtract 1 2" \
  --save /tmp/plate.bcad \
  --export /tmp/plate.stl \
  --render /tmp/plate.png --width 800 --height 600 --mode gooch
hcad measure /tmp/plate.stl --json
```
