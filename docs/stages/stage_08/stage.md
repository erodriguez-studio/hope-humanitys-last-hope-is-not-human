# Stage 08: Research Center

Part of [the campaign](../../story/campaign.md), Restoration phase. The route, its surroundings and its boss, [CUSTODIAN](../../bosses/custodian.md), are built, with the opening intro. Open `scenes/stages/stage_08/stage_08.tscn` and run the current scene.

## Objective

Investigate Hope's resistance to the virus and determine whether his software can be replicated in other androids.

The ultimate objective is to find a way to protect uninfected androids and potentially restore those already infected.

## Layout

Run by `src/stages/blockout/` from the `stage_08.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint.

| Zone | Kind | X |
| --- | --- | --- |
| A. Overgrown garden | Exterior | -6 to 85 |
| B. Laboratories | Interior | 85 to 157 |
| C. Walkways | Exterior | 157 to 229 |
| D. Containment cells | Interior | 229 to 301 |
| E. Broken greenhouse | Exterior | 301 to 386 |

At X 366 a gate shuts behind Hope, closing the arena. CUSTODIAN [fights](../../bosses/custodian.md) there.

## Enemies

Difficulty 6 of 10: 10 Rippers, 7 Blasters, 2 Dynamos, 2 Turrets, 1 Warden. Placed by `gamedata/stages/enemies/stage_08.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Under a wall | Required | 278, 310 |
| Climb | Required | 86 |
| High walk | Optional | 60, 114 |

The detours hold 2 health capsules and 0 extra lives.

## Setting

Laboratory grounds - 16:30. Hope comes out of the hatch marked ARCHIVE SHELTER.

| Zone | Signs |
| --- | --- |
| Overgrown Garden | Research center: visitors report inside |
| Laboratories | Subject: hope: immunity unexplained |
| Sky Walkways | They were our friends: bring them back |
| Containment | Containment holding: units dormant |
| Broken Greenhouse | Greenhouse: something still grows |
