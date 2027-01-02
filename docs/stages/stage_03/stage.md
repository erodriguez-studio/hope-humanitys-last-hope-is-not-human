# Stage 03: Supply Center

Part of [the campaign](../../story/campaign.md), Survival phase. The route, its surroundings and its boss, [STOCKPILE](../../bosses/stockpile.md), are built, with the opening intro. Open `scenes/stages/stage_03/stage_03.tscn` and run the current scene.

## Objective

Recover the supply distribution system to provide survivors with reliable access to food, drinking water, and medical supplies.

## Music

The background music is `scenes/stages/stage_03/music.ogg`; its volume is in `gamedata/stages/music/stage_03.csv`.

## Layout

Run by `src/stages/blockout/` from the `stage_03.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint.

| Zone | Kind | X |
| --- | --- | --- |
| A. Truck dock | Exterior | -6 to 76 |
| B. Tall shelves | Interior | 76 to 148 |
| C. Grain silos | Exterior | 148 to 220 |
| D. Cold store | Interior | 220 to 293 |
| E. Loading yard | Exterior | 293 to 392 |

At X 372 a gate shuts behind Hope, closing the arena. STOCKPILE [fights](../../bosses/stockpile.md) there.

## Enemies

Difficulty 3 of 10: 9 Workers, 5 Rippers, 3 Blasters, 2 Turrets. Placed by `gamedata/stages/enemies/stage_03.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Under a wall | Required | 221 |
| Climb | Required | 8 |
| High walk | Optional | 38, 187, 294 |
| Low way | Optional | 119, 249 |

The detours hold 4 health capsules and 0 extra lives.

## Setting

Grain depot - 11:00. Hope comes out of the hatch marked SHELTER 12.

| Zone | Signs |
| --- | --- |
| Truck Dock | Supply center: all trucks stop here |
| Main Warehouse | Stock 38 percent: distribution halted |
| Grain Silos | Clean water: silo 3 - bring bottles |
| Cold Store | - |
| Loading Yard | Loading yard: convoys leave at dawn |
