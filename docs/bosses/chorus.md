# CHORUS

The boss of [Stage 11](../stages/stage_11/stage.md): a giant, corrupted copy of H.O.P.E's head, set into the floor and clamped there, wired from behind to a power source. A gem on its brow radiates corrupted energy. It never moves from there.

It keeps H.O.P.E's sand crest and brow, its slanted eye, respirator and mouth guard. One side is torn open over a red optic, gears, pistons and loose wires; one filter has been wrenched off and its hose lies on the deck. Round it are the broken floor, rubble and glowing cracks, and a great grille stands behind.

It is in the [model viewer](../menus/model_viewer.md) with its idle, its eight casts and its death. It gives no chip.

## Fight

It has `health` points (`gamedata/bosses/chorus/chorus.csv`). It rises out of the floor (`rise_from`), stands `set_back` behind the play plane stands turned toward Hope (`turn`, in radians) and never moves: it waits `attack_cooldown` and casts a hologram, never the same one three times running. A hologram hurts (`hologram_damage`) only where it is.

Destroying it changes the room: after a white flash the arena gives way to the central core (`src/stages/arena/core/`, `gamedata/stages/arena/core/core.csv`), where its [final form](chorus_final.md) is fought.

## Holograms

It attacks by casting holograms of the eight stage bosses, one at a time. The gem takes the hologram's color, throws a beam that draws it ahead of CHORUS, and the hologram crosses the room its own way, with a mark on the floor under it. The color is the one of the [chip](../player/upgrade_chips.md) that boss gives.

| Hologram | Movement | Chip color | How to answer it |
| --- | --- | --- | --- |
| Switchman | Rushes forward | Stability, orange | Jump it |
| Relay | Leaps twice | Phase, light blue | Pass under a leap, or jump it as it lands |
| Archivist | Dives diagonally | Hyperbeam, pink | Leave the spot it dives at, where Hope stood |
| Arclight | Zigzags | Recharge, yellow | Pass under it while it is up |
| Foreman | Drops from above | Damage, red | Leave the marked spot |
| Custodian | Rises out of the floor | Sentinel, purple | Leave the marked spot |
| Stockpile | Goes and comes back | Life, green | Jump it both ways |
| Bulwark | Advances slowly, like a wall | Defense, blue | Jump over it |

## Death

The power runs away from it, the gem flares and cooks off, and one very strong explosion throws the whole machine apart.

## Sounds

It has none of its own yet. Its blasts are the shared explosion.

## Values and files

`gamedata/bosses/chorus/chorus.csv`; `holograms.csv` there lists the holograms: boss, chip, path, size in the viewer (`size`) and in the fight (`fight_size`), and the box that hurts (`hurt_width`, `hurt_height`, `hurt_foot`). Its colors are the `chorus_*` rows of `gamedata/enemies/shared/palette.csv`.

Code in `src/bosses/chorus/`: `chorus_visual.gd`, with `model/`, `materials/`, `animation/` and `effects/` (the holograms).

CHORUS has a black outline and, unlike the other models, no lights of its own in its material: `src/shared/rendering/plate.gdshader` there takes only lamps, with grime, chipped paint, plate joints and corrupted veins, and `model/chorus_lamps.gd` gives it its own, one of them casting shadows. A stage's sun does not change how it looks.
