# Turret supports

`TurretSupport.stand` places a separate scenery object under each ground turret. Wall and ceiling mounts skip it: their base plate sits straight on the surface. The stand stays after the gun is destroyed. It has no collision and its deck meets the underside of the turret at the configured post height.

The splayed frame has a ribbed foot plate, an exposed piston, a striped guard, a junction box and a bolted upper deck. The mesh is shared across placements. Its frame, armor, steel, rubber and warning colors are six-digit hex values in `gamedata/stages/enemies/turret_support/finish.csv`. Wear and metallic response are those of the shared [finish](../../../enemies/shared/technical.md#finish), `enemy` family. The turret's own materials remain independent.

The existing `post_width` and `post_height` in `gamedata/enemies/turret/turret.csv` set the dimensions. Scenery follows the existing depth offset of the visible turret. The hitbox stays on the play plane.

## Checks

Run the test headlessly to verify support placement, height and collision. Pass an existing output folder to the graphical run for a detail view and a screenshot of every turret in Stage 00.

```sh
godot=/Applications/Godot.app/Contents/MacOS/Godot
test_scene=res://tests/stages/enemies/turret_support/stand.tscn
"$godot" --headless --path . "$test_scene"
"$godot" --audio-driver Dummy --fixed-fps 30 --path . "$test_scene" -- "$HOME/Pictures"
```
