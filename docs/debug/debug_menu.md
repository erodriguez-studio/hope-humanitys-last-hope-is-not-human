# Debug menu

F1 opens a modal of development tools and pauses the game (on Mac keyboards it may need Fn+F1). F1,
Esc or a click outside closes it. The dialog is the same size on every tab. On a gamepad, Select opens it and L1 / R1 change tabs. It only answers in debug builds.

| Tab | What it does |
| --- | --- |
| Checkpoints | A text row per checkpoint of the stage (zone, name and approximate distance along it); click it, or pick it with the arrows and Enter, to move Hope there with full health, skipping the opening |
| Free camera | Freezes the game and roams the stage in side view or first person ([Free camera](free_camera.md)) |

Checkpoints are listed in `gamedata/stages/checkpoints/`. To add a group of tools, build its control and
call `DebugMenu.add_tab(title, content, focus)` from the scene that owns the behavior.
