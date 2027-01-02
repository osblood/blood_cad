# Introduction

**Blood CAD is an app to design things that somebody will make: a part in 3D for a printer, or the plan of a flat with its sizes.** It works in a window, and also without one, for a script or an agent. It runs on your own machine.

> **Part of Hero OS.** [Hero OS](https://bloodos.twin.tf/hero-os/) is all our apps together: one place to work for people and agents, on a machine that is yours. `hcad` is one of them.

## Why we made it

You design a bracket: a plate, a hole in the middle, a tube on top. You print it, and the hole is too small. If the app keeps only the finished shape, you begin again. Blood CAD keeps the steps. You change the step of the hole, and the part is made again with all that came after it.

The second problem is a part that is needed in many sizes, or one that an agent designs for you. That must be possible without somebody who clicks in a window.

Blood CAD is a port of [CADCraft](https://github.com/storytold/cadcraft), which is open source, with more 3D in it. We thank its makers. Ours is written in Blood, the language of our apps.

## What it does

| You can | With |
|---|---|
| build a part from boxes, tubes, balls, cones and rings | [3D shapes](05_solid_modeling.md) |
| draw a flat shape, and pull it up or turn it round to a solid | [sketches](04_sketching_and_constraints.md), with 12 kinds of rules such as *these two lines are equally long* |
| add parts together, drill holes, hollow them out, repeat them | [cutting and repeating](05_solid_modeling.md) |
| draw a plan with layers, hatching, sizes and a table | [2D drawing](04_sketching_and_constraints.md) |
| know the volume, the surface and the size, or cut the part open to look inside | the tab [Props](05_solid_modeling.md) |
| print it, or send it to another app | [STL, 3MF, OBJ, STEP, DXF, SVG, PDF and PNG](07_cli_and_export_formats.md) |

<!-- mdbooklet:image width="100%" align="center" caption="Figure 1: Blood CAD Desktop Workbench in Light Mode showing the Mounting Bracket, Feature Tree, and 3D Modeling Palette" -->
![Blood CAD Desktop Workbench in Light Mode showing the Mounting Bracket, Feature Tree, and 3D Modeling Palette](img/part_light.png)

The tools are at the left. At the right is the list of steps. At the bottom you can type commands. Who knows AutoCAD will recognise many of them, such as `L` for a line.

## How it fits together

<!-- mdbooklet:image width="100%" align="center" caption="The steps are kept, the shape is made from them, and the files come from the shape" -->
![Who uses it, the two programs, the code that they share, and your files](svg/parts.svg)

1. There are two programs. `hcad_ui` is the window. `hcad` has no window: you give it commands, or it runs as a service for other apps.
2. Both contain the same code, with the same 57 commands. The window does not need the service to run.
3. The app keeps the steps in their order. After each change it makes the shape again from the first step to the last.
4. The picture, the volume and the files all come from that one shape.
5. Your work is a `.bcad` file: the steps and the drawings, as text.

More in [Architecture](03_architecture.md).

## What makes it different

- **It also works without a window.** `hcad` makes, measures, draws and exports a part on a server that has no screen and no graphics card.
- **You can design in text.** Three short lines make a plate with a hole. So a script can do it, and an agent too. See [Commands](08_commands/01_overview.md).
- **3D parts and 2D plans are in one app**, and in one file.
- **The file is text that you can read.** You can put a `.bcad` file in Git and see what changed.

Larger design apps do other things better: true round shapes, exact STEP files, and sizes that follow from each other. See below.

## How far it is

- **It works:** the shapes, cutting, repeating, sketches, 2D plans, undo up to 64 steps, and the files in [Formats](07_cli_and_export_formats.md). In automatic tests the volume of each basic shape is compared with the formula from the school book. A box is exact, and round shapes are at most 1 to 3 percent off: see [Testing](08_development_and_testing.md).
- **Open work of the service stays open over a stop:** it is written some seconds after each change. Only what you could undo is gone then.
- **Round is not quite round.** A tube is made of flat faces. The volume and the sizes are those of that shape. For a 3D printer that is mostly fine, for a bearing it is not.
- **A STEP file** holds those flat faces too, and not true curves.
- **Changing a size is still simple.** In the window you make the main size of a step larger or smaller with two buttons. You cannot type a number there, and there is no command that changes a step that is there already.
- **The named numbers in the tab *Params* do nothing yet.** You can write them down, but no size follows them.
- It is new. Measure twice before you cut metal.

## Where to go

| You want to | Read |
|---|---|
| make your first part and your first plan | [A 3D part and a 2D plan in 5 minutes](02_getting_started_walkthrough.md) |
| draw a plan, or a sketch for a part | [2D drawing, sketches and layers](04_sketching_and_constraints.md) |
| build in 3D | [3D parts](05_solid_modeling.md) |
| print, export or write a script | [Commands and files](07_cli_and_export_formats.md), [All commands](08_commands/01_overview.md) |
| use it from another app | [The service](06_rpc_backend_and_headless_server.md) |
| find a key, or know how it is built | [Architecture, window and keys](03_architecture.md) |
| work on it | [Building and testing](08_development_and_testing.md) |
