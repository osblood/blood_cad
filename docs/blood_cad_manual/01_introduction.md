# Introduction

Blood CAD (`hcad` / `hcad_ui`) is a native parametric 2D and 3D computer-aided design application and headless binary RPC service written in **Blood** (`0.0.28`), inspired by CADCraft and built on **PoraUI (BloodHeroUI)**. It combines an architectural 2D drafting environment (layers, hatches, blocks, dimensions, OSNAP, and Paper-Space PDF plotting) with a parametric 3D solid modeling kernel (sketches, extrusions, revolutions, lofts, CSG booleans, patterns, and section cuts).

![Blood CAD Desktop Workbench in Light Mode showing the Mounting Bracket, Feature Tree, and 3D Modeling Palette](img/part_light.png)

## Quick Start

From the repository root, build, install, and launch both the headless backend (`hcad`) and the native GPU desktop workbench (`hcad_ui`) with a single command:

```bash
cd ~/hero/code/blood_cad
make run
```

`make run` builds and installs `hcad` and `hcad_ui` into `~/hero/bin`, restarts the headless `hcad` service, and opens the native Blood CAD desktop window.

Other common entry points:

```bash
# Run library unit tests, OSchema RPC server tests, and hostless UI harness tests
make test-libs
make test-server
make test-app

# Build and install both binaries without launching the window
make install

# Launch the desktop window directly from target/hcad_ui
make ui-run

# Inspect or render a sample part from the headless CLI
hcad new bracket.bcad --sample bracket
hcad info bracket.bcad
hcad render bracket.bcad bracket.png --mode edges --theme light
```

## Two-Binary Architecture

Blood CAD separates geometric computation, parametric history, software rendering, file codecs, and command execution into six standalone Blood libraries under `lib/`. Two binaries sit cleanly on top of them:

| Component | Path | Responsibility |
|---|---|---|
| 3D Math & Mass Properties | `lib/cad_math` | Vectors, quaternions, 4x4 transforms, rays, indexed `TriMesh`, exact volume/area/centroid |
| 2D Parametric Sketching | `lib/cad_sketch` | Points, lines, circles, arcs, polygons, 12 constraint types, iterative solver |
| 3D Solid Modeling Kernel | `lib/cad_kernel` | Primitives, extrude, revolve, loft, BSP CSG booleans, patterns, 2D drafting entities, layers, undo/redo |
| 3D & 2D Viewport Renderer | `lib/cad_render` | Orbit camera, z-buffered software rasterizer, Phong/Gooch/X-Ray/Wireframe shading, 2D drafting & Paper-Space layouts, PNG export |
| CAD File Codecs | `lib/cad_io` | Binary/ASCII STL, Wavefront OBJ, ASCII DXF, STEP AP214, 3MF, SVG, Vector PDF, `.bcad` JSON |
| Command & Session Engine | `lib/cad_engine` | Unified JSON command registry, AutoCAD-style command-line interpreter, session state |
| Headless Server & CLI | `server/` (`hcad`) | Headless OSchema binary RPC daemon (`rpc_bin.sock`) and scriptable CLI with zero GUI/GPU dependencies |
| Native GPU Desktop App | `ui/` (`hcad_ui`) | Native PoraUI workbench with desktop menus, shortcuts, Light/Dark themes, headless `--snap`, and `--debug` |

## Reading Guide

- Read [Architecture, Desktop UI & Shortcuts](./02_architecture.md) for the package graph, desktop menu bar, keyboard shortcuts, theme persistence, and viewport pipeline.
- Read [2D Drafting, Sketching, Layers & Layouts](./03_sketching_and_constraints.md) for 2D drafting tools, Layer Manager, OSNAP, Paper-Space layouts, and the 12-constraint parametric sketcher.
- Read [3D Solid Modeling, Booleans & Viewport](./04_solid_modeling.md) for 3D primitives, solid features, CSG booleans, patterns, parametric variables, section cuts, display modes, and interactive orbit.
- Read [OSchema RPC Backend and Headless Server](./05_rpc_backend_and_headless_server.md) for the 4 RPC domains, 39 methods, and headless daemon lifecycle.
- Read [CLI, Command Palette & Export Formats](./06_cli_and_export_formats.md) for the Export/Plot PDF modal, CLI subcommands, command bar syntax, and all supported file formats.
- Read [Development and Testing](./07_development_and_testing.md) for `make` targets, unit/RPC/UI harness tests, and Light & Dark snapshot verification.
