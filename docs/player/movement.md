# Movement

Run, variable jump, dash, wall slide and wall jump, locked to the Z = 0 plane (`src/player/player.gd`). Buttons are in [Controls](../game/controls.md).

Values: `gamedata/player/movement/movement.csv`. The [Stability](chips/stability.md) and [Phase](chips/phase.md) chips make these faster and change the dash.

Bodies in the `no_wall_jump` group (the ends of a stage) cannot be wall slid or wall jumped.

## Dash crouch

While she dashes, on the ground or in the air, Hope crouches and is shorter to shots and beams (`dash_height`), so high ones pass over her: the level rounds of the [Blaster](../enemies/blaster.md) and the [Warden](../enemies/warden.md) among them. Walls, floors and contact damage still count her standing. How deep the pose goes is `dash_hips` and `dash_lean` in `gamedata/player/visual/animation.csv`.

## Thrusters

Small flames under Hope's heels (`src/player/effects/thrusters/`):

| When | What burns |
| --- | --- |
| Jump, from the ground or off a wall | Both, while she rises; out at the top, or at once on a hit |
| Dash on the ground | The rear foot |
| Dash in the air | Both, pointing back |
| [Hyperbeam](chips/hyperbeam.md) fired in the air | Both, for as long as it lasts |

They are only visual: no movement changes. Size, flicker and fade are in `gamedata/player/effects/thrusters.csv`, and the color is the `light` of Hope's palette.

## Footsteps

Every running step sounds: two takes alternate with each foot, with a slight change of pitch (`src/player/audio/footsteps/`). Volume and pitch variation are in `gamedata/player/audio/footsteps.csv`.

## Dash sound

A short thruster burst plays as a dash starts, on the ground or in the air (`src/player/audio/dash/`). Its volume is in `gamedata/player/audio/dash.csv`.

## Dust

Each running step lifts a subtle puff of sand and a few grains, and starting a dash on the ground lifts a slightly bigger one (`src/player/effects/dust/`). The puffs stay where they were kicked: no trail follows Hope. Amounts, sizes and opacity are in `gamedata/player/effects/dust.csv`.
