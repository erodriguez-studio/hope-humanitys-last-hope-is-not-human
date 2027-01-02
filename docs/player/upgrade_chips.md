# Upgrade Chips

Permanent upgrades. Each of the eight main bosses gives one when destroyed, shown on [its own screen](../menus/chip_award.md), kept until the game closes; the [debug menu](../debug/debug_menu.md), Chips tab, switches any on. They stack, need no slots, and the [pause menu](../stages/pause/pause.md) shows which are on. The introductory boss and the last three stages give none.

| Chip | What it does | Look | Color |
| --- | --- | --- | --- |
| Damage | More damage on the three levels (`damage_normal`, `damage_partial`, `damage_full`) and a faster normal shot (`damage_interval`) | The full shot turns red, with a stronger impact | Red |
| Recharge | Less charge time (`recharge_partial`, `recharge_full`); Down stores a full charge for the next attack | Energy gathers faster and stays on the lowered arm | Yellow |
| [Defense](chips/defense.md) | Less damage (`defense_taken`); a shield takes `shield_absorb` of one hit, then recharges | Holographic blue shield | Blue |
| [Stability](chips/stability.md) | Faster run, jump and dash (`stability_*`); less knockback | None of its own: she just moves faster | Orange |
| [Life](chips/life.md) | More health, regeneration while still, item magnet | Green particles rising off her body; items are drawn in | Green |
| [Hyperbeam](chips/hyperbeam.md) | A piercing beam of `duration` seconds that grows stronger as it is held, then `cooldown` | Light blue beam, red with Damage; its bar under the health | Pink |
| [Phase](chips/phase.md) | A dash that damages and is not stopped by hits | She hunches lower; light blue lightning on what it hurts | Light blue |
| [Sentinel](chips/sentinel.md) | A drone that fires at nearby enemies | Small drone in the colors of her armor | Purple |

Numbers that replace a base value are in `gamedata/player/chips/overrides.csv` (`src/player/chips/chip_loadout.gd`); each chip's own values are in `gamedata/player/chips/<chip>/`. The chip documents name these values (`key` or override `id`) instead of repeating the numbers.

## Damage

The normal shot can be fired every `damage_interval` seconds instead of the normal shot's `interval` (`gamedata/player/weapon/shots.csv`). The red ball and shot are in `src/player/weapon/effects/lethal/`, color and reach in `gamedata/player/weapon/lethal/lethal.csv`.

## Recharge

Partial charge takes `recharge_partial` seconds and full `recharge_full`. Releasing Shoot always fires. Pressing Down while holding a full charge stores it instead: the arm goes down and the energy stays on it. The next press of Shoot fires it, and holding that press charges again. The stored charge is lost when Hope returns to a checkpoint.

## Artwork

The pause menu draws the 512 × 512 transparent PNGs in `src/player/chips/icons/` at 52 × 52 pixels. Each module uses a distinct arrangement of integrated circuits, copper traces and soldered pins. The lock is a separate overlay. A locked icon is gray; an unlocked one is tinted with the chip's `color` from the same file and has no lock. Change `icon_path` in `gamedata/player/chips/chips.csv` to reuse a design while keeping the upgrade ID and description intact.
