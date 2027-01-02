# Phase chip

- A dash deals `contact_damage` to each enemy it runs through, once per dash, with faint light blue lightning on the enemy's upper chest.
- An enemy hurt by a dash is immune to dash damage for `immunity` seconds, so quick dashes cannot melt it.
- A hit during a dash does its damage but neither throws her back nor ends the dash. She is not invulnerable, and pushes do not move her either.
- She leans further into the dash (`dash_hunch`, in radians).

Code: `src/player/chips/phase/`. Values: `gamedata/player/chips/phase/phase.csv`.
