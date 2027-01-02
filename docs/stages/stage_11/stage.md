# Stage 11: Main Core

Part of [the final campaign](../../story/final_campaign.md). The route, its surroundings and its boss, [CHORUS](../../bosses/chorus.md), are built, with the opening intro. Open `scenes/stages/stage_11/stage_11.tscn` and run the current scene.

Hope reaches the deepest section of the installation, where the entity responsible for managing the infected android network resides.

The discoveries made throughout the campaign lead to a final confrontation that will determine the future of humanity and the androids.

## Mission

Confront the central entity, neutralize the immediate threat, and determine whether the infected androids can be recovered.

## Environment

An isolated, monumental technological chamber containing the installation's central processing core.

## Layout

Run by `src/stages/blockout/` from the `stage_11.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint.

The core painted in the backdrop is alive: it beats, sends out rings and arcs, and motes rise from the depths (`src/stages/backgrounds/energy/`). `gamedata/stages/energy/stage_11.csv` sets the color, strength, speed and where the core is in the image.

| Zone | Kind | X |
| --- | --- | --- |
| A. Abyss gallery | Exterior | -6 to 74 |
| B. Antechamber | Interior | 74 to 146 |
| C. Core rings | Exterior | 146 to 218 |
| D. Final ascent | Interior | 218 to 290 |
| E. Core chamber | Exterior | 290 to 379 |

At X 359 a gate shuts behind Hope, closing the arena. CHORUS [fights](../../bosses/chorus.md) there, and once its head is destroyed the room becomes the core where its [final form](../../bosses/chorus_final.md) is fought.

## Enemies

Difficulty 10 of 10: 5 Rippers, 5 Turrets, 5 Blasters, 5 Watchers, 5 Workers, 4 Spinners, 3 Wardens, 2 Mortars, 2 Dynamos. Placed by `gamedata/stages/enemies/stage_11.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Under a wall | Required | 263 |
| High walk | Optional | 12, 114 |
| Low way | Optional | 75, 291 |

The detours hold 2 health capsules and 1 extra life.

## Setting

Deepest level - 00:00. Hope comes out of the hatch marked NETWORK LIFT.

| Zone | Signs |
| --- | --- |
| Abyss Gallery | Main core: no human has seen this |
| Antechamber | Unit recognized: why are you different |
| Core Rings | Network origin: record not found |
| Final Ascent | Can they come back: query unresolved |
| Core Chamber | Core active: end of the line |
