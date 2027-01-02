# Arm cannon

Hold Shoot to charge and release to fire; Hope can run, jump and dash meanwhile. The last level is kept until released. Against a wall the shot goes away from it.

| Level | Charge | Damage | Effects |
| --- | --- | --- | --- |
| Normal | instant | 1x | A tap fires immediately. Holding Shoot forms an orb of fine sparks in front of the muzzle. |
| Partial | 1.2 s | 3x | Two thin lines of light sweep from the shoulder to the muzzle. |
| Full | 2.4 s | 5x | The orb fills and trembles and the sweep continues. |

The [charge animation](../../src/player/visual/reference/hope_charge.mp4) keeps the orb at a fixed radius as its core fills in (`effects/charge_orb.gd`). A tint builds from shoulder to muzzle, its peak set by `arm_tint` in `gamedata/player/visual/animation.csv`, and at partial charge two lines sweep over it (`effects/arm_scan.gdshader`). The cannon arm and orb shake more as the charge grows (`charge_shake`, `charge_shake_rate`). The effects use `gamedata/player/weapon/charge_colors.csv` and stop on release.

`gamedata/player/weapon/shots.csv` defines charge thresholds, damage, speed, radius, color and `interval`, the least time before the next shot: 0.25 s after a normal one, so at most 4 per second. A tap made sooner fires nothing. The [Damage and Recharge chips](upgrade_chips.md) shorten the interval and the charge, and Recharge lets Down store a full charge for the next press. In `src/player/weapon/`, `arm_cannon.gd` handles input and firing, `shot.gd` moves the projectile and `charge_effect.gd` controls the light and the charge hum.

## Sounds

| Sound | When | Volume |
| --- | --- | --- |
| `src/player/audio/charge/charge_loop.wav` | With the orb (a tap is silent): swells until full, then loops while Shoot is held | `gamedata/player/audio/charge.csv` (`rise_time` is where the loop starts) |
| `src/player/audio/shots/` | Plasma discharge per level; `impact.wav` when a shot lands on an enemy (walls are silent) | `gamedata/player/audio/shots.csv` |

## Firing and impacts

`ArmCannon.update` sets the aim before animation and `after_pose` reads the posed muzzle. Shots start at the muzzle projected onto the play plane, after a ray checks for walls between Hope and the barrel.

The [projectile](weapon/bolt.md) grows with the charge and leaves behind a launch ring (`effects/pulse.gd`). A wall breaks it against the face it struck. An enemy stops any shot, except the small spiders of [RELAY](../bosses/relay.md), which it flies through (`Enemy.stops_shots`): its whole radius counts (walls only stop its centre), the [impact](weapon/impact.md) bursts over it and the enemy blinks white. See the [full shot in Stage 00](../../src/player/visual/reference/hope_full_shot.png).
