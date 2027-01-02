# Life chip

- Maximum health goes from `max_health` (`gamedata/player/health/health.csv`) to `life_health` segments. Lives stay at `lives`.
- After `delay` seconds standing still on the ground she regains `regen_share` of her maximum a second, with green particles that rise off her body and follow its pose.
- An item she can use, within `magnet_radius` metres and with no wall between, is drawn to her. It drifts back if she leaves.

Code: `src/player/chips/life/`. Values: `gamedata/player/chips/life/life.csv`; the health in `overrides.csv`.
