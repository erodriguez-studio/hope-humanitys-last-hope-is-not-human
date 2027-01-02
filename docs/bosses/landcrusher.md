# LANDCRUSHER

The boss of [Stage 00](../stages/stage_00/stage.md): an old construction and demolition unit corrupted by the virus. It towers over Hope.

A squat cab with two red eyes sunk in it, roll handles, wide-set legs with three-toed feet, a claw on one arm and a demolition hammer on the other. Unlike the smaller [enemies](../enemies/enemies.md) it is scuffed yellow site paint, with orange hazard stripes, red hoses and much less shine.

It is in the [model viewer](../menus/model_viewer.md) and is fought at the end of [Stage 00](../stages/stage_00/stage.md).

## Fight

It has `health` points (`gamedata/bosses/landcrusher/landcrusher.csv`; shot damage is in `gamedata/player/weapon/shots.csv`) and never flinches: a hit only makes it blink. Between attacks it walks toward Hope. `size` scales its model, the box that hurts and the reach and height of its blows (`hook_range`, `hook_height` included; 1 is as modeled).

| Attack | When | What it does | How to avoid it |
| --- | --- | --- | --- |
| Hook | Hope is within `hook_range` | The claw grabs Hope if she is right ahead, lifts her and squeezes her, which is what hurts, then lets her drop. It does not leave the arm | Step back, or be above `hook_height` |
| Charge | Hope is farther away | Rushes to the end of the arena, or until the point of the hammer (or its body) meets Hope: it hurts her once, throws her far and stops there. The hammer already hits as it is thrust out | Jump and air dash over it, or climb a wall |
| Leap | Either | Jumps to where Hope is and lands in a cloud of dust. Being under it does `leap_damage`, met in the air or on the floor, and pushes her clear of it; against a wall, to the other side | Dash out from under it |

It picks Hook or Charge about two times in three, otherwise Leap, and never the same one three times running. After two attacks without a Hook it walks in (up to `hook_patience`) to grab. Smoke and arcs show the damage, as on the other enemies.

Destroying it wins the stage. If Hope dies, the gate opens again and the whole encounter restarts.

## Animations

| Animation | What happens |
| --- | --- |
| Idle | The body heaves, the head looks around and the claw flexes |
| Walk | Heavy steps, one knee lifting at a time |
| Hook | The claw is drawn back, it leans in and shuts it on its side around Hope's waist, the pair in front of her and the talon behind, straightens up with her, squeezes, and opens wide to let her go |
| Charge | It crouches with the hammer drawn back and throws its whole body forward, the hammer straight out at Hope's chest; the point shoots out on impact |
| Leap | It crouches, springs with both arms raised and comes down hard |
| Death | It reels under small blasts, its knees give way and it blows apart; the pieces stay on the ground |

`LandcrusherVisual.attack` chooses Hook, Charge or Leap before playing ATTACK. `struck` fires when the claw shuts, the hammer lands or it comes down. In a fight `Landcrusher` moves the body; the model viewer lets the charge lunge on its own (`lunges`).

A boss is never removed: it ends its stage. `smoke_time` only sets when the model viewer replays the death.

## Sounds

Generated on ElevenLabs, in `src/bosses/landcrusher/audio/`; levels in `gamedata/bosses/landcrusher/audio.csv`. Its final blast is the shared explosion.

| Sound | When |
| --- | --- |
| `step` | Each footfall |
| `claw_windup`, `claw_shoot`, `claw_grab` | Warning, throw and snap of the claw; the snap sounds again as it squeezes |
| `charge_windup`, `charge_loop`, `impact` | Revving, the rush and its end |
| `jump`, `land` | The leap; `land` also ends its entrance |

## Values

`gamedata/bosses/landcrusher/landcrusher.csv`. Besides the common ones (see [Enemy internals](../enemies/shared/technical.md)), of which `detection_range` is unused: in the arena it always knows where Hope is.

| Value | Meaning |
| --- | --- |
| `size` | Its scale |
| `hook_windup` | Warning before the claw goes out |
| `hook_reach_time` | Time the claw takes to go out and shut |
| `hook_hold` | Time it holds what it caught |
| `hook_squeeze` | From the claw shutting to the squeeze; less than `hook_hold` |
| `hook_recover` | Time to draw the arm back |
| `charge_windup` | Warning before the charge |
| `charge_time` | Duration of the charge |
| `charge_hold` | Pause after the impact |
| `charge_recover` | Time to step back |
| `charge_distance` | Length of the lunge in the model viewer |
| `charge_speed`, `charge_damage` | The rush across the arena |
| `charge_push`, `charge_lift` | How it [throws](../player/hit/thrown.md) Hope: speed sideways and up; no chip changes it |
| `walk_speed` | Speed between attacks |
| `attack_cooldown` | Rest between attacks |
| `hook_range`, `hook_height` | How close Hope is when it goes for the grab, and the height it reaches |
| `hook_damage` | Damage of the squeeze |
| `hook_patience` | How long it walks in for a grab that is due |
| `leap_windup`, `leap_time`, `leap_hold`, `leap_recover` | Times of the leap |
| `leap_height`, `leap_damage` | Height of the leap and damage of landing on Hope |
| `leap_push`, `leap_lift` | How it [throws](../player/hit/thrown.md) her clear: speed sideways and up; no chip changes it |

## Files

| Folder in `src/bosses/landcrusher/` | What it holds |
| --- | --- |
| `model/` | Rig, palette and one file per body part |
| `animation/` | Poses and death effects |
| `effects/` | The dust of its crashes |
| `audio/` | Its sounds |
| `reference/` | Concept and render |

`landcrusher.gd`, beside them, is the fight; the encounter around it is in `src/bosses/shared/encounter/`.

The way it comes apart is shared with the Worker (`src/enemies/shared/death/enemy_wreck.gd`).

Its two extra colors, `hazard` and `steel`, are in `gamedata/enemies/shared/palette.csv`.

[Concept](../../src/bosses/landcrusher/reference/landcrusher_concept.png) and [render](../../src/bosses/landcrusher/reference/landcrusher_model.png).

Animation frames: [hook](../../src/bosses/landcrusher/reference/landcrusher_hook.png), [charge](../../src/bosses/landcrusher/reference/landcrusher_charge.png), [death](../../src/bosses/landcrusher/reference/landcrusher_death.png).
