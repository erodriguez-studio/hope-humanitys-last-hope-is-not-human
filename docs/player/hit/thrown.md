# Thrown

What happens when an attack flings H.O.P.E with a push of its own (`Player.throw_back`) instead of the knockback of a [hit](hit.md). The attack gives the speed sideways and up from its own CSV; no chip changes them.

1. She turns to face what hit her and flies off backward. Her input does nothing until the slide ends, and the cannon keeps the charge it had.
2. She lands on one knee with the free hand on the floor, raising dust, and slides until she stops.
3. She stays down for a moment and gets up. Moving, jumping, dashing or firing the Hyperbeam gets her up at once; she can shoot from the floor.

Another hit, a grab or the end of the fight cuts it short.

| Value | What it sets |
| --- | --- |
| `slide_time` | Seconds she slides, without input |
| `kneel_time` | Seconds she stays down after that |
| `rise_time` | Seconds getting up takes |

Values: `gamedata/player/hit/thrown/thrown.csv`. Code: `src/player/hit/thrown/`. Pose: `src/player/visual/animation/thrown/thrown_pose.gd`.

Used by the charge and the leap of [LANDCRUSHER](../../bosses/landcrusher.md).
