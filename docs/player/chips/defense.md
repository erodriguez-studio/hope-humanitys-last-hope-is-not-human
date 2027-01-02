# Defense chip

Every hit is multiplied by `defense_taken` (`gamedata/player/chips/overrides.csv`). When the shield is charged it also takes `shield_absorb` of what is left and then needs `shield_cooldown` seconds: a lattice of hexagons wraps Hope from the side struck (`src/player/chips/barrier/`); nothing else is drawn. While it recharges there is no effect to see. Less than one segment of damage is added to the next hit; knockback and invulnerability are as in any [hit](../hit/hit.md).

Values: `gamedata/player/chips/defense/defense.csv`.
