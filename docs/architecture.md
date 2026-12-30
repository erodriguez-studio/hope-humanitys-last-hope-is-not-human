# Architecture

Modular: every feature has its own folder, and `gamedata/` and `docs/` follow the same split.

| Folder | What it holds |
| --- | --- |
| `core/config/` | CSV loading and validation |
| `core/input/` | Keyboard and gamepad bindings |
| `core/scene_management/` | Scene changes |
| `src/player/` | Hope's body: `audio/`, `chips/`, `effects/`, `hud/`, `movement/`, `visual/`, `weapon/` |
| `src/debug/` | Development shortcuts: `free_camera/`, `menu/` |
| `src/enemies/` | One folder per enemy (`worker/`, `watcher/`, `turret/`) and `shared/` |
| `src/items/` | One folder per item (`health_capsule/`, `extra_life/`) and `shared/` |
| `src/stages/` | Code shared by stages: `atmosphere/`, `backgrounds/`, `boss/`, `camera/`, `ceiling/`, `checkpoints/`, `decoration/` (`kit/` for the shared modelling and paint, then one folder per zone or kind of scenery), `enemies/`, `floor/`, `intro/`, `landmarks/`, `music/`, `pause/`, `wall/` |
| `src/shared/rendering/` | Mesh building, shaders and placeholder shapes |
| `src/shared/damage/` | Arcs and smoke of damaged machines, Hope and enemies (`DamageSigns`) |
| `src/shared/view/` | What is on screen is what is in play (`ScreenView`) |
| `scenes/menus/`, `scenes/stages/` | One folder per screen or stage |
| `gamedata/debug/` | `free_camera/` speeds and framing |
| `gamedata/menus/` | `model_viewer/` roster and `title/` music volume |
| `gamedata/player/` | `audio/`, `chips/`, `effects/`, `movement/`, `visual/` and `weapon/` values |
| `gamedata/enemies/` | Values per enemy and their shared colors |
| `gamedata/items/` | Values per item and how they float |
| `gamedata/stages/` | `atmosphere/`, `backgrounds/`, `camera/`, `ceiling/`, `checkpoints/`, `decoration/` (with `look/` and `posters/`), `enemies/`, `floor/`, `intro/`, `music/`, `pause/`, `tour/` (test camera stops) and `wall/` values |
| `tests/stages/`, `tests/player/`, `tests/enemies/`, `tests/items/`, `tests/debug/`, `tests/tools/` | Playthrough bot, cannon tests, enemy sheets, screenshot tool, stage tour and character sheets, debug menu checks |

## Tests

    /Applications/Godot.app/Contents/MacOS/Godot --headless --path . res://tests/stages/playthrough.tscn
    /Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/tools/capture.tscn -- <folder>
    /Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/stages/tour.tscn -- <folder>


    /Applications/Godot.app/Contents/MacOS/Godot --headless --path . res://tests/debug/menu/debug_menu.tscn
    /Applications/Godot.app/Contents/MacOS/Godot --headless --path . res://tests/debug/free_camera/free_camera.tscn

Run the cannon checks headlessly, or render the three shots and wall impact for review.

    /Applications/Godot.app/Contents/MacOS/Godot --headless --fixed-fps 60 --path . res://tests/player/weapon/cannon.tscn
    /Applications/Godot.app/Contents/MacOS/Godot --fixed-fps 60 --path . res://tests/player/weapon/cannon.tscn -- <folder>
