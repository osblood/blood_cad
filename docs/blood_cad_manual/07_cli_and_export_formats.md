# CLI, Command Palette & Export Formats

Blood CAD exposes the same modeling and export capabilities across the desktop **Export / Plot PDF** modal, the searchable **Command Palette** (`⌘K`), the interactive command bar, and the headless `hcad` CLI.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 9: Export 3D Model and Plot PDF Sheet Modal with Live Triangle, Volume, and Bounding-Box Preview" -->
![Export 3D Model and Plot PDF Sheet Modal with Live Mass and Bounding-Box Preview](img/export_modal_light.png)

## Exporting & Plotting from the Desktop Workbench

- **Export Model (`⌘E`)**: Opens the Export / Plot dialog supporting all 8 output formats (`STL`, `OBJ`, `STEP`, `3MF`, `DXF`, `SVG`, `PDF`, `PNG`) with a live triangle, 2D entity, solid volume, and bounding-box preview.
- **Quick Plot PDF (`⌘P`)**: Opens the dialog directly on the `PDF` tab with `.pdf` path autofill, plotting either the active Paper-Space sheet (`A1 Plan (1:50)` / `Part Sheet (1:1)`) or the current model view.
- **STL & PNG Options**: Toggle **Write ASCII STL** (instead of compact binary STL) when exporting STL, or toggle **Render PNG with Light engineering theme** when exporting a `1024x768` PNG preview.
- **Open / Save Project (`⌘O`)**: Save the complete parametric document (sketches, 3D features, layers, 2D drafting entities, blocks, and variables) as `.bcad` JSON, or open `.bcad` projects and import `.dxf` 2D sketches from disk.

## Command Palette & Command Bar

Press **`⌘K`** (or click **Cmd** / **Palette**) to open the searchable Command Palette listing every command registered in `cad_engine.list_commands()`.

Both the bottom command bar in `hcad_ui` and `hcad run --cmd` / `--script` accept either JSON payloads (`feature.box {"w":40,"d":30,"h":12}`) or concise AutoCAD-style and parametric CAD shorthand commands (see the full [Commands Reference](./08_commands/01_overview.md)):

```text
# Build a drilled mounting plate
box 60 40 12
cylinder 9 24
subtract 1 2
view iso
mode edges
measure
```

## Headless CLI Subcommands (`hcad`)

| Command | Purpose |
|---|---|
| `hcad_ui` | Launch the native GPU PoraUI desktop CAD workbench |
| `hcad --server [NAME]` | Run the headless OSchema binary RPC daemon on `rpc_bin.sock` |
| `hcad info <file>` | Inspect a `.bcad`, `.stl`, `.obj`, or `.dxf` file (features, triangles, bounds, volume, area) |
| `hcad new <out.bcad> [--sample NAME]` | Create an empty or sample (`bracket`, `apartment`, `flange`, `sketch`, `gear`) parametric project |
| `hcad build <in.bcad> [--out FILE]` | Rebuild the parametric feature tree, report errors/mass properties, and optionally export |
| `hcad export <in.bcad> <out> [OPTS]` | Export to `.stl` (binary or `--ascii`), `.obj`, `.step`/`.stp`, `.3mf`, `.dxf`, `.svg`, or `.pdf` |
| `hcad render <in.bcad> <out.png> [OPTS]` | Render a software-rasterized 3D preview PNG (`--width`, `--height`, `--view`, `--mode`, `--theme`) |
| `hcad measure <file> [--json]` | Output volume, surface area, centroid, dimensions, and triangle count |
| `hcad run [OPTS]` | Execute `--cmd` / `--script` commands headlessly, then `--save`, `--export`, and/or `--render` |
| `hcad commands [--json]` | Print every registered engine command and its JSON parameter schema |

## Supported File Formats (`lib/cad_io`)

| Format | Extension | Direction | Notes |
|---|---|---|---|
| Blood CAD Project | `.bcad`, `.json` | Read & Write | Pretty-printed JSON serialization of `CadDocument` (sketches, 3D features, 2D layers & entities) |
| Binary STL | `.stl` | Read & Write | Standard 80-byte header + `u32` count + 50-byte little-endian `f32` triangle records |
| ASCII STL | `.stl` (`--ascii`) | Read & Write | Auto-detected on read; human-readable `solid ... endsolid` format |
| Wavefront OBJ | `.obj` | Read & Write | Exports vertices, face normals, and triangle indices; imports triangles and N-gon fans |
| AutoCAD DXF | `.dxf` | Read & Write | ASCII R2000 (`AC1015`) `LINE`, `CIRCLE`, `ARC`, and `LWPOLYLINE` 2D sketch entities |
| STEP AP214 | `.step`, `.stp` | Write | ISO 10303-21 `FACETED_BREP` with `CLOSED_SHELL`, `FACE_OUTER_BOUND`, `POLY_LOOP`, `CARTESIAN_POINT` |
| 3D Manufacturing Format | `.3mf` | Write | Standard 3MF XML 3D model (`unit="millimeter"`, vertices, triangles, build item) |
| Technical SVG | `.svg` | Write | Vector orthographic or isometric projection with shaded faces, grid, and sketch overlay |
| Vector PDF Plot | `.pdf` | Write | Standalone PDF 1.4 A3 landscape engineering drawing with border, dashed margin, and title block |
| Preview PNG | `.png` | Write | Software z-buffered RGBA8 viewport encoded via Blood's first-party `image` package |

## Inspect and Draw a Sample Part

```bash
hcad --help
hcad new bracket.bcad --sample bracket
hcad info bracket.bcad
hcad render bracket.bcad bracket.png --mode edges --theme light
```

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
