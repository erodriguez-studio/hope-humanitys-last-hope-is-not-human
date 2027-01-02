# Ripper

A slim android in gray armor over black cables: a smooth split helmet with two slanted fuchsia eyes, pointed pauldrons, a slit of light down its chest, chevron plates on a narrow waist, lit knee caps and a fuchsia band on each shin. Its left hand has jointed fingers and it has no right one: that forearm swells into a casing with slits of light, out of which comes a straight saber of fuchsia light, drawn back a little at rest and longer to strike. It walks half stooped, head forward, with the saber shoulder hanging lower than the other.

It rushes Hope. Up close it raises the saber and cuts down, leaving a smear of light; from further out it coils and slides in low. It commits to the side it attacks, so jumping over it leaves its back open. While it slides, shots at gun height pass over it, it cannot be interrupted and it hurts by touch.

Its saber whines before each attack; steps, slash, slide and breaking apart are heard (`src/enemies/ripper/audio/`, generated on ElevenLabs; volumes in `gamedata/enemies/ripper/audio.csv`).

| Animation | What it does |
| --- | --- |
| Slash | Raises the saber overhead and cuts down |
| Slide | Coils, then throws itself low along the floor with the saber ahead |

Model: `src/enemies/ripper/`. Values: `gamedata/enemies/ripper/ripper.csv`.

| Value | Meaning |
| --- | --- |
| `move_speed` | Walking speed |
| `slash_range`, `slash_damage` | Distance at which it cuts and the damage |
| `slash_windup`, `slash_recover` | Warning and recovery of the slash |
| `slide_range`, `slide_speed`, `slide_damage` | Distance from which it slides, how fast and the damage |
| `slide_windup`, `slide_time`, `slide_recover` | Warning, travel and recovery of the slide |
| `attack_cooldown` | Pause between attacks |
| `shoulder_tilt` | How far the saber shoulder drops and the other rises |
