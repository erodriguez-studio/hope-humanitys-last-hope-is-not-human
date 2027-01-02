# Stage select

Clearing [Stage 00](../stages/stage_00/stage.md) opens it: once LANDCRUSHER is destroyed the screen fades to black (`gamedata/stages/exit/stage_00.csv`).

Laid out like the stage selects of the later classic action platformers: the eight main missions (stages 01–08), four above and four below, to be chosen in any order. Between them stand Hope, a hologram map of the surface and a preview of the chosen mission with its name, phase and objective. The chosen tile's frame blinks and its place lights up on the map (`map_x` and `map_y` in `missions.csv`). Confirming flashes the screen and opens the stage. The tiles show each stage's panorama until there is boss art.

Arrows, D-pad, stick or mouse choose; Space, Enter or A confirm; Esc or Start goes back to the title.

Confirming a mission opens its stage, the one in the `scene` column of
`gamedata/menus/mission_select/missions.csv` (`-` for one not built). Stages 01–08 have their routes and surroundings, with their enemies. Each ends with its [boss](../bosses/bosses.md).

Not there yet: saving progress, marking cleared missions and unlocking [stages 09–11](../story/final_campaign.md).

Code: `scenes/menus/mission_select/`, and `src/stages/exit/` for the way out of a stage.

## Resistance workshop

The selection screen draws `scenes/menus/mission_select/background/workshop.png` behind the interactive controls. The plate covers the viewport with a centered crop. Its left recess frames the live Hope model. At 1280 × 720, the two rows of 248 × 132 tiles and the middle panels leave 120 pixels on either side and 62 above and below.

The shader animates the fan behind its grille, a brief lamp dip and the radio lights. Fixture coordinates refer to the 1672 × 941 source painting. Recheck their alignment if the painting changes. The dust uses the title screen's mote renderer. Tune brightness, lamp dip, fan speed and dust cycle length in `gamedata/menus/mission_select/background/workshop.csv`.

When reviewing the menu, check the longest mission name, map labels at the right edge and the clearance between Hope's boots and the lower tiles. Confirm mouse and controller selection still work across both rows.
