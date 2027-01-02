# Stage 01: Communication Tower

Part of [the campaign](../../story/campaign.md), Survival phase. The route, its surroundings and its boss, [RELAY](../../bosses/relay.md), are built, with the opening intro. Open `scenes/stages/stage_01/stage_01.tscn` and run the current scene.

## Objective

Recover the communication infrastructure to prevent radio signal interception, locate additional survivors, reconnect isolated shelters, and coordinate rescue operations.

## Music

The background music is `scenes/stages/stage_01/music.ogg`; its volume is in `gamedata/stages/music/stage_01.csv`.

## Layout

Run by `src/stages/blockout/` from the `stage_01.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint. The three exteriors use separate 1914 × 822 paintings of the same tower at 17:30. The interiors cover the transitions. Each painting pans horizontally at the standard background scale.

| Exterior | View |
| --- | --- |
| A | [Distant relay](../../../scenes/stages/stage_01/backgrounds/relay.png) above the ruined skyline |
| C | [Near street](../../../scenes/stages/stage_01/backgrounds/relay_near.png) across from the switching building and dishes |
| E | [Antenna base](../../../scenes/stages/stage_01/backgrounds/relay_close.png) looking between the steel supports over the city |

| Zone | Kind | X |
| --- | --- | --- |
| A. Antenna street | Exterior | -6 to 77 |
| B. Communications building | Interior | 77 to 157 |
| C. Near street | Exterior | 157 to 229 |
| D. Tower | Interior | 229 to 301 |
| E. Antenna base | Exterior | 301 to 386 |

The tower is climbed by four platforms, 2.2 apart, up to the antenna base at height 11.

At X 366 a gate shuts behind Hope, closing the arena: the relay's [control room](../arena/arena.md#decor), with one window across its back onto the tower and the city. RELAY [fights](../../bosses/relay.md) there.

## Enemies

Difficulty 3 of 10: 10 Workers, 6 Blasters, 3 Watchers. Placed by `gamedata/stages/enemies/stage_01.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Over a wall | Required | 133, 282 |
| High walk | Optional | 52, 81, 319 |
| Low way | Optional | 180 |

The detours hold 3 health capsules and 1 extra life.

## Setting

Antenna district - 17:30. Hope comes out of the hatch marked COMM STATION.

| Zone | Signs |
| --- | --- |
| Antenna Street | Relay district: tower access ahead |
| Relay Building | Uplink lost: no carrier for 212 days |
| Near Street | Listen at dusk: 104.7 if you can hear us |
| Relay Tower | Signal intercepted: source: unknown |
| Antenna Base | Main relay: reconnect the shelters |
