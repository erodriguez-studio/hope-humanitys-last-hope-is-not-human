# STOCKPILE

The boss of [Stage 03](../stages/stage_03/stage.md): a corrupted forklift stood up as a heavy mecha, with fork tines on its arms and a load on its back.

It is in the [model viewer](../menus/model_viewer.md) with Throw, Ram and Fork. Destroying it gives the Life [chip](../player/upgrade_chips.md).

## Fight

It has `health` points (`gamedata/bosses/stockpile/stockpile.csv`) and follows the [common rhythm](bosses.md#fights). `size` scales its model and the box that hurts (1 is as modeled).

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Throw | Lobs `throw_count` crates around Hope, each landing marked. A crate stays where it lands (`crate_max` at most): solid, to stand on, or to shoot apart (`crate_health`) | Move out of the marks, then use or clear the crates |
| Ram | Rushes across the room, breaking the crates in its way | Jump over it |
| Fork | Only when Hope is within `fork_range`: marks the floor ahead and lifts | Step back or jump |

## Death

The load spills off its back and it keels over.

## Sounds

It has none of its own yet. Its blasts are the shared explosion.

## Values and files

`gamedata/bosses/stockpile/stockpile.csv`; its colors are the `stockpile_*` rows of `gamedata/enemies/shared/palette.csv`. Code in `src/bosses/stockpile/`: `stockpile.gd` is the fight, `cargo/` the crate it leaves, and `stockpile_visual.gd` with `model/` and `animation/` its looks.
