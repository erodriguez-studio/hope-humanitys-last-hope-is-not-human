# Flow

Title screen → Models opens the [model viewer](../menus/model_viewer.md).

On the title screen, Hope stands above a [ruined city in late afternoon](../menus/title/background/afternoon.md). The screen shows the game version in its bottom right corner.

The title screen loops `scenes/menus/title/music.ogg` (volume in `gamedata/menus/title/music.csv`).

Title screen → New Game → Stage 00 (ruined city). Reach the red beacon; falling returns Hope to the last checkpoint. Destroying LANDCRUSHER leads to the [stage select](../menus/mission_select.md).

A main boss destroyed for the first time leads to the [chip screen](../menus/chip_award.md) and then to the stage select.

Every stage opens the same way (`src/stages/intro/`, timing in `gamedata/stages/intro/stage_00.csv`): the title card, then a blinking READY. Hope cannot move, shoot or dash, and enemies wait, until READY ends. In Stage 00 she also walks out of the warehouse under the card.
