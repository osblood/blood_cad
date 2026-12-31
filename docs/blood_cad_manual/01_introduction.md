# Introduction

Blood CAD (`hcad`) is a native parametric 2D and 3D computer-aided design application written in Blood (`0.0.28`), inspired by CADCraft and built on the PoraUI (BloodHeroUI) GPU desktop toolkit. It ships as a single native binary providing both an interactive desktop CAD workbench and a scriptable headless CLI.

## Design Goals

Blood CAD separates geometric computation, parametric history, software rendering, file codecs, and command execution into six standalone Blood libraries under `lib/`. The desktop interface and CLI sit cleanly on top of those libraries so every modeling action is reproducible from the GUI, a terminal script, or an automated agent.

| Capability | Library / Entry | Summary |
|---|---|---|
| 3D Math & Mass Properties | `lib/cad_math` | Vectors, quaternions, 4x4 transforms, rays, indexed meshes, exact volume/area/centroid |
| 2D Parametric Sketching | `lib/cad_sketch` | Points, lines, circles, arcs, polygons, 12 constraint types, iterative solver |
| 3D Solid Modeling Kernel | `lib/cad_kernel` | Primitives, concave extrude, revolve, BSP CSG booleans, patterns, feature tree, undo/redo |
| 3D Viewport Renderer | `lib/cad_render` | Orbit camera, z-buffered software rasterizer, Phong/Gooch shading, wireframe, PNG export |
| CAD File Codecs | `lib/cad_io` | Binary/ASCII STL, Wavefront OBJ, ASCII DXF, ISO 10303-21 STEP, SVG, `.bcad` JSON |
| Command & Session Engine | `lib/cad_engine` | Unified JSON command registry, CADCraft-style command-line parser, session state |
| Desktop App & Headless Server | `server/` (`hcad`), `ui/` (`hcad_ui`) | Headless OSchema binary RPC daemon + CLI (`hcad`) and native GPU PoraUI workbench (`hcad_ui`) |

## Quick Start

Install Blood `0.0.28` and mirror the shared Hero libraries, then build and verify the workspace:

```bash
cd ~/hero/code/blood_cad
make check
make install
```

Launch the headless RPC daemon with `hcad --server`, launch the interactive desktop workbench with `hcad_ui`, or inspect a sample mounting bracket directly from the command line:

```bash
hcad new bracket.bcad --sample bracket
hcad info bracket.bcad
hcad render bracket.bcad bracket.png --mode edges --theme dark
```

## Reading Guide

- Read [Architecture](./02_architecture.md) for the package graph, two-binary split, and rendering pipeline.
- Read [Sketching and Constraints](./03_sketching_and_constraints.md) to author constrained 2D profiles and inspect solver convergence.
- Read [Solid Modeling](./04_solid_modeling.md) for primitives, extrusions, revolutions, CSG booleans, and feature-tree rebuilds.
- Read [OSchema RPC Backend and Headless Server](./05_rpc_backend_and_headless_server.md) for the 4 RPC domains, 35 methods, and headless daemon lifecycle.
- Read [CLI and Export Formats](./06_cli_and_export_formats.md) for subcommands, CAD scripts, and STL/OBJ/DXF/STEP/SVG codecs.
- Read [Development and Testing](./07_development_and_testing.md) for unit tests, RPC layer tests, hostless UI harness checks, and headless PNG snapshots.
