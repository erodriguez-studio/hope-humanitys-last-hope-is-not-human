# Enemies

Corrupted machines with red details and a red eye (fuchsia on the Ripper and the Blaster, which share a slim android frame), reusable in any stage. No two should share both their pressure and Hope's answer. How they are built is in [Enemy internals](shared/technical.md).

## Enemies

| Enemy | Position | Movement | Range | Pressure | Hope's answer |
| --- | --- | --- | --- | --- | --- |
| [Worker](worker.md) | Ground | Slow chase | Short | Blocks the way | Keep away and shoot |
| [Watcher](watcher.md) | Air | Patrol | Long | Punishes standing still | Jump and shoot |
| [Turret](turret.md) | Ground, wall, ceiling | Fixed | Long | Holds an area | Read the rhythm |
| [Ripper](ripper.md) | Ground | Fast chase | Short, medium | Invades Hope's space | Jump over and strike back |
| [Blaster](blaster.md) | Ground | Keeps its distance | Long | Forces Hope to advance | Jump the shot and close in |
| [Mortar](mortar.md) | Ground | Very slow | Long, arc | Denies the ground Hope stands on | Keep moving and get under the arc |
| [Warden](warden.md) | Ground | Slow advance | Short, long | Shoots from afar, burns up close | Charge the shot, jump the burst, keep clear of the flame |
| [Dynamo](dynamo.md) | Air, low | Slow drift | Long | A lingering ball closes off space | Time the path past the ball and strike |
| [Spinner](spinner.md) | Air, low | Dashes | Medium | Cuts through Hope's line | Jump the pass and shoot it while it rests |

Bosses are apart: see [Bosses](../bosses/bosses.md).

## Animation

Every enemy is an `EnemyVisual` with the states IDLE, MOVE, ATTACK, HURT and DEATH. Behavior code calls `play(state)`, then `advance(delta)` every frame, sets `facing` and `aim`, and applies damage on the `struck` signal. Each folder has `model/`, `animation/` and its visual.

To watch them move:

    /Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/enemies/preview.tscn

To check the values and review the models:

    /Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/enemies/sheet.tscn -- <folder>

Their painted metal, steel and rubber are the shared [finish](shared/technical.md#finish): lit, weathered and outlined.

The eye uses `src/enemies/shared/lens.gdshader`. It follows the attack and damage brightness set by the animator. Fine reflections fade at gameplay distance.

![Hope next to the enemies](../../src/enemies/shared/reference/lineup_detail.png)

[Original lineup](../../src/enemies/shared/reference/lineup.png)
