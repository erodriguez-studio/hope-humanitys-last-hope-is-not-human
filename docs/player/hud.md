# HUD

The top left of a stage shows H.O.P.E's avatar and a health bar of slanted segments, orange when a quarter or less is left. Code: `src/player/hud/`. A boss has its own panel, mirrored and in red (`src/bosses/shared/encounter/boss_health_bar.gd`).

The bar always has the same size, 24 segments, and fills with the share of the maximum health (`gamedata/player/health/health.csv`, or the [Life chip](chips/life.md)'s) that is left, rounded up. At zero H.O.P.E returns to the last checkpoint with full health. What a hit does is in [Hit](hit/hit.md).

With the [Hyperbeam chip](chips/hyperbeam.md) the panel grows a little to hold its charge under the health, as a lower, continuous slanted bar in pink, with no text: it empties as a beam is fired, fills smoothly from empty over the wait and turns bright once ready.

The HUD loads `src/player/hud/hope_avatar.png` as a square texture with mipmaps. The frame clips two corners and shares a backing with the name and health bar.
