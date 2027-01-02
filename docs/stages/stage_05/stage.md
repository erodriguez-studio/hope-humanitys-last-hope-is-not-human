# Stage 05: Android Factory

Part of [the campaign](../../story/campaign.md), Resistance phase. The route, its surroundings and its boss, [FOREMAN](../../bosses/foreman.md), are built, with the opening intro. Open `scenes/stages/stage_05/stage_05.tscn` and run the current scene.

## Objective

Interrupt the production of new androids to prevent additional units from becoming infected, limit the expansion of hostile forces, and give humanity time to reorganize.

## Music

The background music is `scenes/stages/stage_05/music.ogg`; its volume is in `gamedata/stages/music/stage_05.csv`.

## Layout

Run by `src/stages/blockout/` from the `stage_05.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint.

| Zone | Kind | X |
| --- | --- | --- |
| A. Scrap yard | Exterior | -6 to 59 |
| B. Assembly line | Interior | 59 to 139 |
| C. Chimney bridges | Exterior | 139 to 211 |
| D. Foundry | Interior | 211 to 289 |
| E. Pouring deck | Exterior | 289 to 375 |

At X 355 a gate shuts behind Hope, closing the arena. FOREMAN [fights](../../bosses/foreman.md) there.

## Enemies

Difficulty 7 of 10: 8 Workers, 7 Rippers, 4 Blasters, 3 Spinners, 1 Warden. Placed by `gamedata/stages/enemies/stage_05.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Over a wall | Required | 40, 212 |
| Under a wall | Required | 60 |
| Climb | Required | 303 |
| High walk | Optional | 108 |
| Low way | Optional | 260 |

The detours hold 1 health capsule and 1 extra life.

## Setting

Foundry district - 21:00. Hope comes out of the hatch marked HUB OUTPOST.

| Zone | Signs |
| --- | --- |
| Scrap Yard | Foundry works: units per day: 400 |
| Assembly Line | Line 4 active: no operator present |
| Chimney Bridges | Safety first: 0 days without incident |
| Foundry | Smelter 1480 c: output: new chassis |
| Pouring Deck | Pouring deck: molten metal below |
