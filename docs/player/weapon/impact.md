# Shot impacts

A shot that lands on an enemy or breaks against a wall (`src/player/weapon/effects/impact/`) is built from layers, so it has depth instead of reading as a flat drawing:

| Layer | What it does |
| --- | --- |
| Flash | White-hot heart, ragged flames that tear apart, uneven rays and a lens streak |
| Ring | A thin pressure wave tilted in space; off a wall it lies against the face |
| Sparks | Streaks thrown out in 3D on falling arcs, stretched along their flight |
| Shards | Tumbling solid chips: metal off an enemy, grit off a wall |
| Smoke | Rounded puffs, tinted by the plasma while it burns |
| Light | A short flash of the shot's color on the floor around it |

Off an enemy the spray goes all round; off a wall it is thrown back toward the shooter. The color is the shot's (`gamedata/player/weapon/shots.csv`). `gamedata/player/weapon/impact/impact.csv` has one row per shot level: `size` (width of the flash in metres), `duration` (seconds of the flash; smoke and shards last a little longer), `sparks`, `spark_speed`, `chips`, `smoke`, `light_energy` and `light_range`.

To review it, `tests/player/weapon/impact/capture.tscn -- <existing folder>` (run with `--fixed-fps 60`) saves all three levels and a wall hit at several moments.
