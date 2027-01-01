# Introduction

Blood CAD (`hcad` / `hcad_ui`) is a native Blood GPU 2D drafting and 3D parametric CAD workbench and headless binary RPC service written in **Blood** (`0.0.29`), inspired by AutoCAD, Fusion 360, FreeCAD, and SolidWorks and built on **PoraUI (BloodHeroUI)**. It combines an architectural 2D drafting environment (layers, hatches, blocks, dimensions, OSNAP, and Paper-Space PDF plotting) with a parametric 3D solid modeling kernel (sketches, extrusions, revolutions, lofts, CSG booleans, patterns, and section cuts).

> **Part of Hero OS.** [Hero OS](https://bloodos.twin.tf/hero-os/) is all our apps together: one place to work for people and agents, on a machine that is yours. `hcad` is one of them.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 1: Blood CAD Desktop Workbench in Light Mode showing the Mounting Bracket, Feature Tree, and 3D Modeling Palette" -->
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
# Build and install both binaries into ~/hero/bin without launching the window
make install

# Verify installed headless CLI & service version
hcad --version
hcad --help

# Run library unit tests, OSchema RPC server tests, and hostless UI harness tests
make test-libs
make test-server
make test-app

# Launch the desktop window directly from target/hcad_ui
make ui-run

# Inspect or render a sample part from the headless CLI
hcad new bracket.bcad --sample bracket
hcad info bracket.bcad
hcad render bracket.bcad bracket.png --mode edges --theme light
```

## Two-Binary Architecture

Blood CAD separates geometric computation, parametric history, software rendering, file codecs, and command execution into six standalone Blood libraries under `lib/`. Two binaries sit cleanly on top of them:

| Component (`Path`) | Responsibility |
|---|---|
| **3D Math & Mass** (`lib/cad_math`) | Vectors, quaternions, 4×4 transforms, rays, indexed `TriMesh`, exact volume/area/centroid |
| **2D Parametric Sketching** (`lib/cad_sketch`) | Points, lines, circles, arcs, polygons, 12 constraint types, iterative solver |
| **3D Solid Kernel** (`lib/cad_kernel`) | Primitives, extrude, revolve, loft, BSP CSG booleans, patterns, 2D drafting entities, layers, undo/redo |
| **3D & 2D Renderer** (`lib/cad_render`) | Orbit camera, z-buffered software rasterizer, Phong/Gooch/X-Ray/Wireframe shading, 2D & Paper-Space, PNG |
| **CAD File Codecs** (`lib/cad_io`) | Binary/ASCII STL, Wavefront OBJ, ASCII DXF, STEP AP214, 3MF, SVG, Vector PDF, `.bcad` JSON |
| **Command & Session Engine** (`lib/cad_engine`) | Unified 57-command JSON registry, AutoCAD-style command-line interpreter, session state |
| **Headless Server & CLI** (`server/` → `hcad`) | Headless OSchema binary RPC daemon (`rpc_bin.sock`) and scriptable CLI with zero GUI/GPU dependencies |
| **Native GPU Desktop App** (`ui/` → `hcad_ui`) | Native PoraUI workbench with desktop menus, shortcuts, Light/Dark themes, headless `--snap`, and `--debug` |

## Capability Overview

Blood CAD provides broad coverage across 2D drafting, parametric constraint solving, 3D solid modeling, CSG booleans, and industry-standard CAD file exchange:

```chart
type  = "bar"
title = "Blood CAD Built-In Capabilities by Subsystem"
x     = ["2D Draw & Annotate", "2D Modify Ops", "Sketch Constraints", "3D Features", "CSG & Patterns", "Export & Plot Formats"]

[[series]]
name = "Operations / Formats"
data = [21, 12, 12, 12, 5, 10]
```

## Reading Guide

- Start with [Hands-On Walkthrough: First 3D Part & 2D Floorplan in 5 Minutes](./02_getting_started_walkthrough.md) to launch Blood CAD, sketch, extrude, subtract bores, inspect mass & section cuts, draft with AutoCAD commands, and plot PDF or export STL/STEP/DXF.
- Read [Architecture, Desktop UI & Shortcuts](./03_architecture.md) for the library dependency map, desktop menu bar, keyboard shortcuts, theme persistence, and viewport pipeline.
- Read [2D Drafting, Sketching, Layers & Layouts](./04_sketching_and_constraints.md) for 2D drafting tools, Layer Manager, OSNAP, Paper-Space layouts, and the 12-constraint parametric sketcher.
- Read [3D Solid Modeling, Booleans & Viewport](./05_solid_modeling.md) for 3D primitives, solid features, CSG booleans, patterns, parametric variables, section cuts, display modes, and interactive orbit.
- Read [OSchema RPC Backend and Headless Server](./06_rpc_backend_and_headless_server.md) for the 4 RPC domains, auto-generated SVG schema diagrams, and headless daemon lifecycle.
- Read [CLI, Command Palette & Export Formats](./07_cli_and_export_formats.md) for the Export/Plot PDF modal, CLI subcommands, command bar syntax, and all supported file formats.
- Read [Commands Reference](./08_commands/01_overview.md) for the complete catalog of all 57 engine commands, AutoCAD aliases, coordinate syntax, batch RPC execution, and CLI subcommands.
- Read [Development and Testing](./08_development_and_testing.md) for `make` targets, unit/RPC/UI harness tests, and Light & Dark snapshot verification.
