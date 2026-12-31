# Architecture, Desktop UI & Shortcuts

Blood CAD follows the standard Hero Blood workspace layout: all reusable CAD functionality lives in self-contained libraries under `lib/`, while `server/` builds the headless `hcad` binary and `ui/` builds the native GPU `hcad_ui` desktop workbench.

## Package Dependency Architecture

Each library depends only on lower layers, keeping the mathematical and solid-modeling kernel completely independent of UI and operating-system capabilities:

```mindmap
# Blood CAD Workspace
- Binaries
  - server (hcad: headless RPC daemon + CLI)
  - ui (hcad_ui: native GPU PoraUI workbench)
- Core Engine (lib/cad_engine)
  - CadSession & 57-command JSON registry
  - AutoCAD-style command-line interpreter
- Domain Libraries
  - lib/cad_io (STL, OBJ, STEP, 3MF, DXF, SVG, PDF, .bcad)
  - lib/cad_render (Orbit camera, RGBA8 rasterizer, 2D & Paper-Space)
  - lib/cad_kernel (Feature tree, Primitives, Extrude/Revolve/Loft, BSP CSG, Layers)
  - lib/cad_sketch (2D entities, 12 geometric constraints, iterative solver)
  - lib/cad_math (Vec2/Vec3/Quat/Mat4, Aabb3, Plane, Ray, TriMesh, MassProps)
```

Shared Hero packages (`rpcbin`, `command_line`, `ui_debug_api`, `ui_debug`, `poraui_core`, `poraui_theme`, `poraui`, `poraui_scene`, `poraui_capture`) are mirrored into `lib/` at build time by `lib.mk`. Libraries owned by `blood_cad` are listed in `lib.own` and tracked directly in Git.

## Desktop UI Layout & Menus

The native PoraUI workbench (`ui/window.blood`, `ui/menus.blood`) is structured into six zones:

1. **Top Menu Bar & Action Toolbar**: Native `File | Edit | Model | View` popover menus (with macOS traffic-light spacer), quick action buttons (`New`, `File`, `Export`, `Plot PDF`, `Cmd`, `Undo`, `Redo`), view presets (`Iso`, `Top`, `Front`, `Right`, `Ortho`, `Fit`), and the Light/Dark theme toggle.
2. **Document & Display Strip**: Sample/document tabs (`Bracket`, `Apartment`, `Flange`, `L-Sketch`, `Gear`, `Empty`), all five 3D display mode toggles (`Shaded`, `Edges`, `Wire`, `Gooch`, `X-Ray`), the `Section` plane toggle, and the active units badge.
3. **Left Tool Palette**: Switchable between **Drafting** (`Draw (2D)`, `Hatch, Dim & Table`, `Modify (2D)`) and **Modeling** (`3D Primitives`, `Solid Features`, `Boolean & Pattern`).
4. **Center Viewport & Command Bar**: Full-resolution GPU-uploaded z-buffered 3D/2D/Paper-Space viewport with HUD status chips, clickable AutoCAD `[Keyword]` chips, and the interactive command line.
5. **Right Inspector**: Four tabs — `Tree` (filterable 2D entities, blocks, sketches, and 3D features), `Layers` (CAD Layer Manager), `Props` (live selection properties, color picker, section Z slider, and mass properties), and `Params` (parametric variables and session undo/redo history).
6. **Bottom Precision Status Bar**: Model/Paper-Space layout tabs (`Model`, `A1 Plan`, `Part Sheet`), live status readout, space badge (`MODEL`/`PAPER`), and drafting precision toggles (`GRID`, `SNAP`, `ORTHO`, `POLAR`, `OSNAP`).

### Desktop Menu Reference

| Menu | Actions |
|---|---|
| **File** | `New Document…` (`⌘N`), `Open / Save File…` (`⌘O`), `Export Model…` (`⌘E`), `Plot PDF Sheet…` (`⌘P`) |
| **Edit** | `Undo` (`⌘Z`), `Redo` (`⇧⌘Z`), `Command Palette…` (`⌘K`), `OSNAP Settings…` (`F3`) |
| **Model** | `Add Box`, `Add Cylinder`, `Add Sphere`, `Add Cone`, `Add Torus`, `Boolean Union`, `Boolean Subtract`, `Boolean Intersect`, `Extrude Last Sketch`, `Solve Active Sketch` |
| **View** | `Isometric`, `Top`, `Front`, `Right`, `Zoom Extents (Fit)` (`⌘0`), `Zoom In` (`⌘+`), `Zoom Out` (`⌘−`), `Perspective/Orthographic`, `Section Cut`, `Show/Hide Grid`, `Light/Dark Appearance` |

## Keyboard Shortcuts & Viewport Controls

Shortcuts are declared in `ui/menus.blood` and automatically suppressed while a modal dialog, menu popover, or Command Palette is open:

| Shortcut / Input | Action |
|---|---|
| `⌘N` | Open New Document modal |
| `⌘O` | Open / Save File dialog (`.bcad` / `.dxf`) |
| `⌘E` | Open Export 3D Model / Plot modal |
| `⌘P` | Quick Plot PDF Sheet |
| `⌘Z` / `⇧⌘Z` | Undo / Redo parametric edit |
| `⌘K` | Open searchable Command Palette |
| `⌘0` | Zoom Extents (`Fit`) |
| `⌘+` / `⌘=` and `⌘−` | Zoom In / Zoom Out |
| `F3` | Open Object Snap (`OSNAP`) Settings modal |
| `F8` | Toggle `ORTHO` 2D drafting mode |
| `Escape` | Close active modal, menu popover, or Command Palette |
| **Mouse Drag** on viewport | Smooth 3D camera orbit (or 2D pan in Drafting view) |
| **Mouse Wheel** on viewport | Zoom in / out around target |

## Light & Dark Theme Persistence

Blood CAD defaults to a crisp Light engineering theme and lets you switch between Light and Dark appearance at any time via the top-right `Dark` / `Light` button or `View -> Light/Dark Appearance`.

The chosen appearance is saved atomically to `$PATH_VAR/studio_theme.txt` (defaulting to `~/hero/var/studio_theme.txt` when `PATH_VAR` is unset) containing either `light` or `dark`. On startup, `hcad_ui` reads this preference so your appearance persists across sessions and shares the same setting with other Hero Studio apps.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 4: Blood CAD Dark Appearance showing the Mounting Bracket in Dark Mode" -->
![Blood CAD Dark Appearance showing the Mounting Bracket in Dark Mode](img/part_dark.png)

## Viewport Rendering Pipeline & Performance

All three execution environments share the same `cad_render` projection and shading model:

- **Live Desktop Window (`hcad_ui`)**: Renders the z-buffered RGBA8 software viewport and uploads it to the GPU via `ui_debug.Wish.images`. During interactive mouse-drag orbiting (`OrbitStart` -> `Orbit` -> `OrbitEnd`), `hcad_ui` uses a fast interactive LOD (capped at `360px` wide with backface culling and cached crease edges), snapping back to full native resolution on mouse release.
- **Headless Capture (`hcad_ui --scene ... --snap`)**: Uploads the full-resolution z-buffered viewport texture to a headless Blood GPU surface and reads back straight RGBA pixels to write deterministic `1280x820` PNG snapshots.
- **Headless CLI (`hcad render`)**: Renders directly to RGBA8 and encodes PNG via Blood's first-party `image` package with zero windowing dependencies.
