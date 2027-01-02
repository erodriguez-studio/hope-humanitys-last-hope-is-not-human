# Dressing

The surroundings of stages 01–11, built by `src/stages/dressing/` when a stage opens. Nothing in it has collision or stands in front of the route. Stage 00 is dressed by its own script and does not use it. The room at the end of each stage furnishes itself: see [the arena](../arena/arena.md).

## Data

All in `gamedata/stages/dressing/`, one file per stage.

| File | What it holds |
| --- | --- |
| `stage_XX.csv` | The zones: `from_x`, `to_x`, theme, `outdoor` or `indoor`, the manner of its walls across the route (`barrier`, see [routes](../routes/routes.md)), back wall pattern, colors, lamp color, ambient light, sun, what floats in the air and the zone's name |
| `landmarks/stage_XX.csv` | The signs that tell the story: a `board`, a `screen`, a `banner` or a `spray`-painted wall, with a title and a line |
| `briefing/stage_XX.csv` | The title card (`code`, `title`, `location`) and the name over the door Hope comes from |
| `mood/stage_XX.csv` | The stage's light: sun, haze on what stands far off, tint and contrast of the painted pieces, grime and rain runs |

The ground is in `gamedata/stages/floor/`, one row per zone, and drawn by `src/stages/floor/`. A tall face of ground (a pit wall, a cliff) carries beams and lamps below its edge. A solid `ledge_*` block at least `Floor.LEDGE` high is not ground: it is drawn at its own size as a plated steel plinth (`src/stages/floor/raised/`).

## Layers

- **Outdoors**: nothing stands between the route and the painted backdrop but what follows. Long climbs and drops get a retaining wall behind them, as wide as their steps and up to the highest one.
- **Far edge of the ground** (outdoors): a rail, fence, low wall or wire along every level run.
- **Beside the route**: the theme's props, never on a ledge, a sign or the start.
- **Lamps**: posts or floods with a pool of light.
- **Indoors**: a back wall with broken windows onto the backdrop, pillars, a flat roof 5 over the ground and as deep as it (panels and a row of lamps on its underside, `src/stages/ceiling/slab/`), ceiling lamps, doorways carrying the zone's name (their jambs wide enough to hide the cut between two backdrops), and shafts where the route climbs or drops a long way. Where the ground under a stretch of wall is not level, the wall carries ducts, cabinets, pipes or fans instead of props (`shell/wall_fittings.gd`).
- **Signs**: the landmarks, and the hatch behind the start. Indoors nothing hangs from the roof or stands on the wall within 5 units of a landmark, and a doorway's name hangs at most 4.4 over its ground, in view, and lower where a walk or step of the route would cross it.
- **Air**: dust, ash, embers, mist, motes or leaves around the camera.

Stages set inside a building (05, 07, 08, 10 and 11) show no buildings of their own making: only their painted interior.

## Themes

Each stage takes one set of props from `src/stages/decoration/`: `comms`, `power`, `depot`, `transit`, `factory`, `military`, `datacenter`, `lab`, `perimeter`, `network` and `core`, over the shared pieces in `common`. A theme lists what it offers in `layers()` and builds each piece by name. A piece is built once per zone and variant; every copy shares its meshes.

The painted pieces share the shader of Stage 00: smooth moonlight, worn and chipped paint, glints on bare steel and a black outline as thin as Hope's (`outline_width` in `gamedata/stages/decoration/look/stage_00.csv`). Floors, ceilings and walls are weathered the same way, with bevelled joints and bolts painted flat; how worn all of it looks is `WEAR` in `src/shared/rendering/wear.gdshaderinc`. A stage's mood retints it while the stage is open. A piece's colors are stored in its vertices, so it is drawn with one material however many colors it has.

Shared parts (metal, cargo, vehicles, screens, servers, leaves, figures) are in `src/stages/dressing/kit/parts/`.

## Adding to a stage

- A sign: a row in `landmarks/`, at least 3 units from the ends of its zone, on level ground with no ledge or wall.
- A prop: a case in the theme's `build()` and its name and width in `layers()`.
