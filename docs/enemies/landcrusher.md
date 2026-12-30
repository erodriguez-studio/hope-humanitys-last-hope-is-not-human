# LANDCRUSHER

The boss of [Stage 00](../stages/stage_00/narrative.md): an old construction and demolition unit corrupted by the virus. It is about three times as tall as Hope.

A squat cab with two red eyes sunk in it, roll handles, wide-set legs with three-toed feet, a claw on one arm and a demolition hammer on the other. Unlike the smaller [enemies](enemies.md) it is scuffed yellow site paint, with orange hazard stripes, red hoses and much less shine.

It is in the [model viewer](../menus/model_viewer.md) and is fought at the end of [Stage 00](../stages/stage_00/stage.md).

## Fight

It has 40 health (a normal shot does 1, a full charge 5) and never flinches: a hit only makes it blink. Between attacks it walks toward Hope.

| Attack | When | What it does | How to avoid it |
| --- | --- | --- | --- |
| Hook | Hope is within `hook_range` | The claw shoots out, grabs Hope, drags her in and throws her | Get out of reach, or be above `hook_height` |
| Charge | Hope is farther away | Rushes to the end of the arena, carrying Hope along | Jump and air dash over it, or climb a wall |
| Leap | Either | Jumps to where Hope is and lands in a cloud of dust | Dash out from under it |

It picks Hook or Charge about two times in three, otherwise Leap, and never the same one three times running. After two attacks without a Hook it walks in (up to `hook_patience`) to grab. From half its health (`enrage_share`) everything it does runs `enrage_speed` times faster. Smoke and arcs show the damage, as on the other enemies.

Destroying it wins the stage. If Hope dies, the gate opens again and the whole encounter restarts.

## Animations

| Animation | What happens |
| --- | --- |
| Idle | The body heaves, the head looks around and the claw flexes |
| Walk | Heavy steps, one knee lifting at a time |
| Hook | The claw is drawn back, shoots out on a piston, snaps shut and drags back |
| Charge | It crouches with the hammer drawn back and throws its whole body forward; the point slides out on impact |
| Leap | It crouches, springs with both arms raised and comes down hard |
| Death | It reels under small blasts, its knees give way and it blows apart; the pieces stay on the ground |

`LandcrusherVisual.attack` chooses Hook, Charge or Leap before playing ATTACK. `struck` fires when the claw shuts, the hammer lands or it comes down. In a fight `Landcrusher` moves the body; the model viewer lets the charge lunge on its own (`lunges`).

A boss is never removed: it ends its stage. `smoke_time` only sets when the model viewer replays the death.

## Sounds

Generated on ElevenLabs, in `src/enemies/landcrusher/audio/`; levels in `gamedata/enemies/landcrusher/audio.csv`. Its final blast is the shared explosion.

| Sound | When |
| --- | --- |
| `step` | Each footfall |
| `claw_windup`, `claw_shoot`, `claw_grab` | Warning, throw and snap of the hook |
| `charge_windup`, `charge_loop`, `impact` | Revving, the rush and its end |
| `jump`, `land` | The leap; `land` also ends its entrance |

## Values

`gamedata/enemies/landcrusher/landcrusher.csv`. Besides the common ones (see [Enemies](enemies.md)), of which `detection_range` is unused: in the arena it always knows where Hope is.

| Value | Meaning |
| --- | --- |
| `hook_windup` | Warning before the claw leaves |
| `hook_reach_time` | Time the claw takes to shoot out and shut |
| `hook_hold` | Time it holds what it caught |
| `hook_recover` | Time to drag it back |
| `hook_reach` | Length of the claw's piston |
| `charge_windup` | Warning before the charge |
| `charge_time` | Duration of the charge |
| `charge_hold` | Pause after the impact |
| `charge_recover` | Time to step back |
| `charge_distance` | Length of the lunge in the model viewer |
| `charge_speed`, `charge_damage` | The rush across the arena |
| `walk_speed` | Speed between attacks |
| `attack_cooldown` | Rest between attacks |
| `hook_range`, `hook_height` | What the claw reaches |
| `hook_damage`, `hook_throw` | Damage of the grab and speed Hope is thrown with |
| `hook_patience` | How long it walks in for a grab that is due |
| `leap_windup`, `leap_time`, `leap_hold`, `leap_recover` | Times of the leap |
| `leap_height`, `leap_damage` | Height of the leap and damage of landing on Hope |
| `enrage_share`, `enrage_speed` | When it gets faster, and how much |

## Files

| Folder in `src/enemies/landcrusher/` | What it holds |
| --- | --- |
| `model/` | Rig, palette and one file per body part |
| `animation/` | Poses and death effects |
| `effects/` | The dust of its crashes |
| `audio/` | Its sounds |
| `reference/` | Concept and render |

`landcrusher.gd`, beside them, is the fight; the encounter around it is in `src/stages/boss/`.

The way it comes apart is shared with the Worker (`src/enemies/shared/death/enemy_wreck.gd`).

Its two extra colors, `hazard` and `steel`, are in `gamedata/enemies/shared/palette.csv`.

[Concept](../../src/enemies/landcrusher/reference/landcrusher_concept.png) and [render](../../src/enemies/landcrusher/reference/landcrusher_model.png).

Animation frames: [hook](../../src/enemies/landcrusher/reference/landcrusher_hook.png), [charge](../../src/enemies/landcrusher/reference/landcrusher_charge.png), [death](../../src/enemies/landcrusher/reference/landcrusher_death.png).
