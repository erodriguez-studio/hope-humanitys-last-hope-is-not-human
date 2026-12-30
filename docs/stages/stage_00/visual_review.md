# Dead Signal visual review

## Status

2026-12-30 · Godot 4.8 stable · HOPE 0.1.0 · local baseline `aa71d6c`

The review covers A to F and the boss arena. It was approved on 2026-12-30, including the two questions under [Approved](#approved). All six zones are done (see [Progress](#progress)). Work in order from A through F. For each zone, compare the same views before and after, including both neighboring transitions. Correct leaks, unsupported objects, broken joins and unreadable signs before running the headless playthrough and committing locally. Record the comparison, test and commit here.

Keep collision, camera, characters, encounter behavior and placement unchanged. Keep the play surfaces flat. Keep scenery clear of the movement plane, shots and jump edges. A pit must still read as a pit even if the view behind it is closed.

## Reproducing the review

The baseline PNGs are outside the repository: `~/Pictures/HOPE/stage_00/aa71d6c-full/tour/` (130 views) and `~/Pictures/HOPE/stage_00/aa71d6c/boss/` (4 shots). Use a fresh directory for each pass.

```sh
godot=/Applications/Godot.app/Contents/MacOS/Godot
out="$HOME/Pictures/HOPE/stage_00/$(git rev-parse --short HEAD)-review"
mkdir -p "$out/tour" "$out/boss"
"$godot" --audio-driver Dummy --fixed-fps 12 --path . res://tests/stages/tour.tscn -- "$out/tour"
"$godot" --audio-driver Dummy --path . res://tests/stages/boss.tscn -- "$out/boss"
"$godot" --headless --fixed-fps 60 --path . res://tests/stages/playthrough.tscn
```

The [tour CSV](../../../gamedata/stages/tour/stage_00.csv) gives the filename stem, camera X and reference Y before the normal height offset. It has 130 views. The largest horizontal step on the ground is 7 units across a 14.57-unit view at Z = 0. `_low` and `_fall` stops look into pits, the latter at the lowest height the camera reaches. `_jump` stops look from the top of a 2.6-unit jump through both underground zones and their entrances. Wall jumps higher than that are not sampled. The stops past X 352 inspect the station wall beyond the camera limit. Only the test camera moves along the route. The four boss shots check the actual arena framing.

The baseline bot reached the goal in 63.8 simulated seconds and both ends held. One run reported four leaked objects and two resources at shutdown. The verbose repeat passed cleanly.

## Findings by zone

Frame names refer to the tour unless marked as boss shots.

### A · Warehouse · X −6 to 21

- `x-06`, `x-03` — WAREHOUSE 07 faces the camera correctly. The side shutter reads as a flat panel under a projecting canopy. The facade has repeated ribs, rectangular rust marks and little separation between glass, boards and cladding.
- `x002`, `x008`, `x014` — The wreck has solid disc wheels and a square cab. The billboard contains two colored bars. Loose blocks, rebar and lamp bases have weak contact with the slab.
- `x018`, `x020_low`, `x021` — The leaning signal ends beyond the yard lip. Falling exposes the flat undersides of both slabs against the skyline.

### B · First street · X 21 to 126

- `x040_low`, `x060_low`, `x099_low`, `x110_low`, `x120_low` — The road cut stops four units below the pavement. The city continues underneath it. At X 99 a dark building lines up with the middle of the gap.
- `x027` through `x105` — Repeated cars, evenly spaced window strips, thin barriers and identical lamp heads flatten the street. The signs at X 52 and 105 have placeholder bars. Ground light is weak relative to the bright fixtures. The same gravel and earth bands run beneath every block.
- `x110`–`x120` — A lamp, loose rubble, an antenna and a barrier overlap on the short island. The road ends in an untrimmed cut at the metro drop.

### C · Metro · X 126 to 189

- `x125`, `x127`, `x130_high` — The blocked tunnel sits on a thin shelf with an exposed underside and no visible braces. NO ENTRY narrows to a sliver. Sky is visible above the tunnel barrel and beneath the shelf.
- `x127_mid`, `x128_low`, `x130`, `x132_mid`, `x135`, `x141` — The slope begins at 126, but the back wall begins at 132. Skyline and bridge show through to the platform. The portal lacks a wall return and a connection to the roof. Its near leg hangs over the front edge. METRO turns edge-on.
- `x141`–`x175` — The X 150 service door opens over the 148–151 pit. Columns obscure CENTRAL LINE near X 138 and 174. Trains hide posters and part of the second door. Cable runs end abruptly. The cars lack rails, door detail and a convincing undercarriage.
- `x180`, `x184`, `x186_high`, `x188`, `x190` — The back of each rising tread is a thin projecting slab. The last portal leg hangs past the step. The roof cuts across EXIT, and the street earth meets the tiled platform without a retaining wall.
- `x132_jump`, `x138_jump` — From the top of a jump the city fills the whole gap left of the station, from platform to roof.
- `x144_jump`–`x184_jump` — Above the station the collapsed building is one large face with the same stains repeated. It fills the upper half of the view. `x180_jump` shows sky past the upper steps.

### D · Second street · X 189 to 309

- `x190`, `x192_jump`, `x196` — The metro roof and the EXIT portal stick out over the street with nothing above or beside them. EXIT is edge-on.
- `x196`–`x304` — Buildings are flat navy boxes with rows of identical panes, against painted high-rises. The bare floors of the `ruin` pieces read as shelves or tables on thin posts (`x209`, `x290`, `x300`).
- `x214`–`x290` — Billboards are two bars on a black panel. Rubble is a few tilted boxes with red sticks and hardly any contact shadow. Every car is the same model in two colors.
- `x210_low`, `x245_low`, `x280_low`, `x295_low` and their `_fall` views — The road cut is 12 units deep and fills most of the screen with the same speckled earth.
- `x196`–`x238` — 45 units with a single street lamp at each end.

### E · Sewers · X 309 to 338

- `x307`–`x316`, `x309_jump`–`x316_jump` — City and sky show between the earth slope and the sewer wall, behind, beside and above the arch. The brick mass above ends in a bare vertical edge and reads as a tower against the sky.
- `x309`–`x316` — The arch is a thin side-on strip that reaches neither wall nor roof. Its near pier hangs past the floor edge. Its blue lamps float as loose orbs.
- `x316`–`x329` — One wall bay repeats. The water line is a single wavy stroke. Each outfall ends on a flat white plate. Ladders are barely visible.
- `x327`–`x335` — Pipes and channel end in bare cuts. The ramp cuts through an outfall. Ramp, wall and roof share one brick, so the walking surface is hard to read.
- `x330`, `x330_jump`, `x333` — Sky and the moon show above the exit ramp, between the end of the back wall and the gate.

### F · Station and boss arena · X 338 to 358

- `x335`–`x344`, `x336_jump`, `x340_jump` — The gate posts are stacks of slabs with no frame tying them to the roof. From a jump, small loose segments continue above them.
- `x338`–`x352` — The fence bars are flat and thin. Its red lamps are spheres with no housing. The dish is a flat grey polygon with no visible mount.
- `x352`, `x355` — RESTRICTED turns edge-on. Two hazard plates in the gate frame sit tilted and detached.
- `x355`, `x358` — The perimeter wall is one bolted panel repeated, meeting the floor with a hard edge.
- `x344`–`x358`, boss `gate`, `warning`, `arrival`, `fight` — The floor face is a plain panel grid over the lower half of the screen.

## Causes to fix once

- Portals are two posts and a lintel. Nothing runs back from them to the wall at Z = −4.55.
- Back walls stop at an X with no side wall. Perspective then opens a slot beside the pieces in front (`x130`, `x312`, `x333`). Each entrance and exit needs a reveal with real depth, from the wall to the front edge.
- METRO, EXIT, NO ENTRY and RESTRICTED are deliberately turned 90° toward an arriving Hope, so the camera sees them edge-on.
- Scenery is single-color boxes on an unlit per-face shader. New silhouettes need surface variation too.
- [stage.md](stage.md) says the sewers are left through the same arch. The way out is the boss's gate.

## Approved

- Close the shafts under the B street, as D already does, visually only. A pit still reads as a pit, but the city no longer shows under the road.
- No fix above needs a change to collision, camera framing, enemies or pits.

## Progress

### Shared pieces (used by every zone)

- `src/stages/decoration/kit/`: scenery is built from bevelled parts merged per material (`Sculpt`), painted with moon tones, grime and rust, lit by nearby lamps, inked at the edges and grounded by contact shadows. Values in `gamedata/stages/decoration/look/`.
- New models for cars, barriers, rubble, street lamps (lit, dead, flickering), traffic lights, billboards with readable posters, antennas, buildings and ruins, so B and D already show them; their layout and ground are still to be reviewed.
- Ground is drawn as one body down to the `depth` of its zone (`gamedata/stages/floor/`), with no thin strip and no underside.
- The tour now forces each frame to render, since a covered window stopped drawing and hung it.

### A · Warehouse — done

- Warehouse rebuilt: corrugated sheet on a steel frame, windows, torn gable roof, name plate, painted warning, side shutter half open over a lit room, and the yard's ground running on under it.
- Yard: footing with poured panels, weep holes and buried pipes over earth and piers; drain grates and tyre tracks; fence, crates, drums and utility poles behind the route; billboard poster; traffic light and barrier moved back from the pit.
- Compared `x-06`, `x-03`, `x002`, `x008`, `x014`, `x018`, `x020_low`, `x020_fall` and `x021` with the baseline: no floating piece, no underside, every sign faces the camera. The city still shows through the pit, which is open air. The far wall of that pit belongs to the street and is reviewed with B.
- Playthrough: goal reached in 63.8 s, both ends hold.

### B · First street — done

- Ground: the road is patched, with potholes, manholes and broken sidewalk. Its cut shows layers that wander along the route, a different buried thing per stretch (storm drain, old footings, cable trench, vault, demolished slabs, water main) and bedrock, so deep pits read as one road cut and no two stretches match.
- Lamps: some dead, some failing; the live ones leave a warm patch on the road, which never overhangs a pit.
- Layout: utility lines, fences and freight break the repetition; the island at X 112 to 119 is uncluttered; two buildings no longer stand in pit gaps; a barrier closes the road before the metro drop.
- Buildings show fewer, uneven lit windows; antenna dishes are bowls seen from the side.
- Compared `x027`, `x052`, `x082`, `x099`, `x110`, `x115`, `x120`, `x040_low` and `x060_low` with the baseline: nothing floats and every billboard faces the camera. The city shows through the pits, which are open air.
- Playthrough: goal reached in 63.8 s, both ends hold.
- Left alone: the Turret's plain post is built by enemy placement, so it counts as enemy setup.

### C · Metro — done

- Entrance shaft: the station wall now starts at X 124 and reaches the street (`top` column of the wall list), with a coping and guard rail, so no sky shows below ground.
- Portals: a deep jamb from the wall to just behind the route and a header flush with the roof. The near post was removed, since it hid Hope and hung past the floor. METRO and EXIT are flat to the camera; EXIT sits low enough to clear the stair roof. The exit's street side is faced in concrete.
- Closed tunnel: the mouth now faces the camera, in a broken concrete front with NO ENTRY over it, and the ledge is braced from the building.
- Roof: seen from the side it is a cut through roof slab, backfill and street, with the gutted building on top.
- Station: rebuilt columns, train, cable runs, doors, name boards, lamps (the lit ones light the far platform) and posters with readable text; benches and luggage on solid ground; rails painted flat in the track bed. Columns and trains moved off the boards and doors; no door opens over a pit.
- Compared `x127`, `x130`, `x132_jump`, `x135`, `x169` and `x188` with the baseline, and checked every other stop from `x125` to `x190`: no sky below ground, nothing floating, every sign faces the camera.
- Playthrough: goal reached in 63.8 s, both ends hold.

### D · Second street — done

- Already showing the shared road cut, buildings, ruins, cars, rubble and billboards from A and B, and the new metro exit.
- Added lamps along the dim stretch (mostly failing or dead), fences, freight and a run of utility poles; no lamp crosses a billboard and no light patch overhangs a pit.
- Compared `x203`, `x227`, `x240`, `x257`, `x275` and `x290` with the baseline, and checked the other stops from `x192_jump` to `x304`.
- Playthrough: goal reached in 63.8 s, both ends hold.

### E · Sewers — done

- Entrance cut: a brick retaining wall from X 300 to 312 reaches the street, with coping and guard rail, so no city shows below ground.
- Arch: rebuilt as a deep brick pier behind the route carrying the springing of an arch up to the roof, with a drain pipe, a mounted lamp and a stuck grate. The near pier and the loose blue orbs are gone; nothing of it stands in front of Hope.
- Wall: brickwork with patches, gaps and an uneven tide mark. The repeated bays gave way to fittings placed one by one in the decoration list: two outfalls, pipes that turn up into the roof, a ladder to a hatch, a valve recess, an overflow, caged lamps that light the floor, and the handrail and sign of the way out. Nothing on the wall is cut by the ramp.
- Floor: the channel is painted along the back wall instead of a raised box; the ramp has ridges, kerbs and larger blocks, so it reads apart from the roof and wall.
- Roof: as deep as the ground behind the route; from the side it is a cut through lintel, fill and street with a ruined brick building on top, shared with the metro (`src/stages/ceiling/facade.gdshaderinc`).
- The deeper roof also gives the metro's two ends solid sides; checked `x130` to `x135` and `x186_high` to `x196`.
- Compared `x307`, `x310`, `x312`, `x322`, `x330` and `x335` with the baseline, and checked the other stops from `x309` to `x338`: no sky below ground, nothing floating. The sky past the gate is the open air of the station; the gate's framing belongs to F.
- Playthrough: goal reached in 63.8 s, both ends hold.

### F · Station and boss arena — done

- Boss gate: a concrete and steel pylon behind the route, a header with its winch that meets the roof, and a ribbed door with hazard bands. The near post and the loose pieces over the roof are gone. The collision of the door is unchanged.
- Arena fence: pointed bars between braced pylons on bolted feet, one bar cut and bent, a single spiral of wire and hooded lamps kept clear of both gates. The station's name plate is bolted to it above the fighting.
- End wall: the blast gate now faces the camera in its own frame, with a flat `RESTRICTED` plate, lock wheel and lamps. The wall's front has plates, vents and hatches, pipes and a slanted concrete foot.
- Dish: a ribbed bowl of panels on a lattice mast and yoke, over a relay building with lit windows, rooftop plant and aerials.
- Floor: the flat grid of panels under the pavers became an edge beam, cable trays, and footings with racks and ducts. The top stays flat.
- Compared the four views of `tests/stages/boss.tscn` and the stops `x335` to `x358` with the baseline; checked the shut door from `x340` and `x344`.
- Playthrough: goal reached in 63.8 s, both ends hold.
