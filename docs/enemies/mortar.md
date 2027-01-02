# Mortar

An artillery arachnid in metallic red and steel: a small thorax with a cluster of eyes, clicking fangs and feelers, a pinched waist, a teardrop abdomen with an hourglass on its flanks, eight thin legs with high knees, and a long launcher on its back with its rounds clipped to the breech. Wider than a [Worker](worker.md), clearly smaller than [LANDCRUSHER](../bosses/landcrusher.md).

It lobs bombs in an arc at where Hope stands. The spot is taken as the bomb leaves and a reticle marks it on the floor while the bomb whistles down; the blast hurts around it. It cannot hit what is right under it and backs off to get its range back. It never flinches. While it reloads, its abdomen opens, a core rod rises out of it and every hit does more damage.

Its steps, the launcher rising, the shot, the falling shell, the blast, the reload and its collapse are heard (`src/enemies/mortar/audio/`, generated on ElevenLabs; volumes in `gamedata/enemies/mortar/audio.csv`).

| Animation | What it does |
| --- | --- |
| Move | Scuttles, four legs at a time |
| Attack | Braces, raises the launcher, fires with recoil and opens its back to reload |
| Death | The front legs give way, then the rear ones, and it blows apart |

Model: `src/enemies/mortar/`. Values: `gamedata/enemies/mortar/mortar.csv`. The small spiders of [RELAY](../bosses/relay.md) wear its body without the launcher (`MortarModel.build`, not `armed`), in that boss's colors.

| Value | Meaning |
| --- | --- |
| `move_speed` | Walking speed |
| `min_range` | Closer than this is its blind spot; it backs away |
| `hold_range` | It advances when Hope is further than this |
| `aim_windup`, `fire_recover`, `reload_time` | Warning, recoil and time with the back open |
| `bomb_time`, `bomb_damage`, `blast_radius` | Flight of a bomb, its damage and how far the blast reaches |
| `open_damage` | Damage multiplier while its back is open |
| `attack_cooldown` | Pause between bombs |
