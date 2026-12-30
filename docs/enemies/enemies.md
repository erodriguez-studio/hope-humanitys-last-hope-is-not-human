# Enemies

Corrupted machines, reusable in any stage. Each one has its own folder in `src/enemies/`, `gamedata/enemies/` and here. They share a metallic look, red details and a single red eye, against Hope's sand and blue lights. The Worker is metallic brown, the Watcher metallic purple and the Turret steel blue.

| Enemy | Role |
| --- | --- |
| [Worker](worker.md) | Melee android |
| [Watcher](watcher.md) | Flying shooter |
| [Turret](turret.md) | Stationary shooter on any surface |
| [LANDCRUSHER](landcrusher.md) | Boss of Stage 00 |

Behavior is in `src/enemies/shared/behavior/` and each enemy's folder. Hope's shots damage them and their attacks and touch damage Hope. Stages place them in `gamedata/stages/enemies/`. A turret stands, at the back of the road, on a steel stand (`post_width` wide, `post_height` tall) or is fixed straight to a wall that puts its head at the height of Hope's shots, or is fixed flat against a ceiling, tilted with its slope (the `mount` column: `ground`, `wall` or `ceiling`; for `ceiling`, `y` is the roof height), and is scaled by `size`; a Watcher has to be shot from a jump.

To check combat:

    /Applications/Godot.app/Contents/MacOS/Godot --headless --path . res://tests/enemies/behavior.tscn

| Folder | What it holds |
| --- | --- |
| `src/enemies/shared/` | Common values (`EnemyDefinition`), materials (`EnemyPalette`) and, in `death/`, the smoke and explosion (`DeathEffect`) |
| `gamedata/enemies/shared/palette.csv` | Colors of every enemy; `<kind>_<id>` rows override one |

Each enemy has one `key,value` CSV. Every one has `health`, `contact_damage`, `detection_range`, `hurt_time`, `death_time` (how long it takes to go down) and `smoke_time` (how long the smoke lingers before it is removed). Distances are world units, times are seconds, and damage and health use the same scale as Hope's shots (a normal shot does 1).

An enemy that explodes (Watcher, Turret) also plays the shared blast, `src/enemies/shared/audio/explosion.wav` (generated on ElevenLabs; volume in `gamedata/enemies/shared/audio.csv`).

Their volumes follow Hope's: what a sound is heard at is its file (-20 LUFS) plus `volume_db`. Hope's shot, dash and steps play near -31; enemy attacks and warnings are set to -30, their deaths to -28 and their movement to between -32 and -36.

A damaged enemy crackles with thin electric arcs (`DamageSigns`, in `src/shared/damage/`; Hope shows the same) from 50 % of its health; from 25 % the arcs are more frequent and smoke (`SmokePlume`) rises from its body, sized to it (`gamedata/shared/damage/damage_smoke.csv`).

## Animation

Every enemy is an `EnemyVisual` with the states IDLE, MOVE, ATTACK, HURT and DEATH. Behavior code calls `play(state)`, then `advance(delta)` every frame, sets `facing` and `aim`, and applies damage on the `struck` signal. Each folder has `model/`, `animation/` and its visual.

To watch them move:

    /Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/enemies/preview.tscn

To check the values and review the models:

    /Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/enemies/sheet.tscn -- <folder>

The eye uses `src/enemies/shared/lens.gdshader`. It follows the attack and damage brightness set by the animator. Fine reflections fade at gameplay distance.

![Hope next to the enemies](../../src/enemies/shared/reference/lineup_detail.png)

[Original lineup](../../src/enemies/shared/reference/lineup.png)
