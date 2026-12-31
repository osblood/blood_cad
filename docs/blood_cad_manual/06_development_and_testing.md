# Development and Testing

Blood CAD validates its geometry kernel, file codecs, command engine, and desktop UI through four complementary verification layers driven from the repository `Makefile`.

## Standard Make Targets

| Target | Command Executed | Purpose |
|---|---|---|
| `make libs` | Mirrors shared packages from `../blood_lib` and `../poraui` | Prepares `lib/` before any `blood` command |
| `make check` | `blood --all-errors check`, `blood lint`, `blood test --guard` | Full type, ownership, lint, and unit/harness test gate |
| `make build` | `build_window.py hcad.main target/hcad` | Builds the native GPU desktop and CLI binary |
| `make install` | Atomic copy of `target/hcad` to `~/hero/bin/hcad` | Installs `hcad` on `$PATH` |
| `make snap` | Runs `hcad --scene ... --snap` across 5 scenes in dark/light | Captures and validates headless PNG snapshots in `target/snaps/` |
| `make docs-check` | `hdocs check docs/blood_cad_manual` | Verifies chapter discovery and reading order |
| `make docs-build` | `hdocs build docs/blood_cad_manual --strict` | Compiles PDF and ebook outputs with strict link checks |

## Unit Tests (`lib/*/*_tests.blood`)

Every library under `lib/` ships colocated unit tests that run with `blood test --guard`:

- **`cad_math`**: Vector/matrix/quaternion identities, Möller–Trumbore ray-triangle hit/miss tests, and analytic volume/area/centroid checks on unit and transformed cubes.
- **`cad_sketch`**: Solver convergence checks on constrained rectangles, perpendicular right triangles, parallel lines, equal lengths, circle radii, and tangent line-to-circle constraints.
- **`cad_kernel`**: Analytic volume verification for Box, Cylinder, Sphere, Cone, Torus, concave L-profile extrusion, Pappus-theorem solid of revolution, CSG `Union`/`Subtract`/`Intersect`, patterns, mirrors, sample parts, and Undo/Redo history.
- **`cad_render`**: Camera preset/orbit/zoom/fit tests, software z-buffered shading pixel verification, valid PNG header checks, and GPU canvas projection output.
- **`cad_io`**: Full round-trip tests for Binary STL, ASCII STL, Wavefront OBJ, DXF sketches, STEP AP214 header/entity validation, SVG output, and `.bcad` JSON serialization.
- **`cad_engine`**: Command catalog verification, multi-line CAD script execution, JSON command dispatch, and sketch-to-extrude workflows.

## Hostless UI Harness and Headless Snapshots

The desktop workbench in `app/` is tested without a physical display in two ways:

1. **Hostless PoraUI Harness (`app/hcad_tests.blood`)**: Drives `poraui.scene.Harness` across empty and populated scenes—clicking toolbar primitives, applying CSG booleans, switching views (`Top`, `Wire`, `X-Ray`), toggling Light/Dark themes, running command-line text, and exercising Undo/Redo—asserting both `Model` state and `h.speak(...)` accessibility text.
2. **Headless Capture (`make snap`)**: Renders deterministic `1280x820` PNG screenshots of the `empty`, `part`, `sketch`, `wireframe`, and `flange` scenes into `target/snaps/` and validates PNG headers, byte lengths, and image dimensions.
3. **Live Window Debugging (`hcad --debug`)**: Exposes the running window over the `ui_debug` socket for interactive inspection, click/type automation, and layout checks via `blood-ui-mcp`.
