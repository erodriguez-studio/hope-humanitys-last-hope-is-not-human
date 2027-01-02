# Animation

| State | What Hope does |
| --- | --- |
| Idle | Relaxed guard, breathing and looking around |
| Run | Two step cycle with a flight phase; arms and torso counter the legs |
| Air | Tucked while rising, open while falling; sinks on landing, harder the faster the fall |
| Dash | Deep crouched lunge with the arms swept back, [low enough for high shots to pass over](movement.md#dash-crouch); in the air both feet trail behind |
| Wall | Braced against the wall, one hand up |
| Victory | Salutes with the cannon after destroying a boss ([victory](victory.md)) |
| Held | Caught by something that lifts her: arms pinned down against the body, legs stretched and stiff, the head thrashing from side to side (`held_rate`, `held_turn`) |
| Thrown | Flung backward with her limbs trailing, she lands sliding on one knee with the free hand on the floor, lifts her head and gets up ([thrown](hit/thrown.md)) |

While the [Hyperbeam](chips/hyperbeam.md) fires, the free hand holds the cannon forearm and the blast throws Hope's body back as she trembles, harder as the beam grows; on the ground she also bends her knees with the front foot forward, and in the air her legs swing under her (`brace_crouch`, `brace_lean`, `brace_shake`).

The firing pose layers over every movement state. The arm locks onto the horizontal aim at release, then the elbow bends and the torso absorbs recoil according to charge level. The forearm compensates to keep the barrel level. The torn cloth swings on springs.

For the [arm cannon](weapon.md), in `animation.csv`, `charge_delay` keeps the orb hidden on a tap and `scan_period` sets the time between sweeps of light along the arm.

Legs use inverse kinematics: poses say where the ankles go and the knees bend to reach. States cross fade.

Values: `gamedata/player/visual/animation.csv`. Poses: `src/player/visual/animation/hope_poses.gd`; Victory, Held and Thrown have a folder each beside it.
