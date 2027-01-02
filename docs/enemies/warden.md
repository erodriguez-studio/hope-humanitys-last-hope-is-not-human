# Warden

A slow, tactical combat mech: a wide graphite cab with a visor, a furnace grille and a searchlight, striped pauldrons, a six-barrel machine gun with its drum on the left arm, a flamethrower fed by a tank on the right one, exhaust stacks and reverse jointed legs.

It advances slowly. From afar it sinks on its legs, spins up the barrels and fires a burst level, straight ahead, without aiming up or down (like the [Blaster](blaster.md)); it can be jumped or passed under with a dash. Up close it sweeps a jet of fire, aimed at Hope's upper chest. It stops turning after Hope before each attack starts. It never flinches.

Its armor turns away the basic shot with a clang, whatever its damage: only charged shots (partial or full) hurt it (`min_charge_level`).

Its steps, the barrels spinning, each round, the flame, the bounced shots and its collapse are heard (`src/enemies/warden/audio/`, generated on ElevenLabs; volumes in `gamedata/enemies/warden/audio.csv`).

| Animation | What it does |
| --- | --- |
| Idle | Sweeps the area with its torso |
| Burst | Braces, spins up the barrels and fires a burst |
| Flame | Raises the flamethrower and sweeps a jet of fire |
| Death | Jolts, drops on one knee and then the other, slumps with its lamps stuttering, smoke bursting out, and blows apart |

Model: `src/enemies/warden/`. Values: `gamedata/enemies/warden/warden.csv`. The legs of the Warden and the [Mortar](mortar.md) are solved by `src/enemies/shared/legs/`.

| Value | Meaning |
| --- | --- |
| `move_speed` | Walking speed |
| `min_charge_level` | Lowest shot level that hurts it: 1 partial, 2 full |
| `burst_windup`, `burst_time`, `burst_rounds`, `burst_recover` | Spin up, length and rounds of a burst, and recovery |
| `burst_crouch` | How far it sinks to fire, which sets the height of the rounds |
| `shot_speed`, `shot_damage`, `shot_radius` | Each round |
| `flame_range` | Uses the flamethrower when Hope is this close |
| `flame_width`, `flame_damage` | Half width of the jet and its damage |
| `flame_windup`, `flame_time`, `flame_recover` | Warning, length and recovery of the flame |
| `aim_limit` | Steepest aim of the flame, in degrees |
| `attack_cooldown` | Pause between attacks |
