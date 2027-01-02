# CUSTODIAN

The boss of [Stage 08](../stages/stage_08/stage.md): the keeper of containment, tall, in dark, olive and bronze plate, with the roots it was guarding grown all over it.

![Concept](../../src/bosses/custodian/reference/custodian_concept.png)

A helmet with a red visor and a bronze halo, a collar of fins, a square bronze frame around an amber core, marked pauldrons with moss, lantern forearms ending in two hooks and an injector spike, and a long bronze tabard. Two great boughs arch from its back and roots wind round its right arm and left leg.

It is in the [model viewer](../menus/model_viewer.md) with Inject, Capsule and Roots. Destroying it gives the Sentinel [chip](../player/upgrade_chips.md).

## Fight

It has `health` points (`gamedata/bosses/custodian/custodian.csv`) and follows the [common rhythm](bosses.md#fights). `size` scales its model and the box that hurts (1 is as modeled).

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Inject | Only when Hope is within `inject_range`: marks the floor ahead and lunges with its injectors | Back off or jump |
| Capsule | Lobs a capsule onto Hope's spot that bursts and lets out a [Worker](../enemies/worker.md) (`worker_max` at once) | Leave the mark, then shoot the Worker |
| Roots | `root_count` roots break up one after another where Hope stands, marked for `root_warn` | Keep moving |

## Death

The core shatters, it sags to its knees and the growth withers before it blows apart.

## Sounds

It has none of its own yet. Its blasts are the shared explosion.

## Values and files

`gamedata/bosses/custodian/custodian.csv`; its colors are the `custodian_*` rows of `gamedata/enemies/shared/palette.csv`. Code in `src/bosses/custodian/`: `custodian_visual.gd`, with `model/` and `animation/`.
