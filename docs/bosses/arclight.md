# ARCLIGHT

The boss of [Stage 02](../stages/stage_02/stage.md): a slim maintenance mecha in blue and grey with yellow hazard marks, after `src/bosses/arclight/reference/arclight_concept.png`.

A visored head; a chest with vented breasts and a lit cyan core in a bolted ring; ribbed yellow cables down to the hips; two Tesla coils in ceramic rings on its back, crackling under their steel caps; boxed forearms with three fingered hands that arc between their lit tips; and long legs on broad feet. Worn painted metal and steel from `src/shared/rendering/plate.gdshader`, without outlines.

It is in the [model viewer](../menus/model_viewer.md) with Floor, Arc and Charge. Destroying it gives the Recharge [chip](../player/upgrade_chips.md).

## Fight

It has `health` points (`gamedata/bosses/arclight/arclight.csv`) and follows the [common rhythm](bosses.md#fights). `size` scales its model and the box that hurts (1 is as modeled).

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Floor | Charges the floor in every other one of `floor_sections` strips, `floor_waves` times, swapping strips each wave; each is marked for `floor_warn` | Stand on an unmarked strip and step across between waves |
| Arc | From the end across from Hope, `arc_count` arcs of lightning span the room, low (`arc_low`) and high (`arc_high`) in turn | Jump the low one, stay down under the high one |
| Charge | Rushes to the end Hope is on | Jump over it |

## Death

It overloads and shakes, its coils burst one after the other and its knees give way.

## Sounds

It has none of its own yet. Its blasts are the shared explosion.

## Values and files

`gamedata/bosses/arclight/arclight.csv`; its colors are the `arclight_*` rows of `gamedata/enemies/shared/palette.csv`, `energy` being its core and lightning and `ceramic` its coil rings. Code in `src/bosses/arclight/`: `arclight_visual.gd`, with `model/`, `materials/` and `animation/`.
