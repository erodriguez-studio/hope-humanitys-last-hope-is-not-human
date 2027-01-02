# Pause menu

Esc or Start pauses a stage; the same button or **Resume** goes back. **Quit to title** leaves the stage.

The lower bar holds both actions. Inside the armored frame, a translucent overlay dims and blurs the paused scene. The left column shows a separate idle instance of Hope on a scanning platform above the segmented health meter. The right column groups the mission briefing, route bar and chip grid.

- H.O.P.E’s 3D model, name, health and lives.
- The stage: code, location, name, briefing, objective and threat, plus the checkpoint area reached, how much of the route is behind and the enemies destroyed.
- The eight [Upgrade Chips](../../player/upgrade_chips.md). Those that are on show their color, contacts included, inside a moving outline of energy with pulses along those contacts; the rest are gray with a lock, and the counter says how many are on. Hovering or navigating to a chip highlights its contacts and shows its description. Moving focus back to the actions restores the recovery hint.

Code: `src/stages/pause/` (`panels/` for each block). The stage's texts are in `gamedata/stages/pause/`, the chips in `gamedata/player/chips/chips.csv`.

## Diagnostics

The inspection bay creates its own `HopeStand` on first use and stops its idle processing when hidden. The live player remains paused. The glass shader and stretchable frame are in `scenes/stages/pause/diagnostics/`. Set the opening duration, scan cycle, blur level and brightness in `gamedata/stages/pause/diagnostics/display.csv`.

Stage 00 keeps its own briefing. Stages 01–11 use their opening cards, the briefing text in `gamedata/stages/pause/diagnostics/briefings.csv` and the mission selector objectives where available. The last three objectives are in the briefing table. Hostile totals count placed enemies and exclude the boss.
