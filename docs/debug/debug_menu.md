# Debug menu

F1 opens a modal of development tools and pauses the game (on Mac keyboards it may need Fn+F1). F1,
Esc or a click outside closes it. The dialog is the same size on every tab. On a gamepad, Select opens it and L1 / R1 change tabs. So do left and right, by arrows or D-pad, on the row of tabs (up from the first row) or past the edge of what the tab holds. It only answers in debug builds.

| Tab | What it does |
| --- | --- |
| Checkpoints | A text row per checkpoint of the stage (zone, name and approximate distance along it); click it, or pick it with the arrows and Enter, to move Hope there with full health, skipping the opening |
| Stage | Switches to another stage or to the [stage select](../menus/mission_select.md); stages not built yet are disabled. Also in the stage select, where it is the only tab |
| Free camera | Freezes the game and roams the stage in side view or first person ([Free camera](free_camera.md)) |
| Final form | Only in Stage 11: starts the fight with [CHORUS's final form](../bosses/chorus_final.md), with full health, without destroying its head first |

Checkpoints are listed in `gamedata/stages/checkpoints/`, and the Stage tab in `gamedata/debug/menu/stages.csv`
(put a stage's scene there once it is built). To add a group of tools, build its control and
call `DebugMenu.add_tab(title, content, focus)` from the scene that owns the behavior.

## Chips

**Enable all** turns every chip on or off at once. Under it, one switch per [Upgrade Chip](../player/upgrade_chips.md) in two columns, in any stage. They stay on across stages until the game closes.
