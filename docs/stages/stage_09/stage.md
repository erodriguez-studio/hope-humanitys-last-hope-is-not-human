# Stage 09: Security Perimeter

Part of [the final campaign](../../story/final_campaign.md). The route, its surroundings and its boss, [PORTCULLIS](../../bosses/portcullis.md), are built, with the opening intro. Open `scenes/stages/stage_09/stage_09.tscn` and run the current scene.

Hope infiltrates the heavily fortified exterior of the central installation.

Unlike humans and combat mechs, Hope can bypass the automated security perimeter without triggering its alarms. However, the infected units stationed inside remain hostile toward him.

## Mission

Penetrate the installation and disable its external security systems, opening a potential access route for the human resistance.

## Environment

Fortified walls, industrial corridors, surveillance towers, security checkpoints, and automated defense installations.

## Layout

Run by `src/stages/blockout/` from the `stage_09.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint.

| Zone | Kind | X |
| --- | --- | --- |
| A. Outer wall | Exterior | -6 to 78 |
| B. Checkpoint | Interior | 78 to 158 |
| C. Watchtowers | Exterior | 158 to 230 |
| D. Gate corridor | Interior | 230 to 302 |
| E. Central courtyard | Exterior | 302 to 391 |

At X 371 a gate shuts behind Hope, closing the arena. PORTCULLIS [fights](../../bosses/portcullis.md) there.

## Enemies

Difficulty 8 of 10: 10 Turrets, 7 Blasters, 6 Watchers, 3 Spinners, 2 Wardens. Placed by `gamedata/stages/enemies/stage_09.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Over a wall | Required | 79, 281 |
| Climb | Required | 243 |
| High walk | Optional | 26, 115, 303 |
| Low way | Optional | 203 |

The detours hold 3 health capsules and 0 extra lives.

## Setting

Central installation - 18:30. Hope comes out of the hatch marked RESISTANCE CAMP.

| Zone | Signs |
| --- | --- |
| Outer Wall | Restricted zone: intruders will be stopped |
| Security Checkpoint | Android id accepted: alarms silent |
| Watchtowers | Turn back: mechs wake the walls |
| Gate Corridor | Gate control: inner defenses armed |
| Central Courtyard | We wait outside: open the way for us |
