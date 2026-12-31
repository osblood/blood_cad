# Command Bar, CLI & Batch Overview

Blood CAD routes every modeling, drafting, layer, viewport, and document operation through a single unified command engine (`cad_engine`, 57 registered commands). The same command catalog powers five entry points without duplicating geometry logic:

1. **Interactive Command Bar (`hcad_ui`)** — Bottom prompt in the desktop workbench supporting AutoCAD-style shorthand aliases, relative/polar coordinates, and JSON payloads.
2. **Command Palette (`⌘K`)** — Searchable overlay populated directly from `cad_engine.list_commands()`, displaying every command ID, category, summary, and default JSON parameter schema.
3. **Headless CLI (`hcad run`)** — Executes repeatable `--cmd` flags or multi-line `--script <file.cad>` files with `--save`, `--export`, and `--render` outputs.
4. **Single RPC (`model.run_command`)** — Executes one command line or JSON command against an open document over `rpc_bin.sock`.
5. **Atomic Batch RPC (`model.run_batch`)** — Executes an ordered array of commands in one round-trip for AI agents and automated pipelines.

## Command Syntax & Line Interpreter

`cad_engine.execute_line()` accepts two equivalent forms on every line:

- **Canonical JSON form**: `<command_id> <json_object>` — e.g. `feature.box {"w":40,"d":30,"h":12,"centered":true}`. Omitted fields fall back to documented defaults.
- **Shorthand / AutoCAD alias form**: `<verb> [arg1] [arg2] ...` — e.g. `box 40 30 12`, `L 0,0 @40<30`, or `subtract 1 2`. Command verbs are case-insensitive.
- **Comments & blank lines**: Empty lines and lines starting with `#` or `//` are ignored in scripts and batch calls.

Every command returns a structured `CommandReply` (`ok`, `message`, optional `feature_id`, and `data_json`) and records an undo checkpoint automatically before mutating the document.

## AutoCAD Coordinate Entry

2D drafting commands (`L`/`LINE`, `C`/`DCIRCLE`, `REC`/`RECTANG`, `PO`/`POINT`) parse standard AutoCAD coordinate tokens:

| Syntax | Meaning | Example |
|---|---|---|
| `x,y` | Absolute Cartesian coordinates in document units | `L 0,0 40,25` |
| `#x,y` | Explicit absolute Cartesian coordinates | `REC #10,10 #60,40` |
| `@dx,dy` | Relative Cartesian offset from the first point | `L 10,10 @30,0` |
| `@dist<angle` | Relative polar vector (distance and angle in degrees, CCW from `+X`) | `L 0,0 @50<45` |

## Agent & RPC Execution (`model.run_command` & `model.run_batch`)

AI agents and Hero flows can discover the full command registry at runtime via `model.list_commands()` and execute either single commands or multi-step scripts against any `document_id`.

### Single Command (`model.run_command`)

```json
{
  "document_id": "doc_1",
  "command": "feature.box {\"w\":60,\"d\":40,\"h\":12}"
}
```

Returns `CommandResult { ok, message, feature_id, data_json }`.

### Multi-Step Batch (`model.run_batch`)

```json
{
  "document_id": "doc_1",
  "commands": [
    "param wall 4 mm",
    "box 80 50 14",
    "cylinder 10 30",
    "subtract 1 2",
    "hole 6 30 25 0",
    "hole 6 30 -25 0",
    "doc.measure {}"
  ]
}
```

`model.run_batch` executes each entry in order through the same interpreter and returns `[CommandResult]`, letting an agent construct complete parametric parts or 2D drawings in a single RPC call.

## Script Execution via `hcad run`

Any sequence of shorthand or JSON commands can be saved in a `.cad` file and executed headlessly:

```bash
hcad run \
  --script bracket.cad \
  --save /tmp/bracket.bcad \
  --export /tmp/bracket.step \
  --render /tmp/bracket.png --view iso --mode edges --theme light
```

To inspect the live command catalog from a terminal, run `hcad commands` (human-readable) or `hcad commands --json` (machine-readable JSON array of `CommandInfo`).
