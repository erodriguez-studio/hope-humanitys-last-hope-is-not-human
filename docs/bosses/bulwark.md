# BULWARK

The boss of [Stage 06](../stages/stage_06/stage.md): a siege mech in olive plate behind a tower shield, with a mortar on its back and a spiked fist.

It is in the [model viewer](../menus/model_viewer.md). Destroying it gives the Defense [chip](../player/upgrade_chips.md).

## Fight

It has `health` points (`gamedata/bosses/bulwark/bulwark.csv`) and never flinches. While its shield is up, shots from the front bounce off with a clang unless they are fully charged. It takes `turn_time` to turn around, so getting behind it opens its back. `size` scales its model, the box that hurts and the reach of its shield (`bash_*` and the charge's shove; 1 is as modeled).

| Attack | When | What it does | How to answer it |
| --- | --- | --- | --- |
| Bash | Hope is within `bash_range` | Drives the shield forward and throws Hope back | Back off or jump, then shoot while the shield is down |
| Charge | Hope is farther away | Rushes behind the shield to the far wall and stays stunned there | Jump over it and shoot during the stun |
| Mortar | Either | Lowers the shield and lobs shells onto marked spots | Keep moving and shoot: the shield is down |

## Death

The shield comes loose and falls, the knees give way, the shells in its magazine cook off and it blows apart.

## Sounds

It has none of its own yet. Bounced shots use the Warden's clang, and its blasts the shared explosion.

## Values and files

`gamedata/bosses/bulwark/bulwark.csv`. Code in `src/bosses/bulwark/`: `bulwark.gd` is the fight, `model/`, `animation/` and `effects/` (the shell) the rest.
