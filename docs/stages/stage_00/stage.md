# Stage 00: Dead Signal (ruined city)

Blocks and camera limits are listed in `scenes/stages/stage_00/stage_00.gd`, checkpoints in `gamedata/stages/checkpoints/stage_00.csv`. The story is in [the narrative](narrative.md).

A mostly linear route to the right, about 24 screens (one screen is about 14.6 units wide at 16:9).

| Section | X | Contents |
| --- | --- | --- |
| A. Warehouse | -6 to 21 | Opening, flat |
| B. Street | 21 to 126 | Pits |
| C. Metro | 126 to 189 | Descent, pits, stairs back up |
| D. Street, second part | 189 to 309 | Pits |
| E. Sewers | 309 to 338 | Road down underground, room for LANDCRUSHER, road up and out |
| F. City | 338 to 348 | Back outside, the communications station and goal |

Solid blocks close both ends and are too high to jump. The start does not allow wall jumps; the far end and the boss gate can be climbed, under an unseen lid over the arena. At the start the solid is unseen, the road simply carrying on past it; the end is the security wall of the station, with a shut blast gate beside it that faces the camera (`src/stages/landmarks/perimeter_wall/`).

Falling returns Hope to the last checkpoint. Seventeen enemies (Workers, Watchers and Turrets) are placed by `gamedata/stages/enemies/stage_00.csv`; one Turret is fixed to the climbing ceiling over the stairs out of the metro, and the sewers have two Workers. The station interior is not built yet.

## Boss

The way out of the sewers is a metal gate: a pylon behind the route, a winch header that meets the roof and a blast door that drops. Once Hope is past it, it shuts behind her, the WARNING banner identifies the incoming unit between moving hazard stripes. It opens and retracts over `warning_time` alongside the alarm (`src/stages/boss/audio/warning.wav`, level `warning_volume_db`), LANDCRUSHER drops in and its health bar fills in the top right corner; the camera then pulls back and holds on the arena, which a tall barred fence with braced pylons and the station's name plate closes behind, with the relay building and its giant satellite dish showing through (`src/stages/boss/`, `gamedata/stages/boss/stage_00.csv`). Then it [fights](../../enemies/landcrusher.md): destroying it wins the stage, and dying opens the gate and restarts the encounter. `tests/stages/boss.tscn -- <folder>` saves screenshots of the entrance.

Each zone has its own backdrop, cutting over the previous one with a hard edge, with no fade: city (A, B, and behind the metro entrance), night street (D) and city again (F). The metro (C) and the sewers (E) have no painted backdrop: a wall of their own (`src/stages/wall/`, `gamedata/stages/wall/stage_00.csv`) closes it behind the platform up to the ceiling, or, where `top` is set, up to the street over an entrance shaft (the metro's and the sewers'), with a guard rail along it. Every change of backdrop starts flush with something solid: the roof of an underground zone (the collapsed building over the metro, a block over the sewers) or the `mass_*` pieces in the decoration CSV (`src/stages/decoration/divider/`, finished by `src/stages/ceiling/`), which also close the shafts under the street so no sky shows below ground. The sewers are left up a ramp (`ROAD_UP`) that comes out through the boss's gate. The entrances are the exception: the road goes down towards the sewers (`ROAD_DOWN`), left broken, since before it the road turns to the back and passes behind the ruined building, as before the metro (`SEWER_TURN`), both streets end in a slightly slanted drop (`SLOPES` in the stage script) with the city behind it, and the sewers are entered past a deep brick pier that carries the springing of an arch, with a drain pipe and a grate stuck open behind the route (`src/stages/decoration/sewers/`). Before the metro the road turns left, to the back, and leaves over a raised stretch that turns right and passes behind the ruined building (`src/stages/decoration/street/branch_road/`); the ground ahead of the turn is broken off along the curve, a step down into rubble. Out of the metro the road comes in the same way, from the back and onto the route. At the metro, past the gap, the ledge has the warehouse's floor and ends at the collapsed building: its end wall, turned across the road toward Hope, holds a wide concrete doorway to the parking garage, the roll-up door jammed askew, under NO ENTRY and red lamps (`src/stages/decoration/parking/`). Snapped slabs hang under the ledge and a barrier blocks the doorway: a way that is visibly closed. Under it, at the foot of the drop, the track ends at a derailed car run into it, in front of the open station wall, one whole car like the others, knocked askew (`src/stages/decoration/metro/track_end/`). New zone connections follow the same rule (`src/stages/backgrounds/`). `gamedata/stages/backgrounds/stage_00.csv` sets where each starts, the depth of that edge and its file in `scenes/stages/stage_00/backgrounds/`:

| Zones | File | Scene |
| --- | --- | --- |
| A, B, F | `a_b_city.png` | Moonlit city and relay tower |
| D | `d_street.png` | Collapsed high-rises and a broken expressway |

