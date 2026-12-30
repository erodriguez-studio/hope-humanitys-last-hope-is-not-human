# Watcher

A surveillance drone. It patrols in the air and fires a laser periodically.

A sphere with a large red eye inside four hooked arms. It flies turned toward Hope with the eye on her, whichever way it drifts. Charging opens the arms, and the eye glows for the whole windup, brighter until it lets the beam out, over a plasma core in a turning shell that lights up the drone, while sparks rush into it, small arcs crackle around it and rings close in. A flare opens the charge and another lets the beam out. When destroyed it spins down fast trailing smoke and explodes against the ground. Behavior should hold `aim` still while the beam is on, so Hope can dodge it.

Its rotor hums while it is near the view, the laser is heard charging and firing, and it shuts down with a reverberating power down before the shared blast (`src/enemies/watcher/audio/`, generated on ElevenLabs; volumes in `gamedata/enemies/watcher/audio.csv`).

Model: `src/enemies/watcher/`. Values: `gamedata/enemies/watcher/watcher.csv`.

| Value | Meaning |
| --- | --- |
| `patrol_speed`, `patrol_distance` | Speed and length of the patrol |
| `hover_height` | Height above the ground it patrols |
| `bob_amplitude`, `bob_frequency` | Floating motion, in units and cycles per second |
| `fire_interval` | Time between shots |
| `aim_windup` | Charge before each shot |
| `laser_time`, `attack_recover` | Duration of the beam and pause after it |
| `laser_damage`, `laser_range`, `laser_width` | The beam |
| `aim_height` | How far above Hope's feet it aims: her chest |

[Concept](../../src/enemies/watcher/reference/watcher_concept.png) and [render](../../src/enemies/watcher/reference/watcher_in_game.png).

Animation frames: [idle](../../src/enemies/watcher/reference/watcher_idle.png), [move](../../src/enemies/watcher/reference/watcher_move.png), [attack](../../src/enemies/watcher/reference/watcher_attack.png), [hurt](../../src/enemies/watcher/reference/watcher_hurt.png), [death](../../src/enemies/watcher/reference/watcher_death.png).
