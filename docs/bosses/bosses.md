# Bosses

One per stage, fought in its arena. The approved list of all of them is the [boss plan](plan.md).

| Boss | Stage | Attacks |
| --- | --- | --- |
| [LANDCRUSHER](landcrusher.md) | 00 | Hook, charge, leap |
| [RELAY](relay.md) | 01 | Live web from its mouth, small spiders from its hatch, a red beam from its eye swept from high on a wall, a charge along the floor |
| [ARCLIGHT](arclight.md) | 02 | Electrified floor, coils in the roof, three balls at once |
| [STOCKPILE](stockpile.md) | 03 | Thrown crates, ram, fork |
| [SWITCHMAN](switchman.md) | 04 | Crossing, coupling grab, lane wagons |
| [FOREMAN](foreman.md) | 05 | Presses, welded seam, exploding robots |
| [BULWARK](bulwark.md) | 06 | Shield bash, charge, mortar |
| [ARCHIVIST](archivist.md) | 07 | False copies, light sweep, teleport burst |
| [CUSTODIAN](custodian.md) | 08 | Injector lunge, Worker capsules, roots |
| [PORTCULLIS](portcullis.md) | 09 | Missiles, shockwave stomp, chest cannon |
| [DESPAIR](despair.md) | 10 | Buster, big shot, fist strike, dash punch |
| [CHORUS](chorus.md) | 11 | Holograms of the bosses of stages 01–08 |
| [CHORUS, final form](chorus_final.md) | 11 | Saber slash, lunge, floor wave, orb rays, buster, chest cannon, ghost thrust |

## Fights

The bosses of stages 01–05 and 07–11, CHORUS's final form among them, share one rhythm (`BossFight`); LANDCRUSHER and BULWARK have their own.

- It walks at Hope (`walk_speed`, stopping `keep_distance` away; RELAY crawls back and forth over the floor instead), waits `attack_cooldown` and picks an attack, never the same one three times running (RELAY and ARCLIGHT weigh them). It never flinches.
- Every blow is marked before it lands. `<attack>_windup`, `<attack>_length` and `<attack>_interval` time each attack; `windup` and `length` serve those without their own.
- It leaps to where it throws an attack from (`travel_time`, `hop_height`), harmless on the way. Horizontal attacks start from the end of the arena across from Hope.
- A rush can start anywhere. It hurts on meeting Hope (`charge_damage`) and can be jumped (`charge_height`).
- A diagonal sweep only burns at its foot, up to `sweep_bite` over the floor, so it can be jumped.
- Destroying it clears everything it left in the arena.

`tests/bosses/fights/fights.tscn` runs headless and plays every attack of these bosses against a Hope that stands still; a unit id after `--` runs only that one.

## Code

| Folder | What it holds |
| --- | --- |
| `src/bosses/<boss>/` | Its fight, model, animation and effects |
| `src/bosses/shared/behavior/` | `Boss`, which every boss extends, and `BossFight`, the rhythm above |
| `src/bosses/shared/visual/` | `BossVisual` and `BossStats` |
| `src/bosses/shared/model/` | `MechaParts`: the armor plates, joints, cables, thrusters, and hands the boss models are built from |
| `src/bosses/shared/animation/` | `MechaGait`, the jointed legs and walk of the standing mechs, and `spring.gd`, which gives a pose its weight (RELAY, ARCLIGHT) |
| `src/bosses/shared/hazards/` | What their attacks leave in the arena: zones, beams, blasts, waves, runners and warning flares |
| `src/bosses/shared/encounter/` | The gate, warning, health panel and `BossCatalog` |
| `gamedata/bosses/<boss>/` | Its values |
| `gamedata/bosses/shared/encounter/` | Which boss waits in each stage (`units.csv`) and Stage 00's arena |

A boss is an `EnemyVisual` driven by a `Boss`, which extends `Enemy`: the animation states, materials, death effects and projectiles are the ones in [Enemy internals](../enemies/shared/technical.md). Their shells take the boss [finish](../enemies/shared/technical.md#finish): more wear than enemies, faint corrupted veins and an edge light.

What a `BossVisual` model keeps hidden, such as an attack's beam, is left out when it comes apart.
