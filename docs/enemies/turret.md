# Turret

A stationary defense system firing bursts of three, for floors, ceilings, walls and slopes.

A base plate, one arm and a swivelling head with its barrel and eye. The origin is on the surface: `mount(normal)` hangs it from any of them, and the head turns toward `aim` inside an arc around that normal. It follows Hope to whichever side she is on while it sees her, scans otherwise, kicks with each round. The aim holds from the first round of a burst to its last, so all of them go the same way and moving after the first one dodges the rest. When destroyed it explodes and is gone, leaving its post.

Its motor runs while the head swings after Hope, its servo is heard locking on, then each round, and its scrap scattering over the shared blast (`src/enemies/turret/audio/`, generated on ElevenLabs; volume in `gamedata/enemies/turret/audio.csv`).

Model: `src/enemies/turret/`. Values: `gamedata/enemies/turret/turret.csv`.

| Value | Meaning |
| --- | --- |
| `turn_speed` | How fast the head turns, in radians per second |
| `aim_arc` | Total angle it can cover, in degrees |
| `fire_interval` | Time between shots |
| `aim_windup` | Warning before each shot |
| `burst_count`, `burst_interval` | Rounds per burst and time between them |
| `attack_recover` | Pause after a burst |
| `shot_speed`, `shot_damage`, `shot_radius` | Its projectile |
| `muzzle_gap` | Distance from the barrel tip to where the shot and its flash appear |

[Render on each surface](../../src/enemies/turret/reference/turret_in_game.png).

Animation frames: [idle](../../src/enemies/turret/reference/turret_idle.png), [move](../../src/enemies/turret/reference/turret_move.png), [attack](../../src/enemies/turret/reference/turret_attack.png), [hurt](../../src/enemies/turret/reference/turret_hurt.png), [death](../../src/enemies/turret/reference/turret_death.png).
