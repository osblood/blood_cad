# Solid Modeling

`lib/cad_kernel` evaluates an ordered parametric feature tree (`CadDocument.features`) into watertight 3D triangle meshes (`PartBody`) and exact mass properties (`MassProps`).

## Primitives and Sketch-Based Solids

All solid generators emit closed, outward-oriented meshes so signed volume integrals match analytic formulas:

| Feature | Parameters | Analytic Volume Check |
|---|---|---|
| `Box` | `w`, `d`, `h`, `centered` | `w * d * h` |
| `ChamferBox` | `w`, `d`, `h`, `bevel`, `centered` | Uniform 45-degree beveled vertical corners and top/bottom perimeters |
| `Cylinder` | `radius`, `height`, `segments`, `centered` | `pi * r^2 * h` |
| `Sphere` | `radius`, `rings`, `segments` | `(4/3) * pi * r^3` |
| `Cone` | `radius_bottom`, `radius_top`, `height`, `segments`, `centered` | Frustum or pointed cone (`radius_top = 0`) |
| `Torus` | `major_radius`, `minor_radius`, `major_segs`, `minor_segs` | `2 * pi^2 * R * r^2` |
| `SketchExtrude` | `sketch_index`, `depth` | Ear-clipping triangulation handles both convex and concave 2D profiles |
| `SketchRevolve` | `sketch_index`, `angle_deg`, `segments` | Revolves radial `(r, z)` profile around Z; caps ends when `< 360` deg |

## CSG Boolean Operations

`Boolean { op, target_id, tool_id }` combines two earlier feature bodies using a pure-Blood arena-backed Binary Space Partitioning (BSP) tree (`lib/cad_kernel/csg.blood`):

- **`Union` (`A | B`)**: Clips polygons of `A` against `B` and `B` against `A` to remove interior faces, merging the remaining exterior shells.
- **`Subtract` (`A \ B`)**: Inverts `A`, clips against `B`, removes overlapping volumes, and inverts the combined result to carve cavities, bores, and slots.
- **`Intersect` (`A & B`)**: Retains only the volume shared by both solids.

When a boolean or modifying feature consumes an upstream feature ID, the upstream body is marked consumed so it does not double-count in the final combined mesh or mass properties.

## Transforms, Mirrors, Patterns, and Shelling

| Modifier | Behavior |
|---|---|
| `Transform` | Composes `Translate * Rz * Ry * Rx * Scale`; automatically flips triangle winding if scale determinant is negative |
| `Mirror` | Reflects vertices across `X`, `Y`, or `Z` plane at `offset`, flipping triangle winding to keep outward normals |
| `LinearPattern` | Duplicates a target solid `count` times with incremental offset `(dx, dy, dz)` |
| `CircularPattern` | Duplicates a target solid `count` times rotated evenly around the Z axis over `angle_deg` |
| `Shell` | Offsets vertices inward along averaged vertex normals by `thickness` and appends an inverted inner cavity |

## Feature Tree Rebuild and Mass Properties

Calling `CadDocument.rebuild()` solves referenced sketches, evaluates all non-suppressed features sequentially, combines active bodies into a single `TriMesh`, and computes `MassProps`:

- **Volume**: Sum of signed tetrahedron volumes `(1/6) * v0 . (v1 x v2)` across all triangles.
- **Surface Area**: Sum of triangle areas `(1/2) * |(v1 - v0) x (v2 - v0)|`.
- **Centroid**: Volume-weighted average of tetrahedron centroids.
- **Bounding Box**: Tight axis-aligned `Aabb3` enclosing all vertices.
