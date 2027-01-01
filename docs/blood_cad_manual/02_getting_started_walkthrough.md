# Hands-On Walkthrough: First 3D Part & 2D Floorplan in 5 Minutes

This step-by-step guide takes you from launching Blood CAD to modeling a drilled 3D parametric bracket, checking its internal section cut and exact mass properties, drafting a dimensioned 2D floorplan with AutoCAD-style command entry, and plotting a Paper-Space PDF or exporting STL/STEP/DXF.

## Step 1: Launch & Navigate the Viewport

Build and install both binaries once, then open the native desktop workbench:

```bash
cd ~/hero/code/blood_cad
make install
hcad_ui
```

Blood CAD opens on the **Mounting Bracket** sample (click the top-right **Dark** / **Light** button at any time to switch; the choice counts for all Blood windows).

Practice viewport navigation immediately:

1. **Orbit in 3D**: Click and drag anywhere in the viewport. Blood CAD uses a fast interactive preview during drag and snaps to full native resolution on mouse release.
2. **Zoom**: Scroll the mouse wheel up or down, or press **`⌘+`** / **`⌘−`**.
3. **Frame the Part**: Click **Fit** on the top toolbar or press **`⌘0`** (or type `ZE` in the bottom command bar).
4. **Switch Camera Presets**: Click **Iso**, **Top**, **Front**, or **Right**, and toggle **Ortho** to compare perspective and orthographic projection.

## Step 2: Create a 2D Constrained Sketch, Extrude & Subtract Holes

You can build parametric 3D parts using either the left **Modeling** palette buttons or the interactive bottom command bar. Start from a blank workspace by clicking the **Empty** tab (or pressing **`⌘N`** for New Document).

### Option A: Constrained Sketch to 3D Solid

Click the **L-Sketch** tab to see a live constrained 2D profile (`6e/10c` — 6 entities solved by 10 geometric constraints) extruded into a solid L-Bracket, or build your own parametric plate from scratch in the bottom command bar:

```text
new MotorPlate
rect 60 40
extrude 0 12
cylinder 8 24
subtract 1 2
hole 6 20 20 0
hole 6 20 -20 0
view iso
fit
```

What each line does:

- `rect 60 40` creates a centered, constraint-solved 60 × 40 mm 2D sketch on the XY plane (`sketch_index = 0`).
- `extrude 0 12` extrudes Sketch `#0` by 12 mm into Feature `#1` (`Extrude`).
- `cylinder 8 24` adds a central 8 mm-radius bore cutter as Feature `#2`.
- `subtract 1 2` runs the BSP CSG boolean `A \ B`, carving the center bore cleanly through the plate.
- `hole 6 20 20 0` and `hole 6 20 -20 0` drill two 6 mm-diameter mounting holes at `x = ±20 mm`.

Click **Solve** in the Drafting palette (or `Model -> Solve Active Sketch`) anytime after editing sketch constraints to re-converge the profile.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 2: Constrained 2D L-Profile Sketch (6 entities, 10 solved constraints) Extruded into a 3D Solid Bracket" -->
![Constrained 2D L-Profile Sketch extruded into a 3D Solid Bracket](img/sketch_light.png)

## Step 3: Inspect Display Modes, Mass Properties & Section Cut

Before exporting for manufacturing or 3D printing, verify geometry integrity and internal wall clearances directly in the workbench:

1. **Cycle Display Modes**: Use the document strip buttons to switch between **Shaded**, **Edges**, **Wire**, **Gooch** (cool-to-warm technical shading), and **X-Ray** (translucent depth view).
2. **Inspect Mass Properties**: Open the **Props** tab in the right inspector. The **Mass & Drawing Info** card reports exact **Volume** (`mm³`), **Surface Area** (`mm²`), **Bounding Size** (`X × Y × Z mm`), and **3D Mesh** triangle/vertex counts.
3. **Slice with the Section Cut Plane**: Click **Section** in the top document strip (or toggle **Section Cut Plane (Z)** inside the **Props** tab) and drag the **Plane Z (mm)** slider to inspect internal bores and wall thickness in real time.
4. **Adjust Dimensions & Reorder**: Select any feature in the **Tree** tab, then use **`-5 mm`** / **`+5 mm`**, **Up** / **Down**, or a material color swatch in **Props**. The two buttons are the only way to change the size of a step that is there: you cannot type a number yet. Press **`⌘Z`** / **`⇧⌘Z`** to undo or redo any change.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 3: Wireframe Edge Inspection with Props Inspector showing Section Cut Plane (Z) Slider and Exact Mass Properties" -->
![Wireframe edge inspection with Props inspector showing Section Cut Plane Z slider and exact Mass Properties](img/wireframe_light.png)

## Step 4: Draft & Dimension a 2D Floorplan with AutoCAD Commands

