# Hyperbeam chip

Holding I, or Y on a gamepad, fires a beam for up to `duration` seconds; letting go ends it. Hope holds her place, keeps her direction and braces: both hands on the cannon, thrown back by the blast and trembling, her body lit by the beam. It can be fired in the air, where it holds her until it ends. Meanwhile the [thrusters](../movement.md#thrusters) under both heels burn. Air rushes into the muzzle and the beam lifts dust from the floor along its path. Every enemy in it is hurt as it is touched and again every `tick` seconds. Walls stop it. Moving, jumping or dashing does not cut it; a hit does. The next beam is ready `cooldown` seconds after a full one was fired, sooner if the button was let go early: the unused part of the beam takes time off in proportion (the wait is `cooldown` × (1 − (1 − `early_cooldown`) × unused share)). A beam cut by an enemy (a hit, a grab, a shove) saves nothing. The pink bar under the [health](../hud.md) stays empty while the beam fires and then fills from empty over the wait that is left, so a shorter wait fills it faster.

## Intensity

The longer the button is held, the stronger the beam.

- **Damage:** a touch does `damage_start` of a full shot's damage, and climbs a step every `ramp_step` seconds up to `damage_end` at `ramp_time` (a multiple of `ramp_step`). It goes by how long the beam has fired, not by how long an enemy has been in it.
- **Width:** it grows from `radius_start` to `radius_end`, and from see-through (`glow_start`) to solid light (`glow_end`), along a curve (`glow_curve`; higher stays see-through longer). What it hurts reaches `radius` either side of its line at first and `radius_end` at full strength.
- **Feel:** it shakes her harder, hums higher and louder, and pulls more air and dust.
- **Level:** the hum plays on an audio bus of its own (`beam_sound.gd`) that cuts the highs above `cutoff_hz`, echoes it twice `delay_ms` apart (the first `delay_db` down) and goes from `start_volume_db` to `volume_db` along a curve (`volume_curve`; 1 is straight, higher holds low longer), set so that at full strength the beam is as loud as a charged shot. Under the hum, a pure tone of `sub_hz` rising half as much again adds the low end, at `sub_db` at the top and along the same curve. A full shot's discharge opens it at its usual level, and the hum is heard from the first moment.

Light blue, red with the Damage chip. Code: `src/player/chips/hyperbeam/`. Values: `gamedata/player/chips/hyperbeam/hyperbeam.csv`.
