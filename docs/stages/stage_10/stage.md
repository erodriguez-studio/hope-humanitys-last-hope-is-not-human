# Stage 10: Central Network

Part of [the final campaign](../../story/final_campaign.md). The route, its surroundings and its boss, [DESPAIR](../../bosses/despair.md), are built, with the opening intro. Open `scenes/stages/stage_10/stage_10.tscn` and run the current scene.

Hope descends into the installation's internal infrastructure, where a massive computational network maintains communication between infected androids.

The information and technology recovered during the previous missions may provide humanity with an opportunity to regain control of this network.

## Mission

Reach the central communication infrastructure and attempt to establish control over the infected android network.

## Environment

Underground server facilities, energy conduits, cooling systems, maintenance corridors, and advanced computational machinery.

## Layout

Run by `src/stages/blockout/` from the `stage_10.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint. The floors under the two drops of the shaft are the exception: four gaps of 3 to 3.5 units between islands, one of them raised, with a checkpoint after each drop.

| Zone | Kind | X |
| --- | --- | --- |
| A. Shaft descent | Exterior | -6 to 76 |
| B. Server galleries | Interior | 76 to 148 |
| C. Conduit bridge | Exterior | 148 to 228 |
| D. Cooling system | Interior | 228 to 300 |
| E. Energy plaza | Exterior | 300 to 386 |

At X 366 a gate shuts behind Hope, closing the arena. DESPAIR [fights](../../bosses/despair.md) there.

## Enemies

Difficulty 9 of 10: 9 Rippers, 7 Turrets, 6 Watchers, 4 Dynamos, 4 Spinners, 2 Wardens. Placed by `gamedata/stages/enemies/stage_10.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Over a wall | Required | 209 |
| Under a wall | Required | 77 |
| High walk | Optional | 116 |
| Low way | Optional | 149, 302 |

The detours hold 2 health capsules and 1 extra life.

## Setting

Below the installation - 22:00. Hope comes out of the hatch marked PERIMETER ACCESS.

| Zone | Signs |
| --- | --- |
| Descent Shaft | Network access: maintenance descent |
| Server Galleries | Nodes online: one voice - many units |
| Conduit Bridge | Traffic rising: the network noticed you |
| Cooling System | Coolant pressure: holding |
| Energy Plaza | Energy plaza: core line feeds from here |
