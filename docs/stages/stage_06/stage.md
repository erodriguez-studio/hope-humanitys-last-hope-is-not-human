# Stage 06: Military Base

Part of [the campaign](../../story/campaign.md), Resistance phase. The route, its surroundings and its boss, [BULWARK](../../bosses/bulwark.md), are built, with the opening intro. Open `scenes/stages/stage_06/stage_06.tscn` and run the current scene.

## Objective

Recover the combat mechs stored within a former military installation.

These human-piloted machines will allow the resistance to defend its territories, protect survivors, and actively participate in reclaiming the surface.

## Music

The background music is `scenes/stages/stage_06/music.ogg`; its volume is in `gamedata/stages/music/stage_06.csv`.

## Layout

Run by `src/stages/blockout/` from the `stage_06.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint.

| Zone | Kind | X |
| --- | --- | --- |
| A. Trenches | Exterior | -6 to 85 |
| B. Barracks and armory | Interior | 85 to 157 |
| C. Runway | Exterior | 157 to 229 |
| D. Mech hangar | Interior | 229 to 301 |
| E. Radome esplanade | Exterior | 301 to 378 |

At X 358 a gate shuts behind Hope, closing the arena, where BULWARK is fought.

## Enemies

Difficulty 7 of 10: 10 Turrets, 9 Blasters, 3 Mortars, 1 Warden. Placed by `gamedata/stages/enemies/stage_06.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Over a wall | Required | 86 |
| Under a wall | Required | 66, 306 |
| Climb | Required | 162 |
| High walk | Optional | 124 |
| Low way | Optional | 202, 265 |

The detours hold 2 health capsules and 1 extra life.

## Setting

Old airfield - 05:30. Hope comes out of the hatch marked SCOUT BUNKER.

| Zone | Signs |
| --- | --- |
| Trench Line | Fort perimeter: authorized personnel only |
| Barracks and Armory | Armory sealed: pilot keys required |
| Runway | For those who stayed: 3rd mechanized |
| Mech Hangar | 6 mechs dormant: awaiting human pilots |
| Radome Esplanade | Radome: long range watch |
