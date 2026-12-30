# Items

Items float over the ground and are taken by touching them. One that would do nothing stays in place. Code: `src/items/`. They can be seen in the [model viewer](../menus/model_viewer.md); they are not part of the game yet: no stage places them, and there is no lives system.

| Item | Effect | Look |
| --- | --- | --- |
| Micro capsule | Heals 25% | Green, plain |
| Cell capsule | Heals 50% | Cyan, one band |
| Core capsule | Heals 75% | Violet, two bands and fins |
| Reactor capsule | Heals 100% | Gold, fins, cage and spinning halo |
| Extra life | One more life | H.O.P.E's head over a cyan halo |

The capsules have a glass tube with particles rising inside. On pickup an item squashes, bursts into a star glint, streaks of energy, falling metal shards and healing crosses (`src/items/shared/item_burst.gd`), and a capsule throws its caps apart.

Items have their own materials (`src/items/shared/`): glossy metal with a cool shadow and warm lights, and a glass of moving energy.

Healing is a share of `max_health`, rounded up (6, 12, 18 and 24 of 24 segments).

Caps and fins are metal in a darker shade of the energy color (`metal_shade`); collars and bands are grey (`ring_color`).

Values: `gamedata/items/health_capsule/`, `gamedata/items/extra_life/` and, for how all items float and are collected, `gamedata/items/shared/items.csv`. The pickup sound is a placeholder synthesized in `src/items/shared/item_sound.gd`.

## Tests

    /Applications/Godot.app/Contents/MacOS/Godot --headless --path . res://tests/items/items.tscn
    /Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/items/sheet.tscn -- <folder>
