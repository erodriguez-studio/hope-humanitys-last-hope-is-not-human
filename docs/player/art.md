# Hope's art

Compare the [original concept](../../src/player/visual/reference/hope_concept.png) with the [Godot render](../../src/player/visual/reference/hope_armor.png). The articulated 3D model is built in `src/player/visual/`. Its helmet has a split brow, recessed visor and vented respirator. The cannon side carries the striped shoulder shell and torn belt cloth.

| Folder | What it holds |
| --- | --- |
| `model/` | Geometry per body region (head, torso, arms, legs, cloth) and `hope_palette.gd` |
| `rig/` | The joints the geometry hangs from |
| `animation/` | Poses and how they are played, see [Animation](animation.md) |

The look (stepped shading, ink outline, cool rim light and distance-faded armor wear) comes from `src/shared/rendering/`: `cel.gdshader`, `ink.gdshader`, `glow.gdshader` and `mesh_builder.gd`. It does not react to the stage lights. The extra life, which borrows her parts, and DESPAIR, which wears this whole visual repainted (its `palette`), give them the lit [finish](../enemies/shared/technical.md#finish) instead. Colors: `gamedata/player/visual/palette.csv`.

A real model replaces `hope_visual.gd` and must keep `animate(state, facing, delta)` for idle, run, air, dash and wall, plus what the weapon uses: `shoot`, `aim_direction`, `set_charge_glow` and the `muzzle`, `core`, `shoulder` and `elbow_point` nodes.

To review the model and its poses, render the sheets:

    /Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/tools/character_sheet.tscn -- <folder>
