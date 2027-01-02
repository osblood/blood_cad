# Development and Testing

Blood CAD validates its geometry kernel, file codecs, command engine, OSchema RPC daemon, and native desktop UI through four complementary verification layers driven from `hlab.toml` and the standard `Makefile`.

## Standard Make Targets

| Target | Command Executed | Purpose |
|---|---|---|
| `make libs` | Mirrors shared packages from `../blood_lib` and `../poraui` | Prepares `lib/` before any `blood` command |
| `make run` | `make install`, restarts `hcad`, launches `hcad_ui` | Full local dev loop for backend + desktop UI |
| `make ui` / `make ui-run` | `build_window.py hcad_ui.main target/hcad_ui` | Build or launch the native GPU desktop window |
| `make test-libs` | `blood test --guard` across all `lib.own` libraries | Runs all geometry, sketch, CSG, render, I/O, and engine unit tests |
| `make test-server` | `make gen && blood test --guard server` | Runs OSchema RPC and headless CLI tests for `hcad` |
| `make test-app` | `make ui && blood test --guard ui` | Runs all hostless PoraUI harness tests in `ui/hcad_ui_tests.blood` |
| `make snap` | Captures 9 Light + 10 Dark `1280x820` PNGs in `target/snaps/` | Headless GPU visual regression snapshots with header/dimension checks |
| `make docs-check` | `hdocs check docs/blood_cad_manual` | Verifies chapter discovery and reading order |
| `make docs-build` | `hdocs build docs/blood_cad_manual --strict` | Compiles PDF and ebook outputs with strict link and image checks |

## Library & Server Unit Tests

Every library listed in `lib.own` ships colocated unit tests (`lib/*/*_tests.blood`):

- **`cad_math`**: Vector/matrix/quaternion identities, Möller–Trumbore ray-triangle hit/miss tests, and analytic volume/area/centroid checks on unit and transformed cubes.
- **`cad_sketch`**: Solver convergence checks on constrained rectangles, perpendicular right triangles, parallel lines, equal lengths, circle radii, and tangent line-to-circle constraints.
- **`cad_kernel`**: Analytic volume verification for Box, Cylinder, Sphere, Cone, Torus, concave L-profile extrusion, Pappus-theorem solid of revolution, CSG `Union`/`Subtract`/`Intersect`, patterns, mirrors, sample parts, and Undo/Redo history.
- **`cad_render`**: Camera preset/orbit/zoom/fit tests, software z-buffered shading pixel verification, valid PNG header checks, and 2D/Paper-Space rendering.
- **`cad_io`**: Full round-trip tests for Binary STL, ASCII STL, Wavefront OBJ, DXF sketches, STEP AP214, 3MF, SVG, Vector PDF, and `.bcad` JSON serialization.
- **`cad_engine`**: Command catalog verification, multi-line CAD script execution, JSON command dispatch, and sketch-to-extrude workflows.
- **`server/` (`hcad`)**: End-to-end OSchema binary RPC dispatch across `document`, `model`, `export`, and `system` domains plus CLI argument parsing.

## Hostless UI Harness & Visual Snapshots (`ui/`)

The desktop workbench in `ui/` is tested without a physical display across three layers:

1. **Hostless PoraUI Harness (`ui/hcad_ui_tests.blood`)**: Drives `poraui.scene.Harness` across 9 test suites covering 3D primitives, solid features (`Extrude`, `Revolve`, `Loft`, `Hole`, `Shell`, `Mirror`, `LinearPattern`, `CircularPattern`), CSG booleans, desktop menus (`File | Edit | Model | View`) and `F3`/`F8` shortcuts, 3D orbit start/move/end and cached crease-edge invalidation, all 5 display modes (`Shaded`, `Edges`, `Wireframe`, `Gooch`, `X-Ray`), Section Cut, Layer Manager controls, Parametric Variables, Paper-Space layouts, OSNAP/New/File/Export modals, Command Palette, and Light/Dark theme switching.
2. **Headless GPU Capture (`make snap`)**: Renders deterministic `1280x820` PNG screenshots of 9 Light-mode scenes (`part`, `apartment`, `layout`, `flange`, `gear`, `sketch`, `wireframe`, `export_modal`, `new_modal`) and 10 Dark-mode scenes into `target/snaps/` and validates PNG headers, byte lengths, and dimensions.
3. **Live Window Debugging (`hcad_ui --debug`)**: Exposes the running window over the `ui_debug` socket for interactive inspection, click/type automation, and layout checks via `blood-ui-mcp`.
