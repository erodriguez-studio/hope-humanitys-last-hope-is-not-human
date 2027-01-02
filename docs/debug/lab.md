# Lab

A closed room to try the [Upgrade Chips](../player/upgrade_chips.md) against any enemy or boss. Open it with **LAB** on the title screen (debug builds only) or from the [debug menu](debug_menu.md), Stage tab.

Its menu opens on entering, and again with Start, Esc, Select or F1.

| Tab | What it does |
| --- | --- |
| Options | Only in the lab: switches for enemies that attack (off on entering; until then they stand still and do no harm), Hope unhurtable and no cooldown for any ability |
| Enemies | Four mixed enemies at once, or one more of any kind; below, what is in the room, to respawn it all or clear it. At the bottom, **Exit lab** goes back to the title and **Play** closes the menu |
| Bosses | Every boss that is built, listed by stage number, and last [CHORUS's final form](../bosses/chorus_final.md) on its own, without its head first. The list inside each button chooses what it fights with: **Normal**, all its attacks, or only one of them, over and over, at any distance (this also turns on "Enemies attack"). The list only chooses; clicking the boss starts the fight with it. For the boss already in the room the change applies from its next attack, without starting over. The name lit is the boss in the room, and dying keeps the fight. No gate, warning or victory pose. |
| Chips | As in the debug menu |

Dying respawns Hope and everything picked.

The room copies the [arena](../stages/arena/arena.md) of the stage of the boss picked: size, how high Hope can climb, where both start and the still camera. `stage_arena.gd` reads them from that stage's own data each time something is picked or respawned, so nothing is set twice. It is closed and bare, to judge what is tried in it: dark concrete floor, walls and ceiling marked in light (`light`, `glow`) with a grid that carries pulses, crosses, panels that blink, a center line and a rule along the floor. Both side walls can be slid down and jumped off.

Values in `gamedata/debug/lab/`: `lab.csv` sets the `stage` whose arena enemies are tried in and how tall the room is drawn for an arena under the open sky (`open_height`, Stage 00); `room.csv` its reach toward the camera, colors and light; `slots.csv` is where enemies appear, in order; `mix.csv` is the four mixed enemies. Code: `src/debug/lab/`.
