# Hit

What happens to H.O.P.E when something hurts her, besides the damage. A blow that does damage turns her white for a moment (`HitFlash`, as it does the enemies); then she blinks in and out while she cannot be hurt again. Values in `gamedata/player/hit/hit.csv`.

| Column | What it sets |
| --- | --- |
| `invulnerable_time` | Seconds without damage after a hit |
| `knockback_push` | Speed she is thrown sideways, away from what hit her |
| `knockback_lift` | Speed she is thrown up |
| `knockback_lock` | Seconds her input is ignored |
| `damage_taken` | Share of an enemy's damage that reaches her |

Grabs and charges move her by their own enemy's values, and no chip changes those. An attack with a push of its own calls `Player.throw_back` after its hit lands, with values from its CSV, and she is [thrown](thrown.md). For every other hit, the Stability and Defense chips change these (see [Upgrade Chips](../upgrade_chips.md)).
