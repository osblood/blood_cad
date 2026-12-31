# Architecture

Blood CAD follows the standard Hero Blood workspace layout: all reusable CAD functionality lives in self-contained libraries under `lib/`, while `app/` contains only the `hcad` binary entry point, CLI dispatch, and PoraUI desktop shell.

## Package Dependency Graph

Each library depends only on lower layers, keeping the mathematical kernel independent of UI and operating-system capabilities.

```text
server (hcad: headless OSchema binary RPC daemon + CLI — zero GUI/GPU deps)
ui     (hcad_ui: native GPU PoraUI desktop workbench + poraui.capture + ui_debug)
 └── cad_engine  (CadSession, JSON command registry, command-line interpreter)
      ├── cad_io      (STL, OBJ, DXF, STEP AP214, SVG, .bcad JSON codecs)
      ├── cad_render  (Orbit Camera, z-buffered RGBA8 rasterizer, PNG, GPU canvas projection)
      ├── cad_kernel  (Feature Tree, Primitives, Extrude/Revolve, BSP CSG, Patterns, History)
      ├── cad_sketch  (2D Sketch entities, 12 geometric constraints, iterative solver)
      └── cad_math    (Vec2/Vec3/Quat/Mat4, Aabb3, Plane, Ray, TriMesh, MassProps)
```

Shared Hero packages (`rpcbin`, `command_line`, `ui_debug_api`, `ui_debug`, `poraui_core`, `poraui_theme`, `poraui`, `poraui_scene`, `poraui_capture`) are mirrored into `lib/` at build time by `lib.mk` from `../blood_lib` and `../poraui`. Libraries owned by `blood_cad` are listed in `lib.own` and tracked directly in Git.

## Core Data Structures and Ownership

Blood uses zero-reference-counted value ownership (`Vec<T>`, `str`, `@derive(Copy)` numeric types) and forbids implicit recursive deep-cloning traps. Blood CAD applies three architectural conventions throughout:

1. **Flat Indexed Geometry (`TriMesh`)**: Meshes store flat `verts: Vec<Vec3>` and `tris: Vec<TriIdx>` arrays rather than pointer graphs. Transformations, normal flips, bounding-box scans, and divergence-theorem mass calculations iterate linearly with zero pointer chasing.
2. **Arena-Backed BSP Trees (`BspTree`)**: The CSG boolean engine in `lib/cad_kernel/csg.blood` allocates split nodes in a flat `Vec<BspNode>` referenced by `Option<u64>` indices, eliminating recursive enum deep-cloning during tree inversion and clipping.
3. **Immutable Rebuild Snapshots (`DocHistory`)**: Parametric `CadDocument` values are lightweight JSON-serializable recipes (sketches plus ordered feature descriptors). Undo and redo store compact `CadDocument` snapshots instead of duplicated triangle meshes, rebuilding geometry on demand.

## Dual Viewport Rendering Pipeline

The 3D viewport shares one projection and shading model (`cad_render`) across three execution environments:

| Mode | Renderer Path | Where Used |
|---|---|---|
| Live Desktop Window (`hcad`, `hcad --debug`) | Software z-buffered RGBA8 rasterizer uploaded via `ui_debug.Wish.images` (`sh.upload_image`) | Interactive desktop sessions with exact per-pixel depth sorting |
| Headless Capture (`hcad --scene ... --snap`) | Painter-sorted GPU vector triangles and lines via `ui.View.canvas_static` (`ui.canvas.Ctx`) | Deterministic PoraUI desktop screenshots and harness tests |
| Headless CLI (`hcad render`) | Software z-buffered RGBA8 rasterizer encoded via Blood's `image.png_encode` | Batch thumbnailing, CI visual diffs, and agent previews |

## Capabilities and Purity

None of `cad_math`, `cad_sketch`, `cad_kernel`, `cad_render`, `cad_io`, or `cad_engine` declare FFI or filesystem capabilities. All host I/O (`std.sys.Fs`, `std.sys.Stdio`, `ui.WindowHost`) is isolated inside `app/`, making every library 100% deterministic and testable without mocks or disk access.
