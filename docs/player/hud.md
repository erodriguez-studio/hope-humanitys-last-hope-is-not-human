# HUD

The top left of a stage shows H.O.P.E's avatar and a health bar of slanted segments, orange when a quarter or less is left. Code: `src/player/hud/`. A boss has its own panel, mirrored and in red (`src/stages/boss/boss_health_bar.gd`).

The bar always has the same size, 24 segments, and fills with the share of `max_health` (`gamedata/player/health/health.csv`) that is left, rounded up. At zero H.O.P.E returns to the last checkpoint with full health. After a hit there are `invulnerable_time` seconds without damage.

The HUD loads `src/player/hud/hope_avatar.png` as a square texture with mipmaps. The frame clips two corners and shares a backing with the name and health bar.
