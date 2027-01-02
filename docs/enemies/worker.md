# Worker

A corrupted construction worker android, from the same family and series as Hope. It walks toward Hope and punches at close range.

It has Hope's build without the cloth: bare limbs under metallic brown shells, a stooped back, one eye, and two oversized fists. It draws the right one back, then throws it straight at Hope's upper chest; the eye brightens. When destroyed it comes apart: its parts drop fast in a puff of smoke, lie on the ground for a moment, then shrink away.

It steps as it walks, warns with a charging piston before the punch and clatters apart when destroyed (`src/enemies/worker/audio/`, generated on ElevenLabs; volumes in `gamedata/enemies/worker/audio.csv`).

Model: `src/enemies/worker/`. Values: `gamedata/enemies/worker/worker.csv`.

| Value | Meaning |
| --- | --- |
| `move_speed` | Walking speed |
| `attack_range` | Distance at which it strikes |
| `attack_damage` | Damage of the punch |
| `attack_windup` | Warning before the hit lands |
| `attack_recover` | Time to pull the fist back |
| `attack_cooldown` | Pause between punches |

[Concept](../../src/enemies/worker/reference/worker_concept.png) and [render](../../src/enemies/worker/reference/worker_in_game.png).

Animation frames: [idle](../../src/enemies/worker/reference/worker_idle.png), [move](../../src/enemies/worker/reference/worker_move.png), [attack](../../src/enemies/worker/reference/worker_attack.png), [hurt](../../src/enemies/worker/reference/worker_hurt.png), [death](../../src/enemies/worker/reference/worker_death.png).
