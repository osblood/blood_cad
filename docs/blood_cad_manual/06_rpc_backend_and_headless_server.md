# OSchema RPC Backend and Headless Server

Blood CAD splits cleanly into two Hero binaries: **`hcad`** (`server/`, headless binary RPC daemon + CLI with zero GUI/GPU libraries) and **`hcad_ui`** (`ui/`, native GPU PoraUI desktop workbench). This lets `hcad` run on headless Linux servers, containers, CI nodes, and agent workstations over `rpc_bin.sock` without X11, Wayland, Vulkan, or EGL.

## Contract Layout (`services/blood_cad/`)

The service contract lives in `services/blood_cad/` and is embedded directly into the `hcad` binary via `oschema meta` (`--meta` and `hero_router` introspection):

| Path | Role |
|---|---|
| `services/blood_cad/service.otoml` | `hero.service/1` manifest (`hcad --server`) |
| `services/blood_cad/oschema` | Symlink to `oschemas/` for `hero_router` discovery |
| `services/blood_cad/oschemas/document/` | Document lifecycle, persistence, undo/redo, and mass measurement (8 RPCs) |
| `services/blood_cad/oschemas/model/` | 3D primitives, 2D sketching, solid features, booleans, patterns, params, and command engine (26 RPCs) |
| `services/blood_cad/oschemas/export/` | CAD file export, inline text export, and headless PNG rendering (3 RPCs) |
| `services/blood_cad/oschemas/system/` | Public liveness ping and daemon health metrics (2 RPCs) |

Every mutating or read method verifies caller identity via `rpcbin.Caller.who()` (accepting local Hero `box`, `admin`, or authenticated `user_key` callers), while `system/ping` is `@auth(public)`.

## Running Headless

`hcad` obeys the standard Hero one-binary contract (`command_line.standard`):

```bash
# Run in the foreground on ~/hero/var/sockets/local/blood_cad/rpc_bin.sock
hcad --server

# Run under an isolated test service name (socket: .../test_blood_cad/rpc_bin.sock)
hcad --server test_blood_cad

# Manage via hero_proc (or screen fallback)
hcad --start
hcad --status
hcad --health
hcad --logs
hcad --stop

# Inspect embedded OSchema metadata and commit stamp
hcad --meta
hcad --version
```

On `SIGTERM` or `SIGINT`, `rpcbin.serve_until_told` closes the listener and removes `rpc_bin.sock` cleanly.

## OSchema Service Domains

The following pages are rendered directly from `services/blood_cad/oschemas/` at build time as vector type cards and RPC flow diagrams across all four domains (`document`, `model`, `export`, `system`).

!!oschemas path:../../services/blood_cad/oschemas order:document,model,export,system name:'RPC Schema Reference'
