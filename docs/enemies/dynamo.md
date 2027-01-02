# Dynamo

A floating armored sphere with one eye: eight shells over a caged core, tesla coils on top, electrodes underneath and two gyroscope rings.

It floats low and drifts toward Hope. It opens its shells, charges a lime ball of electricity and throws it straight at Hope's upper chest: the ball moves slowly, and flies until it hurts Hope, leaves the screen or dies out against a wall or floor. It disappears on touching her, even while she cannot be hurt. A hit does not interrupt the attack: it only makes it blink.

Its hum (quieter the further it is), the charge, the throw, the crackling ball and shutting down are heard (`src/enemies/dynamo/audio/`, generated on ElevenLabs; volumes in `gamedata/enemies/dynamo/audio.csv`).

| Animation | What it does |
| --- | --- |
| Attack | Opens its shells, charges the ball in front and throws it |
| Death | Drops and blows apart |

Model: `src/enemies/dynamo/`. Values: `gamedata/enemies/dynamo/dynamo.csv`.

| Value | Meaning |
| --- | --- |
| `move_speed` | Drifting speed |
| `hover_height` | Height of its center above the floor |
| `hold_range` | It drifts closer when Hope is further than this |
| `charge_windup`, `attack_recover` | Charge before the throw and recovery after it |
| `aim_limit` | Steepest aim, in degrees |
| `orb_speed`, `orb_damage`, `orb_radius` | The ball: speed, damage and size |
| `attack_cooldown` | Pause between throws |
