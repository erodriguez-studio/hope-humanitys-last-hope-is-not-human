# Pause menu

Esc or Start pauses a stage; the same button or **Resume** goes back. **Quit to title** leaves the stage.

The top bar holds both actions. The left column uses the combat HUD’s clipped portrait and segmented health meter. The right column groups the mission briefing, route bar and chip grid.

- H.O.P.E's portrait, name, health and lives.
- The stage: code, location, name, briefing, objective and threat, plus the checkpoint area reached, how much of the route is behind and the enemies destroyed.
- The eight [Upgrade Chips](../../player/upgrade_chips.md). All are locked for now, so their icons are gray. Hovering or navigating to a chip highlights its contacts and shows its description. Moving focus back to the actions restores the recovery hint.

Code: `src/stages/pause/` (`panels/` for each block). The stage's texts are in `gamedata/stages/pause/`, the chips in `gamedata/player/chips/chips.csv`.
