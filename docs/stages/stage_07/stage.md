# Stage 07: Data Center

Part of [the campaign](../../story/campaign.md), Restoration phase. The route, its surroundings and its boss, [ARCHIVIST](../../bosses/archivist.md), are built, with the opening intro. Open `scenes/stages/stage_07/stage_07.tscn` and run the current scene.

## Objective

Recover and preserve the historical, scientific, technological, and cultural records of human civilization.

Humanity must protect its accumulated knowledge before it is permanently lost.

## Music

The background music is `scenes/stages/stage_07/music.ogg`; its volume is in `gamedata/stages/music/stage_07.csv`.

## Layout

Run by `src/stages/blockout/` from the `stage_07.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint.

| Zone | Kind | X |
| --- | --- | --- |
| A. Fenced access | Exterior | -6 to 72 |
| B. Server corridors | Interior | 72 to 142 |
| C. Cooling rooftop | Exterior | 142 to 214 |
| D. Deep archive | Interior | 214 to 284 |
| E. Antenna field | Exterior | 284 to 366 |

The deep archive is reached by two drops of 16, three ledges each, down to the antenna field at height -29.

At X 346 a gate shuts behind Hope, closing the arena. ARCHIVIST [fights](../../bosses/archivist.md) there.

## Enemies

Difficulty 5 of 10: 9 Turrets, 6 Watchers, 3 Dynamos, 3 Spinners. Placed by `gamedata/stages/enemies/stage_07.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Over a wall | Required | 16, 193 |
| High walk | Optional | 85, 288 |
| Low way | Optional | 143 |

The detours hold 2 health capsules and 0 extra lives.

## Setting

Sealed vault - 13:00. Hope comes out of the hatch marked MECH CAMP.

| Zone | Signs |
| --- | --- |
| Fenced Access | Civil archive: sealed by emergency order |
| Server Corridors | Backup 62 percent: decay in progress |
| Cooling Rooftop | Remember us: music. maps. names. |
| Deep Archive | Deep archive: human records intact |
| Uplink Field | Uplink field: copies for every shelter |
