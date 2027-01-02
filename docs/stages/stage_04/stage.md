# Stage 04: Transportation Hub

Part of [the campaign](../../story/campaign.md), Resistance phase. The route, its surroundings and its boss, [SWITCHMAN](../../bosses/switchman.md), are built, with the opening intro. Open `scenes/stages/stage_04/stage_04.tscn` and run the current scene.

## Objective

Restore transportation routes between recovered territories, allowing survivors to travel safely, coordinate evacuations, and distribute essential resources.

## Music

The background music is `scenes/stages/stage_04/music.ogg`; its volume is in `gamedata/stages/music/stage_04.csv`.

## Layout

Run by `src/stages/blockout/` from the `stage_04.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint.

| Zone | Kind | X |
| --- | --- | --- |
| A. Stranded avenue | Exterior | -6 to 67 |
| B. Train station | Interior | 67 to 139 |
| C. Train roofs | Exterior | 139 to 211 |
| D. Service tunnel | Interior | 211 to 283 |
| E. Broken viaduct | Exterior | 283 to 369 |

At X 349 a gate shuts behind Hope, closing the arena. SWITCHMAN [fights](../../bosses/switchman.md) there.

## Enemies

Difficulty 4 of 10: 7 Rippers, 5 Workers, 4 Watchers, 2 Mortars, 2 Spinners. Placed by `gamedata/stages/enemies/stage_04.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Over a wall | Required | 183 |
| Under a wall | Required | 148, 239 |
| High walk | Optional | 24, 287 |
| Low way | Optional | 112 |

The detours hold 3 health capsules and 0 extra lives.

## Setting

Severed viaduct - 15:00. Hope comes out of the hatch marked SUPPLY POST.

| Zone | Signs |
| --- | --- |
| Stranded Avenue | Central hub: all lines suspended |
| Central Station | Departures: every service cancelled |
| Train Roofs | Evacuation route: follow the amber lamps |
| Service Tunnel | Service tunnel: maintenance staff only |
| Broken Viaduct | Bridge out: no through traffic |

## Weather

Rain falls outdoors and fades out inside and in the galleries (`gamedata/stages/weather/stage_04.csv`).
