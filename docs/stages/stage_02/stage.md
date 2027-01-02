# Stage 02: Power Station

Part of [the campaign](../../story/campaign.md), Survival phase. The route, its surroundings and its boss, [ARCLIGHT](../../bosses/arclight.md), are built, with the opening intro. Open `scenes/stages/stage_02/stage_02.tscn` and run the current scene.

## Objective

Restore the electrical supply, prevent unexpected power outages, and ensure the continued operation of human shelters and essential infrastructure.

## Music

The background music is `scenes/stages/stage_02/music.ogg`; its volume is in `gamedata/stages/music/stage_02.csv`.

## Layout

Run by `src/stages/blockout/` from the `stage_02.csv` files in `gamedata/stages/` (`blocks`, `scenery` with its pits and gate, `floor`, `checkpoints`, `backgrounds`, [`routes`](../routes/routes.md) and [`dressing`](../dressing/dressing.md)). A few pits, 3 units wide, return Hope to the last checkpoint.

| Zone | Kind | X |
| --- | --- | --- |
| A. Power line road | Exterior | -6 to 80 |
| B. Turbine hall | Interior | 80 to 148 |
| C. Transformer yard | Exterior | 148 to 214 |
| D. Reactor room | Interior | 214 to 282 |
| E. Cooling towers | Exterior | 282 to 353 |

At X 333 a gate shuts behind Hope, closing the arena: the wrecked [control hall](../arena/arena.md#decor) of the station, in the dark, with no way out at its far end. ARCLIGHT waits in it unplugged, gives it its current back and [fights](../../bosses/arclight.md) there.

## Enemies

Difficulty 4 of 10: 9 Workers, 6 Turrets, 3 Dynamos, 2 Spinners. Placed by `gamedata/stages/enemies/stage_02.csv`; see [encounters](../enemies/encounters.md#difficulty-by-stage).

## Routes

| Way | Taken | At X |
| --- | --- | --- |
| Over a wall | Required | 105, 286 |
| Climb | Required | 24 |
| High walk | Optional | 255 |
| Low way | Optional | 191 |

The detours hold 1 health capsule and 1 extra life.

## Setting

Northern grid - 06:30. Hope comes out of the hatch marked SHELTER 07.

| Zone | Signs |
| --- | --- |
| Power Line Road | Power station: high voltage - keep out |
| Turbine Hall | Grid at 11 percent: shelters on backup |
| Transformer Yard | Night crew: we held as long as we could |
| Reactor Room | Reactor idle: manual restart required |
| Cooling Towers | Cooling towers: danger - steam lines |

## Weather

Rain falls outdoors and fades out inside and in the galleries (`src/stages/weather/rain/`, values in `gamedata/stages/weather/stage_02.csv`).
