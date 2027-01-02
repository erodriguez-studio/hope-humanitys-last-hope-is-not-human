# RELAY

The boss of [Stage 01](../stages/stage_01/stage.md): a heavy antenna spider in dark and grey armour with orange marks and light blue signal light. Its shape is `src/bosses/relay/reference/relay_redesign.png`; its colors are those of `relay_concept.png`, beside it.

A head with one big round red eye under an armoured brow and, below it, a round mouth ringed with clamps; a long vented thorax with two tall antennae; a banded barrel behind with a circuit of light, a radar dish that turns on its arm and, underneath, a lit bay with a striped hatch on each side; and six heavy legs with hubbed knees, pointed shin plates and round magnetic pads. It has the [CHORUS](chorus.md) finish: worn, lit metal from `src/shared/rendering/plate.gdshader`.

It climbs every wall and the ceiling. `RelayVisual.mount(normal)` puts its feet on a surface of the play plane: the floor, either side wall or the ceiling.

It is in the [model viewer](../menus/model_viewer.md), with Climb and Ceiling among its animations. Destroying it gives the Phase [chip](../player/upgrade_chips.md).

## Arriving

After the warning the blast door in the far wall rises and RELAY walks out of the dark passage behind it to its place (`arrival_time`), while the door comes down again. It plants itself as its health fills.

## Fight

It has `health` points (`gamedata/bosses/relay/relay.csv`) and follows the [common rhythm](bosses.md#fights). `size` scales its model and the box that hurts (1 is as modeled). Between attacks it crawls back and forth over the floor at `walk_speed`, turning back `keep_distance` short of Hope and at the foot of the wall, so her shots can reach it. It climbs only for a reason: if she is within `corner_distance` when it reaches the wall, it crosses over the ceiling at `roof_speed` all the way to the floor on the other side. Its sweep leaves it up a wall, and it comes straight down, or goes over if she waits below. It picks its next attack only once back on the floor (`crawl/relay_track.gd`; `crawl_corner` rounds its corners). Only the foot of the sweep burns, up to `sweep_bite` over the floor.

It picks each attack by its weight (`web_weight`, `brood_weight`, `sweep_weight`, `charge_weight`: the higher, the more often), never the same one three times running nor the brood twice. A web that catches Hope is always followed by the charge or the sweep, by their weights, with no `attack_cooldown` between them: `web_slow_time` lasts long enough for either to reach her still caught, when she cannot jump it: the web is what has to be dodged. With one attack forced in the Lab it keeps to that one.

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Web | From where it stands on the floor, it rears back while light gathers in its mouth for `web_windup` and spits a live ball of web at `web_speed`, always straight out of its mouth. Its head follows Hope until `web_lock` before it spits, or until she gets past it; from then on the line is set, and the web goes where it points even if she is behind it. It is a charge of light in worn armour plates, caught in a net of steel cable with lit web across it, with loose threads streaming behind. On a wall or the floor it stays stuck where it lands, a lump of silk held by taut threads, for `web_stay`, and then snaps and is gone; going through it does nothing. On her it leaves her tangled in sticky silk from her waist to the floor, which [slows](../player/hit/slowed.md) her to `web_slow` of her speed, unable to jump, for `web_slow_time` | Dash or jump out of its line |
| Brood | On the floor at the end across from Hope, `brood_inset` off the wall, it stands tall and its hatch opens: `brood_count` small spiders come out one by one, run the floor to the other wall, climb it and vanish in a puff against the ceiling, as they do wherever they are destroyed. Shots, Hope's and the Sentinel's, fly through them and on to RELAY (`Enemy.stops_shots`) (`brood/`) | Jump each one and stay off that wall |
| Sweep | From `sweep_climb` up the wall across from Hope, light gathers in its eye, a broken red line warns for `sweep_warn` and a red beam leaves the eye; its head follows the foot of the beam for `sweep_time` as it runs the floor from the far wall toward its own, throwing sparks and leaving a molten line that goes cold and hurts nothing | Jump over its foot |
| Charge | On the floor it sinks back and scrapes the floor with a front leg for `charge_windup`, then gallops at Hope, from `walk_speed` up to `charge_speed` at `charge_boost`, all the way to `charge_room` off the wall behind her, where it digs in over its last `charge_brake`. Meeting it takes `charge_damage` instead of `contact_damage` (`charge/`) | Jump over it: it runs low, `charge_height` tall |

## Animation

`animation/relay_animator.gd` only says where its body wants to be in each state; the shared `spring.gd` takes it there with weight, and its barrel, antennae and radar trail behind. `relay_legs.gd` bends each leg to a foot that stays planted, three at a time as it walks, at the pace of its speed.

| Moment | What it does |
| --- | --- |
| Idle | Breathes, shifts its weight, taps a foot and snaps its eye from one spot to another |
| Leap | Springs off, gathers its legs and lands on all six with a rebound |
| Web | Rears back trembling with its front legs up, then lunges as the mouth kicks |
| Brood | Heaves as each one comes out, glancing back at it |
| Sweep | Braces wide, shaken and pushed back by the beam |
| Charge | Coils back with its barrel up and a front leg pawing sparks off the floor, gallops with its head low in a trail of dust, and throws its weight back on its front legs to stop |
| Death | One side gives, it fights to stand, and then every leg gives out and its lights fail |

## Sounds

Its steps, its leaps and landings, the warning and the blow of each attack (the charge uses its leap and its landing), the web bursting, the beam while it burns and its death are heard (`src/bosses/relay/audio/`; levels in `gamedata/bosses/relay/audio.csv`), and so are the scurrying of its brood and how each one pops (`brood/audio/`, `gamedata/bosses/relay/brood/audio.csv`). All were generated on ElevenLabs. Its final blast is the shared explosion.

## Values and files

`gamedata/bosses/relay/relay.csv`; its colors are the `relay_*` rows of `gamedata/enemies/shared/palette.csv`, `relay_sweep` the one of its beam and `relay_silk` the one of the web it leaves on Hope. Code in `src/bosses/relay/`: `relay_visual.gd`, with `model/`, `materials/`, `animation/`, `audio/`, `crawl/`, `web/`, `sweep/`, `charge/` and `brood/`. `web/relay_web.gd` is the ball as it flies and hurts `web/web_pod.gd` its looks and `web/web_splat.gd` what it leaves where it lands; `sweep/relay_sweep.gd` is the beam as it hurts, over the shared `BeamHazard`, `sweep/relay_ray.gd` its looks, `sweep/relay_gaze.gd` the light in the eye and `charge/relay_charge_dust.gd` the dust and sparks of the charge.

The brood is the body of a [Mortar](../enemies/mortar.md) without its launcher (`MortarModel.build`, not `armed`) in RELAY's metal and lights, with its own poses (`brood/animation/`). The joints of its legs glow red so it stands out from the floor (`relay_brood_joint` in the palette). It crawls as RELAY does, with its own values, `gamedata/bosses/relay/brood/brood.csv`, over the ones of RELAY; `hit_height` is how tall its box is on the floor for the Hyperbeam and the Phase dash, which do destroy it (`health`). They share their meshes (`src/shared/rendering/mesh_mold.gd`), built before the fight, so each comes out without a hitch.
