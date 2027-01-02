# PORTCULLIS

The boss of [Stage 09](../stages/stage_09/stage.md): the perimeter's fortress mech, half again as tall as Hope, in blue grey and olive military plate with dark red slashes.

![Concept](../../src/bosses/portcullis/reference/portcullis_concept.png)

A small crested head with a red visor, a barred steel gate over the orange cannon in its chest, ribbed hoses down to the pelvis, a six missile battery over each two slab shoulder, thick three fingered hands, stepped feet, and two boosters and two red tipped wings on its back.

It is in the [model viewer](../menus/model_viewer.md) with Missiles, Stomp and Cannon. It gives no chip.

## Fight

It has `health` points (`gamedata/bosses/portcullis/portcullis.csv`) and follows the [common rhythm](bosses.md#fights). `size` scales its model and the box that hurts (1 is as modeled). Its armor turns the basic shot away: only charged ones (`break_level`) hurt it.

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Missiles | Rains `missile_count` missiles on marked spots around Hope | Stand between the marks and keep charging |
| Stomp | Goes to the end across from Hope and sends a wave along the floor; within `stomp_reach` the stomp itself hurts a grounded Hope | Jump |
| Cannon | From that end, the chest cannon draws a wide diagonal whose foot runs the floor back toward it | Jump over its foot |

## Death

Blasts climb it from the feet up, it drops to its knees and falls before it blows apart.

## Sounds

It has none of its own yet. Its blasts are the shared explosion.

## Values and files

`gamedata/bosses/portcullis/portcullis.csv`; its colors are the `portcullis_*` rows of `gamedata/enemies/shared/palette.csv`. Code in `src/bosses/portcullis/`: `portcullis_visual.gd`, with `model/` and `animation/`.
