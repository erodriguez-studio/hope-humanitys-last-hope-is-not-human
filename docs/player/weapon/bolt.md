# Projectile

The shot in flight (`src/player/weapon/effects/bolt/`) keeps a round head that tapers into a tail, built in 3D so it has depth from the side view:

- A plasma body with streams spiralling round it, white at the heart and darker toward the outline.
- A halo of the same shape around it.
- Rings leaning in space, so they read as ellipses, with a comet of light running round each.
- Strands winding round the tail (charged shots).
- Its own light, which falls on the floor as it passes.

`gamedata/player/weapon/bolt/bolt.csv` has one row per shot level: `thickness` (visual width over the collision radius), `tail` (length in visual radii), `halo` (size of the halo over the body), `rings`, `strands`, `light_energy` and `light_range`. These are looks only: what a shot hits is set by `radius` in `shots.csv`.

To review it, `tests/player/weapon/bolt/capture.tscn -- <existing folder>` (run with `--fixed-fps 60`) saves the three levels flying both ways.

A shot that armor turns away (the Warden's, or BULWARK's raised shield) bounces off backwards and up, shrinking until it is gone. From then on it harms nothing and does not count against the shots in flight.

A shot that reaches the edge of the screen flies on until its whole tail has left, then is removed; past the edge it hits nothing. Unseen solids (`Shot.UNSEEN_GROUP`, such as the one closing the start of Stage 00) do not stop it.