Switch the left palette to **Drafting**, select the **Empty** tab (or **Apartment** to inspect a complete 7-layer architectural sample), and enter precision coordinates in the bottom command bar:

```text
LA WALLS
REC 0,0 @120,80
O 3
L 0,0 @20<45
H ansi31
LA ANNOT
DIM
MLEADER ENTRY_WALL
TABLE
ZE
```

Supported AutoCAD-style coordinate formats:

| Syntax | Meaning | Example |
|---|---|---|
| `x,y` | Absolute Cartesian coordinates | `L 0,0 40,0` |
| `@dx,dy` | Relative Cartesian offset from previous point | `REC -18,-10 @36,20` |
| `@dist<deg` | Relative polar vector (length and angle in degrees) | `L 0,0 @20<45` |

Toggle drafting aids along the bottom-right status bar:

- **`GRID`** and **`SNAP`**: Visual grid and 5 mm coordinate snap.
- **`ORTHO` (`F8`)**: Lock segments to horizontal and vertical axes.
- **`POLAR`**: 45-degree polar angle tracking.
- **`OSNAP` (`F3`)**: Configure `Endpoint`, `Midpoint`, `Center`, `Quadrant`, `Intersection`, `Perpendicular`, `Tangent`, and `Nearest` geometric snaps.

## Step 5: Plot a Paper-Space PDF or Export STL / STEP / DXF

Once your 3D part or 2D drawing is ready:

1. **Preview Paper-Space Layout**: Click **A1 Plan** (`1:50`) or **Part Sheet** (`1:1`) in the bottom-left status bar to frame your drawing inside an engineering sheet border with dashed print margins and a title block.
2. **Plot Vector PDF (`⌘P`)**: Press **`⌘P`** (or click **Plot PDF**) to open the Export dialog directly on the `PDF` tab with automatic `.pdf` path completion, then click **Plot PDF**.
3. **Export 3D CAD or 2D DXF (`⌘E`)**: Press **`⌘E`** (or click **Export**) and choose any target format:
   - **3D Printing / Mesh**: `STL` (Binary or ASCII toggle), `3MF`, or `OBJ`.
   - **MCAD Interchange**: `STEP` (ISO 10303-21 AP214 `FACETED_BREP`).
   - **2D CAD & Vector Docs**: `DXF` (AutoCAD R2000), `SVG`, or `PDF`.
   - **High-Res Preview**: `PNG` (`1024×768`, Light or Dark engineering theme).
4. **Save Project (`.bcad`)**: Press **`⌘O`** to save the complete parametric history, sketches, layers, and variables as `.bcad` JSON—or to import an existing `.dxf` sketch.

## Quick Keyboard Shortcuts & Command Cheatsheet

| Shortcut / Command | Action |
|---|---|
| **`⌘N`** / **`⌘O`** | New Document / Open or Save `.bcad` & `.dxf` |
| **`⌘E`** / **`⌘P`** | Export 3D Model / Quick Plot PDF Sheet |
| **`⌘Z`** / **`⇧⌘Z`** | Undo / Redo parametric edit |
| **`⌘K`** | Open searchable Command Palette (all 57 commands) |
| **`⌘0`** / `ZE` | Zoom Extents (Fit model or drawing to viewport) |
| **`⌘+`** / **`⌘−`** | Zoom In / Zoom Out |
| **`F3`** / **`F8`** | Open OSNAP Settings modal / Toggle ORTHO drafting mode |
| **`Escape`** | Close active modal, menu popover, or Command Palette |

## Troubleshooting Common First-Run Issues

| Symptom | Cause & Fix |
|---|---|
| Viewport looks empty after creating geometry | Model is off-center or scaled outside the view frustum. Press **`⌘0`**, click **Fit**, or run `ZE` in the command bar. |
| `subtract 1 2` reports an error or leaves solids unchanged | Feature IDs start at `1` and increment on every addition. Check exact `#ID` numbers in the right **Tree** tab before referencing them in `subtract`, `union`, or `intersect`. |
| Keyboard shortcuts do not trigger | Shortcuts are intentionally suppressed while a modal dialog, menu dropdown, or Command Palette is open. Press **`Escape`** to return focus to the workbench. |
| `hcad: command not found` in terminal | Ensure `make install` has been run and `~/hero/bin` is on your `PATH` (`export PATH="$HOME/hero/bin:$PATH"`). |
| Set Light or Dark without the window | Change `THEME_DARK` in `~/.config/hero-blood/theme.env`. It is one setting for all Blood windows. |
| Running on a headless Linux server without GPU | Use the headless **`hcad`** binary (`hcad --server`, `hcad run`, `hcad export`, `hcad render`) — it has zero windowing or GPU dependencies. |
