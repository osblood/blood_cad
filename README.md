# Blood CAD (`hcad`)

Native parametric 2D/3D Computer-Aided Design (CAD) application and headless CLI written in **Blood** (`0.0.29`), inspired by [CADCraft](https://github.com/storytold/cadcraft) and built on **PoraUI (BloodHeroUI)**.

## Features

- **3D Linear Algebra & Mass Properties (`lib/cad_math`)**: Double-precision `Vec2`/`Vec3`/`Mat4`/`Quat`, `Aabb3`, `Plane`, Möller–Trumbore ray-triangle intersection, indexed `TriMesh`, and exact closed-surface volume, surface area, and centroid computation via the divergence theorem.
- **2D Parametric Sketcher & Constraint Solver (`lib/cad_sketch`)**: Sketch entities (`Point`, `Line`, `Circle`, `Arc`, `Rectangle`, `Polygon`) on `XY`/`XZ`/`YZ` planes with an iterative geometric constraint solver (`Coincident`, `Horizontal`, `Vertical`, `Distance`, `PointX`, `PointY`, `Fixed`, `Parallel`, `Perpendicular`, `EqualLength`, `Radius`, `TangentLineCircle`), DOF reporting, and CCW contour extraction.
- **Parametric 3D Solid Modeling Kernel (`lib/cad_kernel`)**: Ordered Feature Tree with `Box`, `Cylinder`, `Sphere`, `Cone`, `Torus`, `ChamferBox`, ear-clipped concave `SketchExtrude`, `SketchRevolve`, pure-Blood arena-backed BSP-tree CSG booleans (`Union`, `Subtract`, `Intersect`), `Transform`, `Mirror`, `LinearPattern`, `CircularPattern`, `Shell`, Undo/Redo history, and built-in sample parts (`bracket`, `flange`, `sketch`).
- **Software 3D Renderer & Native GPU Viewport (`lib/cad_render`)**: Orbit/pan/zoom camera with perspective and orthographic presets (`Iso`, `Front`, `Back`, `Top`, `Bottom`, `Left`, `Right`), 3-point studio Phong and technical Gooch shading, `Shaded`, `ShadedEdges`, `Wireframe`, and `XRay` display modes, ground grid, 2D sketch overlay, XYZ orientation triad, and PNG export via Blood's `image` package.
- **CAD File Format Codecs (`lib/cad_io`)**: Binary & ASCII **STL** read/write, Wavefront **OBJ** read/write, ASCII **DXF** (R2000 / AC1015) 2D sketch read/write, ISO 10303-21 **STEP** AP214 faceted B-Rep export, vector orthographic **SVG** export, and native `.bcad` JSON project persistence.
- **Not there yet:** named parameters (`param.set`, tab *Params*) are kept and have no effect on the part. An existing step can only be made larger or smaller with two buttons in the window; no command edits its sizes.
- **Unified Command Engine (`lib/cad_engine`)**: 30+ JSON-schema commands and a CADCraft-style command-line interpreter shared across the desktop GUI, headless CLI, scripts, and AI agents.
- **Headless OSchema Binary RPC Service (`services/blood_cad/`, `server/` -> `hcad`)**: Four OSchema domains (`document`, `model`, `export`, `system` — 40 RPC methods) served over `rpc_bin.sock` with embedded service metadata (`--meta`), `--server`/`--start`/`--stop`/`--status`/`--health`, and full CLI subcommands. Zero GUI or GPU library dependencies (`ldd target/hcad` links only standard libc/pthread).
- **Native Desktop Workbench (`ui/` -> `hcad_ui`)**: PoraUI GPU desktop CAD window (live `upload_image` software viewport + chunked GPU vector canvas, Feature Tree, Inspector, Mass Properties, Command Line, Light/Dark themes), `poraui.capture` (`--scene`/`--snap`), and `--debug` live window automation (`ui_debug`).

## Quick Start

```bash
# Generate OSchema bindings, check, lint, and run all unit, RPC, and UI harness tests
make check

# Build and install both hcad (headless server + CLI) and hcad_ui (desktop window) into ~/hero/bin
make install

# Run the headless binary RPC daemon
hcad --server

# Launch the native GPU desktop CAD workbench
make ui-run

# Capture headless PNG snapshots into target/snaps/
make snap
```

### Headless CLI Examples

```bash
# Create a sample parametric mounting bracket
hcad new bracket.bcad --sample bracket

# Inspect feature tree and exact mass properties
hcad info bracket.bcad
hcad measure bracket.bcad --json

# Export to STL, OBJ, STEP, DXF, and SVG
hcad export bracket.bcad bracket.stl
hcad export bracket.bcad bracket.obj
hcad export bracket.bcad bracket.step
hcad export bracket.bcad bracket.svg --view iso

# Render a shaded 3D PNG preview directly from the CLI
hcad render bracket.bcad preview.png --width 800 --height 600 --mode edges --theme dark

# Build a custom part from inline CAD commands
hcad run \
  --cmd "box 50 40 12" \
  --cmd "cylinder 9 24" \
  --cmd "subtract 1 2" \
  --save custom.bcad \
  --export custom.stl \
  --render custom.png
```

## Documentation

The full engineering and user manual lives in `docs/blood_cad_manual/`:

```bash
make docs-check
make docs-build
```

## License & Attribution

Licensed under the Apache License, Version 2.0 (see [LICENSE](LICENSE)). Inspired by [CADCraft](https://github.com/storytold/cadcraft) (see [NOTICE](NOTICE)).