The SVG for D remains as a layout reference. All sections take place at night.

To replace a backdrop, add the new image (1914×822) there and change its `file` in the CSV. Keep the focal content in the upper two thirds; the ground covers the rest. 

Scenery behind the route (buildings, ruins, street lamps, lit signs and antennas) is placed in `gamedata/stages/decoration/stage_00.csv` and built by `src/stages/decoration/`, with no collision. Each section has its own pieces, one folder per zone:

Scenery is modelled from bevelled parts, painted to match the backdrops, outlined, lit by the lamps around it and grounded by a contact shadow (`src/stages/decoration/kit/`). `gamedata/stages/decoration/look/stage_00.csv` tunes the outline, grime, haze, lamp light, the patch each lamp leaves on the road and shadows; `gamedata/stages/decoration/posters/stage_00.csv` holds the text of each billboard.

| Section | Own scenery |
| --- | --- |
| A (`yard/`) | Chain link fence, crates and drums |
| A, B, D (`street/`) | Abandoned cars, barriers, rubble, street lamps, traffic lights, billboards, antennas, utility poles |
| C (`metro/`) | Columns, stranded trains, cable runs, benches, abandoned luggage |
| E (`sewers/`) | Barred outfalls, pipe runs, a ladder to a hatch, a valve recess, an overflow, caged lamps, and the sign and handrail of the way out |
| F (`station/`) | Giant satellite dish on a lattice mast, over a relay building with lit windows, rooftop plant and aerials |

Camera framing (distance, field of view, offsets and follow speed) is in `gamedata/stages/camera/camera.csv`.

Every walkable block has the floor of its zone (`src/stages/floor/`, one folder per kind), with no collision of its own. It is flat: nothing sticks out of it. `gamedata/stages/floor/stage_00.csv` sets where each zone starts, its surface, face and detail colors and its `depth`: the ground is drawn at least that far down, so falling into a pit never shows the underside of a block.

| Section | Floor |
| --- | --- |
| A | The same street as B, from the start. The warehouse yard finish (poured slabs with drain grates and a painted hazard edge) is left only on the ledge at the parking access |
| B, D | Patched asphalt with potholes and manholes, broken sidewalk; the face is a road cut down to bedrock, with something different buried along each stretch |
| C | Tiled platform with a painted safety strip, ballast behind and concrete panels on the face |
| E | Wet flagstones with puddles, a water channel along the back wall and mossy bricks; the climb out is ridged concrete on big stone blocks |
| F | Station pavers; from the side, an edge beam with guide lights, cable trays and service bays |

The underground zones have their own ceiling (`src/stages/ceiling/`, `gamedata/stages/ceiling/stage_00.csv`), also flat and without collision, and as deep as the ground behind the route. The metro track runs the whole station: the stairs out are only as deep as the platform, and the track goes on behind them. At each way out the ceiling climbs, solid, with the ramp under it (`CEILING_RAMPS` in the stage script). Over the climbing part there is no building, only plain concrete: the slope would cut its windows off above the ground. The walls that close the shafts (`mass_*`) share its finish.

| Section | Ceiling |
| --- | --- |
| C | Concrete panels with flush light strips; from the side, the ground over the station and the collapsed building on it |
| E | Old bricks with moss; from the side, the stone lintel and one plain concrete wall above it, with no building |

Fine, cool-toned dust drifts in gentle currents behind the front edge of the terrain (`src/stages/atmosphere/`, values in `gamedata/stages/atmosphere/stage_00.csv`).

The background music is `scenes/stages/stage_00/music.ogg`, looping (`src/stages/music/`); its volume is in `gamedata/stages/music/stage_00.csv`. When the gate shuts before the boss it fades out, and `boss_music.ogg` fades in with the WARNING and loops; the same CSV sets its volume and both fade times.

## Opening

The abandoned Warehouse 07 stands behind the road, facing the camera (`src/stages/landmarks/warehouse/`, reserved for more story), with the road carrying on past the start, where an unseen wall stops Hope and the camera goes back no further than the warehouse centred; a building stands on each side of it, with crates and drums at its foot. Under the stage name its door rolls up, Hope walks out toward the camera and turns to the route as it shuts behind; then READY blinks and control is given. Enemies wait until then (`src/stages/intro/`, timing in `gamedata/stages/intro/stage_00.csv`).

The backdrops are flat images; everything in front of them is solid: scenery has real depth and stands on ground that continues behind the route. Pieces not yet rebuilt are still shaded per face (`src/shared/rendering/facet.gdshader`).

The way into the metro and out of it is a concrete jamb behind the route under a header that meets the roof (`src/stages/decoration/portal/`), with its sign flat to the camera. Nothing of it stands in front of Hope.
