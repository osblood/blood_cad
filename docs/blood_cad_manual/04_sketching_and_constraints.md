# 2D Drafting, Sketching, Layers & Layouts

Blood CAD provides both a full AutoCAD-style **2D Drafting** environment (layers, hatches, blocks, dimensions, schedule tables, precision snaps, and Paper-Space sheets) and a **2D Parametric Sketcher** (`lib/cad_sketch`) with an iterative geometric constraint solver for driving 3D solid features.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 5: 2D Architectural Drafting showing the Apartment Plan, Hatched Walls, Room Schedule, Dimensions, and Layer Manager" -->
![2D Architectural Drafting showing the Apartment Plan, Hatched Walls, Room Schedule, Dimensions, and Layer Manager](img/apartment_light.png)

## 2D Drafting Palette

Switch the left palette to **Drafting** to access three collapsible tool groups:

| Group | Tools |
|---|---|
| **Draw (2D)** | `Line`, `Pline`, `Circle`, `Arc`, `Rect`, `Poly`, `Ellipse`, `Spline`, `Slot`, `Point`, `MText`, `Block` |
| **Hatch, Dim & Table** | `ANSI31` hatch, `Solid` hatch, `Cross` hatch, `Insert` block, `DimLin`, `DimRad`, `DimAng`, `Leader`, `Table`, and `Solve` (active parametric sketch) |
| **Modify (2D)** | `Move`, `Copy`, `Rotate`, `Scale`, `Mirror`, `Offset`, `Trim`, `Extend`, `Fillet`, `Chamfer`, `Array`, `Erase` |

Every drafting tool is backed by the command engine and can also be invoked from the bottom command bar using AutoCAD-style aliases and relative/polar coordinates:

```text
L 0,0 @20<45          # Line from (0,0) with length 20 at 45 degrees
REC -18,-10 @36,20    # Rectangle from (-18,-10) with size 36x20
C 0,0 14              # Circle centered at origin, radius 14
H ansi31              # Apply ANSI31 45-degree hatch fill
DIM                   # Add linear dimension
O 3                   # Offset selected entity by 3 units
ZE                    # Zoom Extents
```

## CAD Layer Manager

Open the **Layers** tab in the right inspector to organize 2D drawings by discipline (for example `0`, `WALLS`, `WINDOWS`, `DOORS`, `FURNITURE`, `ANNOT` in the Apartment sample):

- **Add & Activate**: Type a new layer name and click `+ Add`, then click any layer row to make it the active drawing layer.
- **Per-Layer Controls**: Toggle visibility (**On/Off** eye icon), **Frz** (Freeze), **Lck** (Lock), **Plot** (include/exclude when plotting PDF), **Linetype** (`Continuous`, `Dashed`, `Center`, `Hidden`), and **Lineweight** (`0.13` to `0.70 mm`).
- **Active Layer Color**: Choose a color swatch in the Active Layer card; entities without an explicit color override inherit their layer's color and linetype automatically.

## Precision Drafting Status Bar & OSNAP

The bottom-right status bar provides one-click toggles for precision drafting:

- **GRID**: Show or hide the background coordinate grid.
- **SNAP**: Toggle 5 mm grid snap.
- **ORTHO (`F8`)**: Constrain line drawing to orthogonal axes.
- **POLAR**: Enable 45-degree polar angle tracking.
- **OSNAP (`F3`)**: Open the **Object Snap (OSNAP) Settings** modal to toggle the master switch and individual geometric snap modes: `Endpoint`, `Midpoint`, `Center`, `Quadrant`, `Intersection`, `Perpendicular`, `Tangent`, and `Nearest`.

## Paper-Space Layouts & Title Blocks

Switch between **Model** space and formatted **Paper-Space** sheets from the bottom-left status bar tabs (`Model`, `A1 Plan`, `Part Sheet`):

- **Model**: Full interactive 2D drafting or 3D solid modeling canvas.
- **A1 Plan (1:50)** / **Part Sheet (1:1)**: Renders the drawing onto a framed white engineering sheet with dashed print margins and a structured title block (`PART`, `SHEET`, `UNITS`, `SCALE`), ready for one-click **Plot PDF** (`⌘P`).

<!-- mdbooklet:image width="100%" align="center" caption="Figure 6: Paper-Space A1 Plan Layout (1:50) with Sheet Border, Dashed Print Margins, and Engineering Title Block" -->
![Paper-Space A1 Plan Layout (1:50) with Sheet Border and Engineering Title Block](img/layout_light.png)

## Parametric Sketcher & Constraint Solver (`lib/cad_sketch`)

3D solids created from 2D profiles use `Sketch` objects located on `XY`, `XZ`, or `YZ` reference planes. Every entity references control points by stable `u64` IDs (`SketchPoint`, `Line`, `Circle`, `Arc`, `Polygon`).

`Sketch.solve(max_iters, tol)` runs an iterative damped projection solver and returns a `SolveReport` (`converged`, `iterations`, `max_residual`, `dof`, and `SolveStatus`):

| Constraint | Effect | Equations |
|---|---|---|
| `Fixed { p, x, y }` | Pins point `p` to exact `(x, y)` coordinates | 2 |
| `Coincident { p0, p1 }` | Drives distance between `p0` and `p1` to zero | 2 |
| `Horizontal` / `Vertical` | Equalizes `y` or `x` coordinates of two points | 1 |
| `PointX` / `PointY` | Drives a single coordinate to a target value | 1 |
| `Distance { p0, p1, value }` | Drives Euclidean distance `dist(p0, p1)` to `value` | 1 |
| `Parallel` / `Perpendicular` | Drives segment cross or dot product to zero | 1 |
| `EqualLength` | Equalizes Euclidean lengths of two segments | 1 |
| `Radius { entity_id, value }` | Sets circle or arc radius to `value` | 1 |
| `TangentLineCircle` | Drives perpendicular distance from circle center to line equal to radius | 1 |

Before extrusion or revolution, `Sketch.to_closed_profile(circle_segs)` extracts a counter-clockwise 2D contour (`ensure_ccw`) so 3D solid builders always generate outward-facing triangle normals.
