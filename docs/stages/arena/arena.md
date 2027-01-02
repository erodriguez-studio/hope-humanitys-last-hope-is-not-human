# Arena

The room the boss of stages 01–11 is fought in, built by `src/stages/arena/` around the gate of the stage's `scenery` file. Hope walks in, the gate shuts behind them and the warning runs. A stage listed in `gamedata/bosses/shared/encounter/units.csv` (unit, name and chip) runs the encounter of `src/bosses/shared/encounter/` there with its [boss](../../bosses/bosses.md); one that is not ends at the warning. Stage 00 has its own arena.

The fight's music is Stage 00's boss track. The camera is still, centered on the room, and stands back enough to show all of it plus `arena_margin` (`gamedata/stages/camera/camera.csv`) past each wall, so Hope is never cut by the edge of the screen; on a screen narrower than 16:9 it stands farther back. Stage 00 and the [lab](../../debug/lab.md) frame theirs the same way. A boss may ask for a camera that stands at least so far back, or higher (`arena_camera_distance`, `arena_camera_rise` in its CSV). Destroying the boss gives its chip and ends the stage; after CHORUS the room changes into the central core (`src/stages/arena/core/`, `gamedata/stages/arena/core/core.csv`) and its [final form](../../bosses/chorus_final.md) is fought before the stage ends.

From left to right: the outside of the building with the zone's name, the bulkhead the gate drops out of, a back wall with four openings onto the backdrop between steel pillars, one at each end of a solid wall, or a single window across all of it, a roof with lamps, and a far wall, solid or with a sealed blast door (`door/arena_door.gd`). A boss that comes in by that door (`Boss.uses_door`, only [RELAY](../../bosses/relay.md) so far) has it rise into the wall and close again before the fight; one that is `asleep` in its file ([ARCLIGHT](../../bosses/arclight.md)) is already there as the gate shuts and wakes up after the warning; the others drop in. Nothing stands in front of the play plane.

## Data

`gamedata/stages/arena/stage_XX.csv`, one `key,value` file per stage. Colors come from the dressing zone the gate stands in.

| Key | What it sets |
| --- | --- |
| `view` | What the back wall opens with: four `windows` (glazed), four openings with `bars` (a grille), `flanks`, a grille at each end of a solid wall, or a `panorama`, one window from just over the floor to just under the roof (`src/stages/arena/view/`) |
| `wall` | Pattern of the walls, one of the dressing's back wall patterns |
| `height` | Roof over the floor, at least 5.4 so the raised gate hides in the wall |
| `decor` | What fills the room: a set of pieces of its own, or `none` |
| `far_wall` | What ends the room: the blast `door`, or nothing but the wall (`solid`) |
| `asleep_light` | Share of its light the room has until the boss asleep in it gives it current (`Boss.power`); 1 is all of it. The camera goes into that light as it nears the gate |

## Decor

Each room is being given its own, one boss at a time. A set is a folder of `src/stages/arena/decor/`, named in `ArenaDecor.KINDS`; everything in it stands behind the play plane, has no collision and keeps clear of the colors of the boss and of Hope.

| Set | Stage | What it holds |
| --- | --- | --- |
| `comms` | 01 | The control room of the main relay: a desk of three positions with its receiver, its round scope and the faders of the shelters; a rack and a tape recorder; the dish of the streets, larger and darker, and a mast through the roof; over the window, a cable tray, two horns and the board of the relay, with twelve shelters on the line and one that still answers |
| `power` | 02 | The control hall of the power station: the burst transformer, a row of switchgear under the board of the city's grid, with its twelve shelters, and the dock where ARCLIGHT was charged, its plugs torn out; three copper bars join them under the roof |

What moves in `comms` is built apart from the merged scenery (`src/stages/arena/decor/comms/motion/`): the screens and the scope run, the needles jump, the reels drag, the dish hunts for a signal, the chairs and loose cables sway, the horns crackle and the board calls the shelters one by one. Values: `gamedata/stages/arena/decor/comms.csv`.

The room is half wrecked by RELAY (`src/stages/arena/decor/comms/damage/`): panels torn out of the roof, hanging by an edge with the cables spilling out of the holes (`panel_sway`), live ends that spark about every `spark_seconds`, a lamp held by one end whose light fails, a stretch of the cable tray down, the board by one hanger, webs of steel cable, a cabinet run through, a chair thrown over and rubble under the holes. The holes fall on the panels the roof has painted.

In `power` nothing has current until ARCLIGHT wakes: the lamps only glimmer, the needles lie at zero and the board is dark. As its coils go off the lamps come on and the lines of the board light up one shelter after another, all but the one cut off for good. It is wrecked from end to end (`src/stages/arena/decor/power/damage/`): arcs jump about every `arc_seconds` across the bushings of the transformer, inside an open cubicle and between the ends of the bars that came down; live ends spark every `spark_seconds`; a cubicle and the transformer smoke, their soot on what is around them; a cubicle door swings (`door_angle`) and another lies on the floor among rubble and porcelain. Its sparks are warm, so none reads as an attack. Values: `gamedata/stages/arena/decor/power.csv`.

What any room can use is in `src/stages/arena/decor/shared/`: the base of what moves and runs on current (`motion/decor_motion.gd`), and the torn roof, the loose lamp, the burst plate and the rubble (`damage/`).

## Cracked window

The `panorama` glass carries a large, still crack in the middle: `size` is how far it reaches toward the ends of the window (1 is all the way), `width` how thick its lines are and `opacity` how solid they look. Code: `src/stages/arena/view/crack/`; values: `gamedata/stages/arena/view/crack.csv`.
