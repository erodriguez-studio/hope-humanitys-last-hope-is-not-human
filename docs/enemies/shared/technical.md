# Enemy internals

Shared by every [enemy](../enemies.md).

Behavior is in `src/enemies/shared/behavior/` and each enemy's folder. Hope's shots damage them and their attacks and touch damage Hope. Stages place them in `gamedata/stages/enemies/`. A turret stands, at the back of the road, on a steel stand (`post_width` wide, `post_height` tall) or is fixed straight to a wall that puts its head at the height of Hope's shots, or is fixed flat against a ceiling, tilted with its slope (the `mount` column: `ground`, `wall` or `ceiling`; for `ceiling`, `y` is the roof height), and is scaled by `size`; a Watcher has to be shot from a jump.

To check combat:

    /Applications/Godot.app/Contents/MacOS/Godot --headless --path . res://tests/enemies/behavior.tscn

| Folder | What it holds |
| --- | --- |
| `src/enemies/shared/` | Common values (`EnemyDefinition`), materials (`EnemyPalette`) and, in `death/`, the smoke and explosion (`DeathEffect`) |
| `src/enemies/shared/model/` | Fittings used by several models (`EnemyParts`): pistons, vents, hazard stripes, claws, spikes and fins |
| `src/enemies/shared/model/android/` | The slim android frame of the Ripper and the Blaster: head, torso, arms and legs |
| `src/enemies/shared/audio/` | `EnemySound`, which plays one enemy's effects, and the shared blast |
| `src/enemies/shared/projectile/` | `EnemyShot`, a straight round with its tracer |
| `gamedata/enemies/shared/palette.csv` | Colors of every enemy; `<kind>_<id>` rows override one |

## Finish

Enemies, bosses, items and turret stands are lit and weathered with `src/shared/rendering/plate.gdshader`, with a black outline: grime, drips, chipped paint, scratches, key, fill and edge lights of their own (the stage's sun and lamps add to them, and the sun casts its shadows), plus bolts, seams and grilles modelled on the parts. `Finish` (`src/shared/rendering/finish/`) builds each material from a kind (`paint`, `frame`, `steel`, `plastic`, `rubber`, `organic`, `glass`) and a family (`enemy`, `boss`, `item`):

| File | What it sets |
| --- | --- |
| `gamedata/shared/rendering/finish/kinds.csv` | Per kind: `metal`, `rough` and how much of the family's `grime` and `chips` it takes |
| `gamedata/shared/rendering/finish/families.csv` | Per family: `grime`, `chips`, corrupted `veins`, plate `joint` spacing (0 is none), `detail` (scale of the wear), `rig` (strength of its own lights) and `edge` (rim light) |

The outline is Hope's, `Finish.OUTLINE` wide on every model; rubber and shade parts have none.

Veins and plate joints show only on shell parts (armor and trim), and only bosses have them. CHORUS, RELAY, ARCLIGHT, FOREMAN and SWITCHMAN set their own wear values in their `materials/`.

`burnt` and `ember` of the shader cover a material in soot, patch by patch, with its edge alight; both are 0 unless a death uses them, as [ARCLIGHT](../../bosses/arclight.md)'s does.

## Behavior and hits

A behavior can also decide that a hit does not interrupt it (it only blinks: every blow that does damage, the killing one included, turns the model white for a moment, `HitFlash`, as it does Hope), that its armor turns a shot level away (`deflects`) or that its hitbox changes shape. Projectiles are added under the enemy that fired them and move on their own.

Changing `facing` does not flip the model: `EnemyVisual.heading` follows it, swinging through the front with an ease in and out over `turn_time` (`gamedata/enemies/shared/turn.csv` for enemies, `gamedata/bosses/shared/visual/turn.csv` for bosses, which are heavier). Behavior, hazards and effects read `facing`, which changes at once; poses read `heading`. The turret and the Watcher's eye already track their target on their own.

Everything that aims at Hope, bosses included, aims at her upper chest, `aim_height` above her feet (`gamedata/enemies/shared/aim.csv`), through `Enemy._hope_chest()`. `_to_target()` ends at her waist and is only for distances and sides.

Each enemy has one `key,value` CSV. Every one has `health`, `contact_damage`, `detection_range`, `hurt_time`, `death_time` (how long it takes to go down) and `smoke_time` (how long the smoke lingers before it is removed). Distances are world units, times are seconds, and damage and health use the same scale as Hope's shots (a normal shot does 1).

An enemy that explodes (Watcher, Turret, Mortar, Warden, Dynamo, Spinner) also plays the shared blast, `src/enemies/shared/audio/explosion.wav` (generated on ElevenLabs; volume in `gamedata/enemies/shared/audio.csv`).

Their volumes follow Hope's: what a sound is heard at is its file (-20 LUFS) plus `volume_db`. Hope's shot, dash and steps play near -31; enemy attacks and warnings are set to -30, their deaths to -28 and their movement to between -32 and -36.

A damaged enemy crackles with thin electric arcs (`DamageSigns`, in `src/shared/damage/`; Hope shows the same) from 50 % of its health; from 25 % the arcs are more frequent and smoke (`SmokePlume`) rises from its body, sized to it (`gamedata/shared/damage/damage_smoke.csv`).
