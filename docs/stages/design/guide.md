# Stage design guide

Ideas gathered from the things corrected while reworking Stage 00. They are recommendations, not requirements. Other stages will have their own places and props: take the idea, not the road or the train. The Stage 00 column only shows the case each idea came from.

## The idea behind all of them

A player should be able to answer three questions without thinking:

1. **Where did this come from?** Whatever runs through a stage has an origin and a destination.
2. **What holds it up?** Everything rests on, hangs from or is built into something.
3. **Where can't I go, and why?** A closed way looks closed.

## Continuity

| Idea | Seen in Stage 00 |
| --- | --- |
| Nothing that runs along the route (a path, a track, a pipe, a cable) starts or stops dead. Lead it behind something. | The road turning behind a building |
| Where it leaves the route, the way ahead shows why. | The rubble past the turn |
| A break follows the shape of what broke, not the square edge of a block. | The crumbled corner |
| A change of material or surface has a reason. | A yard before the road made the road seem born at the first gap |
| Trims and base courses run to the end of their surface, slopes included. | The stone course under the sewer roof |

## Structure

| Idea | Seen in Stage 00 |
| --- | --- |
| Every support has a foot at its own depth. After changing a platform, look at what stood on it. | The exit column left floating behind the stairs |
| Nothing sticks out past the face of what is above it. | The sewer arch under its roof |
| A roof or wall ends where the next structure begins. | The roof over the way out, ending at the header |
| No sky or backdrop shows underground or through a join. | Both underground zones |
| Do not slice a facade with a slope or edge: its windows seem to start in mid air. A plain wall works better. | The walls over the climbing ways out |

## Perspective and readability

- What the player must read (signs, doors, lights) faces the camera, even where real life would not.
- Turn things away from the camera rather than toward it: it reads better and never covers the player.
- A door or panel sits flush with its wall, or it looks sunk.
- Decoration never hides the player, enemies, shots, pits or edges.

## Objects

- A damaged version of something is the same model knocked about, not a shorter stand-in.
- Painted details respect openings, and surface paint moves with its part.
- Reddish patches alone on a flat surface read as blood.
- If something needs explaining, simplify it.

## Start of a stage

- The place the character comes from stands behind, facing the camera, and they come out of it into the side view.
- Give it some surroundings, clear of the exit.
- Limit the way back with an unseen wall and the camera, not with a wall across the path. Shots go through what cannot be seen.

## Reviewing

1. Look with the free camera as well as the game view.
2. Look at each transition from both sides.
3. Change one thing at a time, without moving collision or jumps unless that is the change.
4. When a request can mean two things, sketch both before building.

## Technical pitfalls

- `--check-only` and `--headless` do not compile shaders: load an edited one on the real renderer.
- Ids in a decoration CSV must be unique.
- A new `class_name` script needs `--headless --path . --import`.

Backgrounds: [stage panoramas](panoramas.md). Which enemies to mix: [encounters](../enemies/encounters.md).
