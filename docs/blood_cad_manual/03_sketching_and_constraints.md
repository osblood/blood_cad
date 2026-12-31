# Sketching and Constraints

Parametric parts begin with 2D profiles defined in `lib/cad_sketch`. A `Sketch` sits on a reference plane (`XY`, `XZ`, or `YZ`) at a signed normal offset and stores control points, curve entities, and geometric constraints.

## Sketch Entities

Every entity references control points by stable `u64` identifiers so constraints and downstream features survive edits cleanly.

| Entity | Parameters | Description |
|---|---|---|
| `SketchPoint` | `id`, `x`, `y`, `fixed` | 2D control point; pinned points have zero solver weight (`fixed = true`) |
| `Line` | `id`, `p0`, `p1` | Straight line segment connecting two sketch points |
| `Circle` | `id`, `center`, `radius` | Full circle referenced by its center point ID and radius |
| `Arc` | `id`, `center`, `radius`, `start_angle`, `end_angle` | Circular arc with angles in radians CCW from +X |
| `Polygon` | `id`, `points`, `closed` | Ordered vertex chain for open polylines or closed regular polygons |

High-level builders simplify common drafting tasks:

- `Sketch.add_rect(x, y, w, h)` creates 4 points, 4 lines, and 6 constraints (`Horizontal`, `Vertical`, and `Distance` for width and height) with the origin corner pinned.
- `Sketch.add_regular_polygon(cx, cy, radius, sides)` constructs a closed N-sided polygon.

## Constraint Solver

`Sketch.solve(max_iters, tol)` runs an iterative damped projection solver over all attached constraints and returns a `SolveReport` containing `converged`, `iterations`, `max_residual`, estimated degrees of freedom (`dof`), and `SolveStatus` (`Solved`, `UnderConstrained`, `OverConstrained`, `NotConverged`).

| Constraint | Residual / Effect | Equations |
|---|---|---|
| `Fixed { p, x, y }` | Pins point `p` to exact `(x, y)` coordinates | 2 |
| `Coincident { p0, p1 }` | Drives distance between `p0` and `p1` to zero | 2 |
| `Horizontal { p0, p1 }` | Equalizes `y` coordinates of `p0` and `p1` | 1 |
| `Vertical { p0, p1 }` | Equalizes `x` coordinates of `p0` and `p1` | 1 |
| `PointX { p, value }` | Drives `p.x` to `value` | 1 |
| `PointY { p, value }` | Drives `p.y` to `value` | 1 |
| `Distance { p0, p1, value }` | Drives Euclidean distance `|p1 - p0|` to `value` | 1 |
| `Parallel { a0, a1, b0, b1 }` | Drives normalized 2D cross product of segments `a` and `b` to zero | 1 |
| `Perpendicular { a0, a1, b0, b1 }` | Drives normalized dot product of segments `a` and `b` to zero | 1 |
| `EqualLength { a0, a1, b0, b1 }` | Equalizes Euclidean lengths of segments `a` and `b` | 1 |
| `Radius { entity_id, value }` | Sets circle or arc radius to `value` | 1 |
| `TangentLineCircle { a0, a1, entity_id }` | Drives perpendicular distance from circle center to line equal to radius | 1 |

## Profile Extraction

Before extrusion or revolution, `Sketch.to_closed_profile(circle_segs)` extracts a counter-clockwise 2D contour (`Vec<Vec2>`):

1. Explicit `Polygon` and `Circle` entities are sampled directly (`circle_segs` vertices for circles).
2. Otherwise, `Line` entities are chained end-to-end into a closed loop regardless of individual edge direction.
3. The resulting loop is oriented counter-clockwise using the signed shoelace area (`ensure_ccw`) so 3D solid builders always generate outward-facing triangle normals.
