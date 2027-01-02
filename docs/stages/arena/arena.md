# Arena

The room the boss of stages 01–11 is fought in, built by `src/stages/arena/` around the gate of the stage's `scenery` file. Hope walks in, the gate shuts behind them and the warning runs. A stage listed in `gamedata/bosses/shared/encounter/units.csv` (unit, name and chip) runs the encounter of `src/bosses/shared/encounter/` there with its [boss](../../bosses/bosses.md); one that is not ends at the warning. Stage 00 has its own arena.

The fight's music is Stage 00's boss track. The camera is still, centered on the room, and stands back enough to show all of it plus `arena_margin` (`gamedata/stages/camera/camera.csv`) past each wall, so Hope is never cut by the edge of the screen; on a screen narrower than 16:9 it stands farther back. Stage 00 and the [lab](../../debug/lab.md) frame theirs the same way. A boss may ask for a camera that stands at least so far back, or higher (`arena_camera_distance`, `arena_camera_rise` in its CSV). Destroying the boss gives its chip and ends the stage; after CHORUS the room changes into the central core (`src/stages/arena/core/`, `gamedata/stages/arena/core/core.csv`) and its [final form](../../bosses/chorus_final.md) is fought before the stage ends.

From left to right: the outside of the building with the zone's name, the bulkhead the gate drops out of, a back wall with four openings onto the backdrop between steel pillars, or a single window across all of it, a roof with lamps, and a far wall with a sealed blast door (`door/arena_door.gd`). A boss that comes in by that door (`Boss.uses_door`, only [RELAY](../../bosses/relay.md) so far) has it rise into the wall and close again before the fight; the others drop in. Nothing stands in front of the play plane.

## Data

`gamedata/stages/arena/stage_XX.csv`, one `key,value` file per stage. Colors come from the dressing zone the gate stands in.

| Key | What it sets |
| --- | --- |
| `view` | What the back wall opens with: four `windows` (glazed), four openings with `bars` (a grille), or a `panorama`, one window from just over the floor to just under the roof (`src/stages/arena/view/`) |
| `wall` | Pattern of the walls, one of the dressing's back wall patterns |
| `height` | Roof over the floor, at least 5.4 so the raised gate hides in the wall |
| `decor` | What fills the room: a set of pieces of its own, or `none` |

## Decor

Each room is being given its own, one boss at a time. A set is a folder of `src/stages/arena/decor/`, named in `ArenaDecor.KINDS`; everything in it stands behind the play plane, has no collision and keeps clear of the colors of the boss and of Hope.

| Set | Stage | What it holds |
| --- | --- | --- |
| `comms` | 01 | The control room of the main relay: a desk of three positions with its receiver, its round scope and the faders of the shelters; a rack and a tape recorder; the dish of the streets, larger and darker, and a mast through the roof; over the window, a cable tray, two horns and the board of the relay, with twelve shelters on the line and one that still answers |

What moves in `comms` is built apart from the merged scenery (`src/stages/arena/decor/comms/motion/`): the screens and the scope run, the needles jump, the reels drag, the dish hunts for a signal, the chairs and loose cables sway, the horns crackle and the board calls the shelters one by one. Values: `gamedata/stages/arena/decor/comms.csv`.

The room is half wrecked by RELAY (`src/stages/arena/decor/comms/damage/`): panels torn out of the roof, hanging by an edge with the cables spilling out of the holes (`panel_sway`), live ends that spark about every `spark_seconds`, a lamp held by one end whose light fails, a stretch of the cable tray down, the board by one hanger, webs of steel cable, a cabinet run through, a chair thrown over and rubble under the holes. The holes fall on the panels the roof has painted.

## Cracked window

The `panorama` glass carries a large, still crack in the middle: `size` is how far it reaches toward the ends of the window (1 is all the way), `width` how thick its lines are and `opacity` how solid they look. Code: `src/stages/arena/view/crack/`; values: `gamedata/stages/arena/view/crack.csv`.
