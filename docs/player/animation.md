# Animation

| State | What Hope does |
| --- | --- |
| Idle | Relaxed guard, breathing and looking around |
| Run | Two step cycle with a flight phase; arms and torso counter the legs |
| Air | Tucked while rising, open while falling; sinks on landing, harder the faster the fall |
| Dash | Low lunge with the arms swept back |
| Wall | Braced against the wall, one hand up |

The firing pose layers over every movement state. The arm locks onto the horizontal aim at release, then the elbow bends and the torso absorbs recoil according to charge level. The forearm compensates to keep the barrel level. The torn cloth swings on springs.

The [arm cannon](weapon.md) charges an orb while Hope holds her aim. In `animation.csv`, `charge_delay` keeps the orb hidden on a tap and `scan_period` sets the time between sweeps of light along the arm.

Legs use inverse kinematics: poses say where the ankles go and the knees bend to reach. States cross fade.

Values: `gamedata/player/visual/animation.csv`. Poses: `src/player/visual/animation/hope_poses.gd`.
