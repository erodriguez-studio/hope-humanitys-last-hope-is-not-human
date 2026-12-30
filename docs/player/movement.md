# Movement

Run, variable jump, dash, wall slide and wall jump, locked to the Z = 0 plane (`src/player/player.gd`). Buttons are in [Controls](../game/controls.md).

Values: `gamedata/player/movement/movement.csv`.

Bodies in the `no_wall_jump` group (the ends of a stage) cannot be wall slid or wall jumped.

## Footsteps

Every running step sounds: two takes alternate with each foot, with a slight change of pitch (`src/player/audio/footsteps/`). Volume and pitch variation are in `gamedata/player/audio/footsteps.csv`.

## Dash sound

A short thruster burst plays as a dash starts, on the ground or in the air (`src/player/audio/dash/`). Its volume is in `gamedata/player/audio/dash.csv`.

## Dust

Each running step lifts a subtle puff of sand and a few grains, and starting a dash on the ground lifts a slightly bigger one (`src/player/effects/dust/`). The puffs stay where they were kicked: no trail follows Hope. Amounts, sizes and opacity are in `gamedata/player/effects/dust.csv`.
