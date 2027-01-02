# Architecture

Modular: every feature has its own folder, and `gamedata/` and `docs/` follow the same split.

| Folder | What it holds |
| --- | --- |
| `core/config/` | CSV loading and validation |
| `core/input/` | Keyboard and gamepad bindings |
| `core/scene_management/` | Scene changes |
| `src/` | Gameplay by owner: `player/`, `enemies/`, `bosses/`, `items/`, `stages/`, `debug/`; shared code in `shared/` (`rendering/`, with the lit [finish](enemies/shared/technical.md#finish) in `rendering/finish/`, `damage/`, `view/`, `lettering/`, the game's own display face, and `saber/`, the saber of light of the Ripper and CHORUS's final form) |
| `gamedata/` | CSV values, split like `src/`, plus `menus/` |
| `scenes/menus/`, `scenes/stages/` | One folder per screen or stage |
| `tests/` | Split like `src/`, plus `tools/` (screenshots and character sheets) |

In `gamedata/`, a single record is a `key,value` file, one value per line. Columns are only for lists of several records.

## Tests

    /Applications/Godot.app/Contents/MacOS/Godot --headless --path . res://tests/stages/playthrough.tscn
    /Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/tools/capture.tscn -- <folder>
    /Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/stages/tour.tscn -- <folder>

    /Applications/Godot.app/Contents/MacOS/Godot --headless --path . res://tests/debug/menu/debug_menu.tscn
    /Applications/Godot.app/Contents/MacOS/Godot --headless --path . res://tests/debug/free_camera/free_camera.tscn

Run the cannon checks headlessly, or render the three shots and wall impact for review.

    /Applications/Godot.app/Contents/MacOS/Godot --headless --fixed-fps 60 --path . res://tests/player/weapon/cannon.tscn
    /Applications/Godot.app/Contents/MacOS/Godot --fixed-fps 60 --path . res://tests/player/weapon/cannon.tscn -- <folder>
