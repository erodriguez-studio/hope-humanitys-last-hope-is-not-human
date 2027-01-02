# DESPAIR

The boss of [Stage 10](../stages/stage_10/stage.md): another H.O.P.E unit, infected by the network and named for Hope's opposite. It is Hope's own in-game model (helmet, arm cannon, hand, boots, without her torn cloth) and moves as she does, painted dark, with its lights and shots in fuchsia.

Veins of corrupted energy climb its left side. Its left shoulder is the mirror image of its right one.

It is in the [model viewer](../menus/model_viewer.md) with Buster, Big shot, Fist strike and Dash punch. It gives no chip.

## Fight

It has `health` points and follows the [common rhythm](bosses.md#fights). It has Hope's [arm cannon](../player/weapon.md) and jump, and blows of its own with its free hand, which it clenches into a fist that Hope does not have. It never dashes just to move: its only dash is the Dash punch. Its shots look and sound as hers, fly level and break on her or on a wall. As a boss it does not charge: it throws Hope's plain shot and her full charged one straight away, the plain one most often.

| Attack | What it does | How to answer it |
| --- | --- | --- |
| Buster | `buster_count` plain shots, `buster_interval` apart | Jump them |
| Big shot | One big shot | Jump it |
| Fist strike | Only with her within `fist_reach`: standing where it is, chambers its free fist at the hip as its veins blaze and throws a straight karate punch (`fist_damage`, its hardest blow: it is dangerous to stay close) | Step back, or jump |
| Dash punch | Chambers its fist and dashes to `dash_past` beyond Hope behind the outstretched arm, which hits her mid dash (`dash_punch_damage`) | Jump over it |

While Hope climbs a wall (still counted for `climb_memory` after she leaves it), it only uses Buster or Big shot, and jumps to her height (`counter_rise_speed`) to throw them.

## Death

The blow throws it back, it drops to a knee as the virus twitches through it and at `break_time` comes apart: its pieces drop, lie on the floor and shrink away.

## Sounds

Its shots use Hope's (`src/player/audio/shots/`).

## Values and files

`gamedata/bosses/despair/despair.csv`, where `size` is its height next to Hope's (1 is the same); its colors are the `despair_*` rows of `gamedata/enemies/shared/palette.csv`. Code in `src/bosses/despair/`: `despair.gd` is the fight, and `despair_visual.gd` with `model/`, `animation/` and `effects/` its looks. The body is `HopeVisual` repainted, so a change to Hope's model or animation changes DESPAIR too.
