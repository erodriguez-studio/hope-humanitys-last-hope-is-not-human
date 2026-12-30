# Arm cannon

Hold Shoot to charge and release to fire; Hope can run, jump and dash meanwhile. The last level is kept until released. Against a wall the shot goes away from it.

| Level | Charge | Damage | Effects |
| --- | --- | --- | --- |
| Normal | instant | 1x | A tap fires immediately. Holding Shoot forms an orb of fine sparks in front of the muzzle. |
| Partial | 1.2 s | 2x | Two thin lines of light sweep from the shoulder to the muzzle. |
| Full | 2.4 s | 4x | The orb fills and trembles and the sweep continues. |

The [charge animation](../../src/player/visual/reference/hope_charge.mp4) keeps the orb at a fixed radius as its core fills in (`effects/charge_orb.gd`). A subtle tint builds from shoulder to muzzle as the orb charges. At partial charge two lines sweep over the tint (`effects/arm_scan.gdshader`). `arm_tint` in `gamedata/player/visual/animation.csv` sets the peak tint. All three effects use the yellow to sky blue gradient in `gamedata/player/weapon/charge_colors.csv` and stop on release.

`gamedata/player/weapon/shots.csv` defines charge thresholds, damage, speed, radius and projectile color. Higher levels reuse the full-charge effects. In `src/player/weapon/`, `arm_cannon.gd` handles input and firing, `shot.gd` moves the projectile and `charge_effect.gd` controls the local light and the charge hum.


The charge sound starts with the orb (a tap is silent): a grainy energy hum with ground noise that wavers at random, phaser and reverb, swells until the charge is full, then repeats steadily while Shoot is held and stops on release. It is `src/player/audio/charge/charge_loop.wav`, synthesized with code; `gamedata/player/audio/charge.csv` sets its volume, how quietly it starts and where the repeating part begins (`rise_time`).

Each level plays a plasma discharge as the shot leaves (`src/player/audio/shots/`; the full shot is the partial one with saturation, delay and reverb). Volumes are in `gamedata/player/audio/shots.csv`.

A shot that lands on an enemy plays `impact.wav` from the same folder, generated on ElevenLabs, at the `impact` volume of that CSV. Walls are silent.

Only what is on screen is in play (`src/shared/view/`): a shot vanishes as it leaves the view, so nothing off screen can be hit, and enemies only notice and shoot Hope while they are visible.

## Firing and impacts

`ArmCannon.update` sets the aim before animation. `after_pose` reads the posed muzzle for both charging and firing. Shots start at the muzzle projected onto the play plane. A ray from the player to the barrel checks for intervening walls before the first movement tick.

`effects/pulse.gd` draws a launch ring and the [projectile](weapon/bolt.md), which has volume and grows with the charge. A wall hit breaks the shot against the face it struck. An enemy stops any shot: its whole radius counts (walls only stop its centre), and the hit bursts over it (see [Impacts](weapon/impact.md)) while the enemy blinks white. See the [full shot in Stage 00](../../src/player/visual/reference/hope_full_shot.png).

While charging, the cannon arm quivers, more as the charge grows, and the orb shakes with it. `charge_shake` and `charge_shake_rate` in `gamedata/player/visual/animation.csv` set it.
