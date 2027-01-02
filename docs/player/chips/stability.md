# Stability chip

Run speed, jump height and dash speed take the values of `stability_run`, `stability_jump` and `stability_dash` in place of `run_speed`, `jump_height` and `dash_speed` (`gamedata/player/movement/movement.csv`); jump speed and dash distance rise with them, and the jump keeps its time in the air. Knockback takes `stability_push` and `stability_lift` in place of `knockback_push` and `knockback_lift` (`gamedata/player/hit/hit.csv`). It has no effect of its own: the dash looks as usual.

Values: `gamedata/player/chips/overrides.csv`.
