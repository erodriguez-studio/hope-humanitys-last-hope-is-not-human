# Sentinel chip

A drone in the colors of Hope's armor hovers behind Hope's shoulder, turns to the nearest enemy it can see within `range` metres and fires at it every `interval` seconds. It holds its fire when the shot would bounce off armor and through scripted moments.

During a stage's opening it is away: as soon as READY shows, it arrives at its place as out of another time, kept subtle: electric arcs crackle round the empty spot, a faint sphere swells among them and with a small flash the drone is there. It can fire once the arcs have died out. Switching the chip on brings it in the same way.

Its shots are Hope's own, at `shot_size` of the size: the yellow plain shot and, one in every `power_every`, the green partial charge, which it telegraphs by spreading its blades and lighting up its cannon. They leave, fly and land with the same effects as hers.

Each shot does `damage_share` of what Hope's same shot does at that moment, so the Damage chip raises it too.

The Damage chip's faster fire applies to Hope only.

Code: `src/player/chips/sentinel/`. Values: `gamedata/player/chips/sentinel/sentinel.csv` (range, rate, damage share, shot size, teleport time). It wears the materials of Hope's model, so `gamedata/player/visual/palette.csv` colors both.
