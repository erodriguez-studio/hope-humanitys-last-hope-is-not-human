# Blaster

The ranged android built on the [Ripper](ripper.md)'s frame, in bone white armor: broad faceted pauldrons, three bars of light on its chest, a hexagon of light on each thigh and, for a left forearm, a heavy plasma cannon. The plates that case the cannon lift as the fuchsia orb charges, baring its chamber. It stands upright.

It holds its distance and backs away when Hope closes in. It fires level, straight ahead from the mouth of its cannon, without aiming up or down; it stops turning after Hope before the shot leaves, and the shot can be jumped. A hit interrupts its charge.

Its steps, the rising charge, the shot and breaking apart are heard (`src/enemies/blaster/audio/`, generated on ElevenLabs; volumes in `gamedata/enemies/blaster/audio.csv`).

Model: `src/enemies/blaster/`. Values: `gamedata/enemies/blaster/blaster.csv`.

| Value | Meaning |
| --- | --- |
| `move_speed` | Walking speed |
| `keep_distance` | It backs away when Hope is closer than this |
| `aim_windup`, `attack_recover` | Charge before the shot and recovery after it |
| `shot_speed`, `shot_damage`, `shot_radius` | Its projectile |
| `attack_cooldown` | Pause between shots |
