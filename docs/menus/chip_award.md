# Chip screen

Opens after a main boss is destroyed, between the stage's fade and the [stage select](mission_select.md): Hope in her [victory](../player/victory.md) pose, over bands in the chip's color, beside the [Upgrade Chip](../player/upgrade_chips.md) she has won, what it does and how to use it.

Space, Enter, J, Esc, a click, or A, X or Start on a gamepad shows everything at once; pressed again, it goes on to the stage select.

Stages whose boss gives no chip (00 and 09–11), and bosses whose chip Hope already has, skip it.

Texts: `gamedata/menus/chip_award/explanations.csv` (`effect`, `use`). When each part appears: `gamedata/menus/chip_award/chip_award.csv` (`*_at`, `fade_time`, in seconds). Name, icon and color come from `gamedata/player/chips/chips.csv`.

Code: `scenes/menus/chip_award/`; `src/stages/exit/` opens it.
