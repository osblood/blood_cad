# 3D Solid Modeling, Booleans & Viewport

`lib/cad_kernel` evaluates an ordered parametric feature tree (`CadDocument.features`) into watertight 3D triangle meshes (`PartBody`) and exact mass properties (`MassProps`). Switch the left palette to **Modeling** to create and combine 3D solids interactively.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 7: Pipe Flange with a Circular Bolt Pattern of 6. The named numbers at the right are notes: the part does not follow them" -->
![Parametric Pipe Flange showing 6x Circular Bolt Pattern and Parametric Variables](img/flange_light.png)

## 3D Primitives & Solid Features

All solid generators emit closed, outward-oriented meshes so signed volume integrals match analytic formulas:

| Group | Feature | Description |
|---|---|---|
| **3D Primitives** | `Box`, `ChamferBox` | Rectangular prism (`w * d * h`) and uniform 45-degree beveled chamfer box |
| | `Cylinder`, `Cone` | Axis-aligned cylinder (`pi * r^2 * h`) and frustum or pointed cone |
| | `Sphere`, `Torus` | UV sphere (`4/3 * pi * r^3`) and torus (`2 * pi^2 * R * r^2`) |
| **Solid Features** | `Extrude` (`SketchExtrude`) | Ear-clipped extrusion of convex or concave 2D sketch profiles |
| | `Revolve` (`SketchRevolve`) | Revolves a radial `(r, z)` sketch profile around Z (capped when `< 360` deg) |
| | `Loft` | Blends between two consecutive 2D sketches over a specified height |
| | `Hole` | Drills a cylindrical bore (`diameter`, `depth`, `x`, `y`) through the active solid |
| | `Shell` | Offsets vertices inward by `thickness` and appends an inverted inner cavity |
| | `Mirror` | Reflects a target body across `X`, `Y`, or `Z` at `offset` with corrected winding |

## CSG Booleans & Patterns

`Boolean { op, target_id, tool_id }` combines two earlier feature bodies using a pure-Blood arena-backed Binary Space Partitioning (BSP) tree (`lib/cad_kernel/csg.blood`):

- **Union (`A | B`)**: Clips interior faces and merges both exterior shells into one solid.
- **Subtract (`A \ B`)**: Carves cavities, bores, and pockets by subtracting the tool body from the target body.
- **Intersect (`A & B`)**: Retains only the volume shared by both solids.
- **Linear Pattern**: Duplicates a target solid `count` times along `(dx, dy, dz)`.
- **Circular Pattern**: Duplicates a target solid `count` times rotated evenly around Z over `angle_deg` (used for the 6-bolt Pipe Flange above and the 12-tooth Spur Gear below).

When a boolean or modifying feature consumes an upstream feature ID, the upstream body is marked consumed so it does not double-count in the final combined mesh or mass properties.

## Parametric Variables & Feature Inspector

- **Tree Tab**: Filter features by name or kind, select a feature, toggle suppression (eye icon), or delete it.
- **Props Tab**: Rename the selected feature, adjust its primary dimension with `-5 mm` / `+5 mm` (see below), reorder it `Up`/`Down` in the feature tree, assign a material color swatch, and inspect exact **Mass & Drawing Info** (Volume via divergence theorem, Surface Area, Bounding Size, and Triangle/Vertex counts).
- **Params Tab**: View and add named numbers (`flange_radius`, `bore_radius`, `teeth`, `pitch_diameter`, etc.) and inspect the live Undo/Redo session history stack. **The named numbers have no effect yet:** they are kept in the file, and no size follows them.

### Changing the size of a step

The buttons `-5 mm` and `+5 mm` change one size of a step, and the part is made again with all later steps:

| Step | What changes |
|---|---|
| `Box`, `ChamferBox` | the width |
| `Extrude` | the depth |
| `Cylinder`, `Sphere`, `Cone`, `Torus` | the radius, by 2.5 mm. For a cone it is the lower one, for a torus the large one |
| `Hole` | the diameter, by 2.5 mm |
| all others, such as `Revolve`, `Loft`, a boolean, a pattern or `Shell` | nothing |

You cannot type a number yet, and no command changes a step that is there. For an exact size, undo back to that step and make it again. Or write the part as a script, change the number there, and run it with `hcad run`.

<!-- mdbooklet:image width="100%" align="center" caption="Figure 8: 12-Tooth Spur Gear with its named numbers, which the part does not follow, and the Session History" -->
![Parametric 12-Tooth Spur Gear showing Parametric Variables and Session History](img/gear_light.png)

## Display Modes, View Presets, Section Cut & Orbit

The document strip and top toolbar provide immediate viewport inspection controls:

- **Five Display Modes**: `Shaded` (smooth 3-point studio Phong), `Edges` (shaded faces + sharp crease lines), `Wire` (full wireframe edge inspection), `Gooch` (cool-to-warm technical illustration shading), and `X-Ray` (translucent depth inspection).
- **Camera Presets & Projection**: One-click `Iso`, `Top`, `Front`, and `Right` views, `Fit` (`⌘0`) to frame the active solid, and `Ortho` to switch between Perspective and Orthographic projection (preserved across view preset changes).
- **Section Cut Plane (Z)**: Toggle `Section` in the document strip (or `View -> Enable Section Cut`) and drag the **Plane Z (mm)** slider in the `Props` tab to slice open solids along any Z elevation and inspect internal bores or wall thickness.
- **Smooth Interactive Orbit & Zoom**: Drag anywhere in the 3D viewport to orbit smoothly using fast interactive LOD and cached crease edges, snapping to full native resolution on mouse release. Scroll the mouse wheel to zoom in or out.
