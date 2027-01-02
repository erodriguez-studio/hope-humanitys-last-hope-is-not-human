# ARCHIVIST

The boss of [Stage 07](../stages/stage_07/stage.md): a floating black sphere computer, glossy and full of information.

Rows of purple data run round its shell, a reticle rings its red eye and four see-through purple hologram windows hang around it with text, a bar chart and a scan. To attack it parts its two domes and shows a spindle of spinning memory discs; its data and windows turn red. Its false copies are red holograms of the closed sphere, the same light as the ones [CHORUS](chorus.md) casts: they turn as it does but never open, and its windows go away while they are out.

It is in the [model viewer](../menus/model_viewer.md) with Copies, Sweep and Teleport. Destroying it gives the Hyperbeam [chip](../player/upgrade_chips.md).

## Fight

It has `health` points (`gamedata/bosses/archivist/archivist.csv`) and follows the [common rhythm](bosses.md#fights). `size` scales its model, its hover height and the box that hurts (1 is as modeled).

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Copies | Splits into three spots; only the real one opens, and fires `copies_shots` aimed rounds | Shoot the one that opened and dodge its rounds |
| Sweep | From the end across from Hope, a diagonal of light whose foot runs the floor back toward it | Jump over its foot |
| Teleport | Comes back over Hope and sheds `burst_shots` rounds below it | Move away and jump between the rounds |

## Death

Its data crashes and flickers, the domes burst apart, the windows are drawn in and it folds into a point of light that explodes.

## Sounds

It has none of its own yet. Its blasts are the shared explosion.

## Values and files

`gamedata/bosses/archivist/archivist.csv`; its colors are the `archivist_*` rows of `gamedata/enemies/shared/palette.csv`, `energy` being the color of its data and lights and `hologram` that of its windows, whose opacity is `hologram_opacity`. Code in `src/bosses/archivist/`: `archivist_visual.gd`, with `model/`, `materials/` (the data shaders) and `animation/`.
