# CHORUS, final form

What comes out of [CHORUS](chorus.md) once its head is destroyed, in the central core of [Stage 11](../stages/stage_11/stage.md): a slim, tall machine with a buster for a right arm, a saber in its left hand, a gem of corrupted energy on its chest and three orbs that circle it. The concept it follows is `src/bosses/chorus_final/reference/chorus_final_concept.png`.

It is in the [model viewer](../menus/model_viewer.md) with its idle, its move, its seven attacks and its death. It gives no chip.

## Arriving

Destroying the head changes the room behind a white flash (`src/stages/arena/core/`, `gamedata/stages/arena/core/core.csv`). Hope gets all her health back and stands in the shut arena; the warning runs and the final form glides down (`arrival_height`, `arrival_time`). Falling to it starts this fight again, from the warning. The stage ends once it is destroyed.

The debug menu of Stage 11 has a [Final form](../debug/debug_menu.md) tab that goes straight to it. The [Lab](../debug/lab.md) also fights it, in its Bosses tab.

## Fight

It has `health` points (`gamedata/bosses/chorus_final/chorus_final.csv`) and follows the [common rhythm](bosses.md#fights). `size` scales its model, the box that hurts and the reach and heights of its blade (`saber_*`, `lunge_*`, `thrust_*`; 1 is as modeled). It has its own movement: it glides to stay between `keep_distance` and `far_distance` from Hope (`walk_speed`). It uses the saber and the ghost thrust when she is within `saber_range`, and the wave, the orbs and the buster from farther out; the lunge from anywhere. After `cannon_every` other attacks comes the core cannon.

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Saber slash | Marks the floor ahead and cuts down to `saber_reach`, up to `saber_height` | Dash away |
| Lunge | Rushes point first to `lunge_past` beyond Hope (`charge_speed`), the blade reaching `lunge_reach` | Jump over it |
| Floor wave | From the end across from Hope, a wave from its saber runs the whole floor, growing from `wave_low` to `wave_high` | Jump it |
| Orb burst | `orb_burst_shots` rays, one per orb, each aimed where Hope is at that moment; it burns `ray_warn` later | Keep moving |
| Buster | Keeps its distance and shoots `buster_shots` big rounds, aimed at Hope until just before each leaves (`aim_lock`) | Move once it has aimed |
| Core cannon | Takes the middle of the room and sends a beam from its chest once round it, like the hand of a clock (`core_cannon_interval`) | Jump its end as it comes by |
| Ghost thrust | Vanishes, comes out `ghost_behind` from Hope's back and thrusts `thrust_reach` ahead | Dash away or jump |

- The clock's beam only burns at its end, the last `clock_bite` before the floor, wall or roof it meets. It turns away from Hope first, so it reaches her side last.
- While the core cannon is out a shield turns everything away: no weapon or chip hurts it.
- Vanished, it can be neither hit nor touched.
- If a wall is behind Hope, the ghost comes out in front of her.

## Death

Its light lifts it off the floor, the orbs whirl in and burst one by one, and rings and rays of light break out of the gem until it comes apart (`blast_time`).

## Sounds

In `src/bosses/chorus_final/audio/`, generated with ElevenLabs and normalized to the game's base: its arrival, a step as it lands, each attack's warning and blow, the cannon's loop and its death. Their levels are in `gamedata/bosses/chorus_final/audio.csv`. The music is the boss track every fight uses.

## Values and files

`gamedata/bosses/chorus_final/chorus_final.csv`; its colors are the `chorus_final_*` rows of `gamedata/enemies/shared/palette.csv`. Code in `src/bosses/chorus_final/`: `chorus_final.gd` is the fight, and `chorus_final_visual.gd` with `model/`, `materials/`, `animation/` and `effects/` its looks.
