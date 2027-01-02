# Routes

Stages 01–11 do not only run straight on. Each row of `gamedata/stages/routes/stage_XX.csv` is one detour, and `src/stages/routes/` turns the rows into ground, walls and platforms when the stage opens. Deleting a row gives back the stage as its `blocks` file draws it.

| Kind | What it does | Taken |
| --- | --- | --- |
| `high` | A step and a long steel walk above the route, broken by jumps | Optional |
| `low` | An opening down to a gallery and stairs back up | Optional |
| `over` | Two steps up a wall that bars the route, and a drop past it | Required |
| `under` | A sealed wall over the whole deck with a gallery below it, the service way | Required |
| `rise` | The ground climbs a ramp, runs level and comes back down | Required |

Columns: `id`, `kind`, `x` (where it starts), `width`, `height` (how high it climbs or how deep the gallery drops) and `reward` (a health capsule id, `life` or `none`) waiting on it.

A sealed wall runs from one opening of its gallery to the other, so no part of the deck is a dead end. The underside of a gallery's deck is drawn with the same ceiling as the indoor rooms (`src/stages/ceiling/slab/`).

A wall across the route is drawn in the manner of its zone (`barrier` in the [dressing](../dressing/dressing.md)): rubble, containers, machinery, crates, scrap, a bulkhead, racks, sandbags, roots or a core. One module each in `src/stages/routes/walls/`.

## Rules for a row

- `over`, `under`, `low` and `rise` need level ground from end to end, with no ledge, pit or ramp.
- A `high` walk starts clear of a ledge and has room past its end to land.
- No checkpoint inside a wall, over a gallery's openings or inside a rise, and nothing within reach of the arena's gate.
- A wall is in the group that stops wall jumps. An `under` wall is too high to get over at all: 8 units (`SEAL_HEIGHT`), above what a jump from a `high` walk or the top of an `over` wall reaches. A dash does not add height, but it carries far, so distance alone does not keep a lower wall out of reach.
- `high` and `low` may overlap; other detours do not.

## Platforms

A walk or a step is solid from above and passed through from below. A steel deck stands on posts down to the ground under it, with a rail along its back edge only. Posts step aside from the stage's signs, and the sign that names the service way hangs under the deck.
