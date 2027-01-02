# FOREMAN

The boss of [Stage 05](../stages/stage_05/stage.md): an assembly mecha in slate armour with yellow hazard bands, after `src/bosses/foreman/reference/foreman_concept.png`.

An assembly bay open in its chest, with its lamps, hanging tool and clamping table; a cabin on top with a red sensor; a press for its right arm and a laser welder for the left; two yellow cranes with grippers spread out from its back; and heavy legs on stepped feet. Worn painted metal and steel from `src/shared/rendering/plate.gdshader`, without outlines.

It is in the [model viewer](../menus/model_viewer.md) with Press, Weld and Drop. Destroying it gives the Damage [chip](../player/upgrade_chips.md).

## Fight

It has `health` points (`gamedata/bosses/foreman/foreman.csv`) and follows the [common rhythm](bosses.md#fights). `size` scales its model and the box that hurts (1 is as modeled).

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Press | Drops `press_count` press blocks, each on the spot Hope stands on, marked; with Hope within `slam_range` its arm slams there too | Keep moving, away from it |
| Weld | From the end across from Hope, a seam of sparks erupts piece by piece (`weld_step` apart) to the other wall | Jump over it as it reaches Hope |
| Drop | From that end too, a flash and then `robot_count` small robots, one after another, that run the floor fast (`robot_speed`) and burst on Hope or where their run ends | Jump each one, or shoot it (`robot_health`) |

## Death

Its joints blow one by one, its arms and cranes hang and its knees give way.

## Sounds

It has none of its own yet. Its blasts are the shared explosion.

## Values and files

`gamedata/bosses/foreman/foreman.csv`; its colors are the `foreman_*` rows of `gamedata/enemies/shared/palette.csv`. Code in `src/bosses/foreman/`: `foreman_visual.gd`, with `model/`, `materials/` and `animation/`.
