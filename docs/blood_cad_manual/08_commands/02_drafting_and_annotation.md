# 2D Drafting, Hatch, Dimension & Modify Commands

Blood CAD includes 19 registered 2D drafting, hatch, annotation, block, and modify commands (`draft.*`), with `draft.modify` dispatching 12 AutoCAD-style modification operations. Entities are placed on the active layer (except annotations and dimensions, which default to `ANNOT` and `DIMS`) and respect locked-layer guards.

## 2D Drawing Commands

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `draft.line` | `L`, `LINE` | Draw a 2D line segment | `{"x0":-24,"y0":0,"x1":24,"y1":0}` |
| `draft.polyline` | `PL`, `PLINE` | Draw a closed 2D polyline | `{"x":-20,"y":-12,"w":40,"h":24}` |
| `draft.circle` | `C`, `DCIRCLE` | Draw a 2D drafting circle | `{"cx":0,"cy":0,"r":15}` |
| `draft.arc` | `A`, `ARC` | Draw a 2D circular arc (degrees) | `{"cx":0,"cy":0,"r":16,"start_deg":0,"end_deg":120}` |
| `draft.rect` | `REC`, `RECTANG` | Draw a 2D rectangle | `{"x":-22,"y":-14,"w":44,"h":28}` |
| `draft.polygon` | `POL` | Draw a regular N-sided 2D polygon | `{"cx":0,"cy":0,"r":16,"sides":6}` |
| `draft.ellipse` | `EL`, `ELLIPSE` | Draw a 2D ellipse | `{"cx":0,"cy":0,"rx":22,"ry":12}` |
| `draft.spline` | `SPL`, `SPLINE` | Draw a smooth 2D spline curve | `{"x":-28,"y":0,"span":56}` |
| `draft.point` | `PO`, `POINT` | Place a 2D point marker | `{"x":0,"y":0}` |

### Drawing Examples

```text
L 0,0 @60,0
L 60,0 @40<90
REC -30,-20 @60,40
C 0,0 12
POL 8 18
PO 15,10
draft.arc {"cx":0,"cy":0,"r":20,"start_deg":0,"end_deg":180}
```

## Hatching

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `draft.hatch` | `H`, `HATCH` | Create a hatched rectangular boundary (`ansi31`, `solid`, `cross`, `grid`) | `{"x":-18,"y":-12,"w":36,"h":24,"pattern":"ansi31","spacing":2.5}` |

```text
H ansi31
H cross
draft.hatch {"x":0,"y":0,"w":40,"h":20,"pattern":"grid","spacing":2.0}
```

## Dimensions, Text, Leaders & Tables

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `draft.text` | `T`, `TEXT`, `MTEXT` | Place a 2D multiline text label on `ANNOT` | `{"x":-12,"y":0,"text":"DETAIL NOTE","height":2.2}` |
| `draft.dim_linear` | `DIM`, `DIMLINEAR` | Add a linear dimension on `DIMS` (auto-computes distance if `label` omitted) | `{"x0":-22,"y0":-14,"x1":22,"y1":-14,"offset":-9,"label":"44"}` |
| `draft.dim_radius` | `DIMRAD` | Add a radius dimension on `DIMS` | `{"cx":0,"cy":0,"r":15,"label":"R15"}` |
| `draft.dim_angular` | `DIMANG` | Add an angular dimension on `DIMS` | `{"cx":0,"cy":0,"r":14,"start_deg":0,"end_deg":45,"label":"45 DEG"}` |
| `draft.leader` | `MLEADER`, `LEADER` | Add a multileader callout on `ANNOT` | `{"x0":0,"y0":0,"text":"TYP. 2X"}` |
| `draft.table` | `TABLE` | Add a part/schedule table on `ANNOT` | `{"x":36,"y":28,"title":"PART SCHEDULE"}` |

```text
T SECTION-A
DIM
draft.dim_linear {"x0":0,"y0":0,"x1":60,"y1":0,"offset":-8,"label":"60.0 mm"}
MLEADER M6-TAP
TABLE
```

## Blocks & Symbols

| Command ID | Alias(es) | Summary | JSON Parameters (Defaults) |
|---|---|---|---|
| `draft.block` | `BLOCK` | Define a reusable block from the latest 2D entity | `{"name":"BLK_1"}` |
| `draft.insert` | `INSERT` | Insert a named block instance with optional scale and rotation | `{"name":"SOFA","x":0,"y":0,"scale":1.0,"rotation_deg":0.0}` |

```text
C 0,0 6
BLOCK BOLT_M6
INSERT BOLT_M6
draft.insert {"name":"BOLT_M6","x":25,"y":15,"scale":1.0,"rotation_deg":45}
```

## 2D Modify Operations (`draft.modify`)

`draft.modify` operates on the specified entity `id` (or the most recently added 2D entity when `id` is omitted). All 12 operations are exposed as `draft.modify {"op":"<op>","value":<num>,"id":<opt>}` and through standard AutoCAD aliases:

| Operation (`op`) | Alias(es) | Default `value` | Behavior |
|---|---|---|---|
| `move` | `M` | `8.0` (`6.0` JSON) | Translate entity along `+X` by `value` |
| `copy` | `CO`, `COPY` | `10.0` | Duplicate entity offset by `(value, value * 0.5)` |
| `rotate` | `RO`, `ROTATE` | `30.0` | Rotate entity around origin by `value` degrees |
| `scale` | `SC`, `SCALE` | `1.25` | Scale entity uniformly around origin by `value` |
| `mirror` | `MI` | `0` | Mirror entity across the Y axis into a new entity |
| `offset` | `O`, `OFFSET` | `3.0` | Create a parallel offset copy at distance `value` |
| `trim` | `TR`, `TRIM` | `0` | Trim entity extent (`0.78×`) |
| `extend` | `EX`, `EXTEND` | `0` | Extend entity extent (`1.25×`) |
| `fillet` | `F`, `FILLET` | `4.0` | Add a 90° fillet arc of radius `max(value, 2.0)` |
| `chamfer` | `CHA`, `CHAMFER` | `4.0` | Add a 45° chamfer bevel of leg `max(value, 2.0)` |
| `array` | `AR`, `ARRAY` | `14.0` | Create a 4× linear array spaced by `value` along `+X` |
| `erase` | `E`, `ERASE` | `0` | Delete the target 2D entity from the document |

### Modify Examples

```text
REC -20,-12 @40,24
O 3
CO 45
RO 15
F 4
AR 18
draft.modify {"op":"scale","value":1.5,"id":2}
```
