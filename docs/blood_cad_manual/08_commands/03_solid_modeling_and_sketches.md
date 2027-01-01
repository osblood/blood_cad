# 3D Primitives, Sketches, Booleans & Patterns

Parametric 3D modeling in Blood CAD is history-based: every primitive, sketch extrusion, revolution, loft, boolean, transform, mirror, pattern, or shell appends a numbered feature (`#1`, `#2`, …) to the feature tree and rebuilds the active solid bodies.

## 3D Primitives & Sketch-Driven Solid Features

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `feature.box` | `box` | Add a parametric box primitive | `{"w":30,"d":20,"h":12,"centered":true,"name":"Box"}` |
| `feature.cylinder` | `cylinder`, `cyl` | Add a parametric cylinder along Z | `{"radius":10,"height":24,"segments":28,"centered":true}` |
| `feature.sphere` | `sphere` | Add a UV sphere centered at origin | `{"radius":14,"rings":16,"segments":24}` |
| `feature.cone` | `cone` | Add a cone or frustum along Z | `{"radius_bottom":12,"radius_top":0,"height":24,"segments":24,"centered":true}` |
| `feature.torus` | `torus` | Add a torus around the Z axis | `{"major_radius":18,"minor_radius":5,"major_segs":28,"minor_segs":16}` |
| `feature.chamfer_box` | `chamferbox`, `cbox` | Add a box with uniform 45° chamfered edges | `{"w":40,"d":30,"h":14,"bevel":2.5,"centered":true}` |
| `feature.extrude` | `extrude` | Extrude a closed 2D sketch along its plane normal | `{"sketch_index":0,"depth":15}` |
| `feature.revolve` | `revolve` | Revolve a closed 2D sketch around the Z axis | `{"sketch_index":0,"angle_deg":360,"segments":32}` |
| `feature.loft` | `loft` | Loft a smooth 3D solid between two closed 2D sketches | `{"sketch_a":0,"sketch_b":1,"height":24}` |

### Primitive & Sketch-to-Solid Examples

```text
box 60 40 12
cbox 50 35 16 2.5
cyl 10 24
sphere 14
cone 12 4 20
torus 18 5
rect 40 25
extrude 0 15
```

## 2D Parametric Sketches (`sketch.*`)

Sketches are stored in `doc.sketches` (0-indexed) and feed `feature.extrude`, `feature.revolve`, and `feature.loft`.

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `sketch.rect` | `rect` | Create and solve a constrained 2D rectangle sketch | `{"name":"Sketch","w":40,"h":25,"x":-20,"y":-12.5}` |
| `sketch.circle` | `circle` | Create a 2D circle sketch | `{"name":"Circle","cx":0,"cy":0,"radius":15}` |
| `sketch.slot` | `slot` | Create a 2D obround slot sketch | `{"name":"Slot","cx":0,"cy":0,"length":36,"width":14}` |
| `sketch.polygon` | `polygon` | Create a regular N-sided polygon sketch | `{"name":"Polygon","cx":0,"cy":0,"radius":18,"sides":6}` |
| `sketch.solve` | *(JSON only)* | Run the geometric constraint solver (up to 300 iterations) on a sketch | `{"sketch_index":0}` |

```text
rect 40 25
circle 12
loft 0 1 28
sketch.solve {"sketch_index":0}
```

## 3D Booleans, Holes, Transforms, Patterns & Shell

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `feature.hole` | `hole` | Drill a cylindrical hole through the active solid body | `{"diameter":10,"depth":30,"x":0,"y":0}` |
| `feature.boolean` | `subtract`/`diff`/`cut`, `union`/`fuse`, `intersect` | CSG Boolean on two feature IDs (`union`, `subtract`, `intersect`) | `{"op":"subtract","target_id":1,"tool_id":2}` |
| `feature.transform` | `move`, `translate` | Translate, rotate (deg), and scale a solid feature | `{"target_id":1,"tx":0,"ty":0,"tz":0,"rx":0,"ry":0,"rz":0,"sx":1,"sy":1,"sz":1}` |
| `feature.mirror` | `mirror` | Mirror a solid across an `x`, `y`, or `z` plane | `{"target_id":1,"axis":"x","offset":0}` |
| `feature.linear_pattern` | `pattern` | Repeat a solid linearly along `(dx, dy, dz)` | `{"target_id":1,"count":3,"dx":20,"dy":0,"dz":0}` |
| `feature.circular_pattern` | `cpattern` | Repeat a solid around the Z axis | `{"target_id":1,"count":6,"angle_deg":360}` |
| `feature.shell` | *(JSON only)* | Create a thin-walled hollow shell from a solid | `{"target_id":1,"thickness":2.0}` |

### Boolean & Pattern Examples

```text
box 80 50 12
cyl 12 24
subtract 1 2
hole 6 24 25 0
hole 6 24 -25 0
move 1 0 0 6
mirror 1 x 0
pattern 2 4 15 0 0
cpattern 2 6 360
feature.shell {"target_id":1,"thickness":2.0}
```

## Feature Tree & Parametric Variables

`param.set` keeps a number with a name in the file. **It has no effect yet:** no size of a step follows it. There is also no command that changes the sizes of a step that is there: delete or undo it, and add it again.

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `feature.suppress` | `suppress` | Toggle suppression on a feature by ID | `{"id":1}` |
| `feature.delete` | `delete`, `del` | Delete a feature from the tree by ID | `{"id":1}` |
| `feature.reorder` | *(JSON only)* | Move a feature up or down in the feature tree | `{"id":1,"up":true}` |
| `param.set` | `param` | Define or update a named number (a note only, no size follows it yet) | `{"name":"thickness","value":6,"unit":"mm"}` |
| `param.list` | *(JSON only)* | List all named numbers as JSON | `{}` |

```text
param plate_w 80 mm
param bore_r 9 mm
param.list {}
suppress 2
feature.reorder {"id":3,"up":true}
del 4
```
