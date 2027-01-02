# SWITCHMAN

The boss of [Stage 04](../stages/stage_04/stage.md): a shunting locomotive stood up as a mecha, in deep red with cream bands, after `src/bosses/switchman/reference/switchman_concept.png`.

A cab for a head with a red sensor in front, the engine's nose for a chest with two headlights and a radiator grille, a buffer beam with hazard ends and a coupling hook, a ribbed plough, boxed shoulders, heavy arms ending in three finger claws, and tall shins with a drive wheel behind each over broad stepped feet. Worn painted metal and steel from `src/shared/rendering/plate.gdshader`, without outlines.

It is in the [model viewer](../menus/model_viewer.md) with Cross, Couple and Signal. Destroying it gives the Stability [chip](../player/upgrade_chips.md).

## Fight

It has `health` points (`gamedata/bosses/switchman/switchman.csv`) and follows the [common rhythm](bosses.md#fights). `size` scales its model and the box that hurts (1 is as modeled).

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Cross | Rushes to the end Hope is on, carrying along what it meets | Jump over it, off a wall if cornered |
| Couple | Only when Hope is within `couple_range`: grabs what is ahead and throws it | Back off or jump |
| Signal | Goes to the end across from Hope and sends `signal_count` wagons, each down the low or the high lane, marked for `signal_warn` | Jump the low ones, stay down under the high ones (`signal_high`) |

## Death

It derails and shakes, steam bursts out and it noses into the floor.

## Sounds

It has none of its own yet. Its blasts are the shared explosion.

## Values and files

`gamedata/bosses/switchman/switchman.csv`; its colors are the `switchman_*` rows of `gamedata/enemies/shared/palette.csv`, `stripe` being its cream bands, `glass` its cab windows and `energy` its headlights. Code in `src/bosses/switchman/`: `switchman_visual.gd`, with `model/`, `materials/` and `animation/`.
