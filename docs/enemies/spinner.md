# Spinner

A bladed drone. It flies at Hope's upper chest height and dashes through her.

A faceted armored core with a red eye under a yellow brow, a red fin, an antenna and a vented pod on each flank, held up by a small nozzle. Under the eye turns a flat wheel, like a rotor, tipped slightly toward the camera: a stepped ring with lights and teeth carrying four hooked blades, red on the leading edge and toothed along the back. The blades leave a smear of light, throw sparks as they rev up and the dash leaves a streak behind it.

It hovers where it was placed until Hope is within `detection_range` and on screen. Then it draws back while the blades speed up and the eye glows, and dashes in a straight line through where she was, on past her. The aim stops following her `aim_lock` before the dash, so a jump dodges it. It rests, turns to face her and comes again from the other side.

Once it starts an attack, hits only make it blink. It stops short at walls and floors, flies over pits and climbs or sinks back to its flying height after a slanted dash. Destroyed, it falls smoking and blows apart, and its blades and plates scatter over the floor.

Its rotor chops the air like a propeller while it is near the view. To attack, that same loop is wound up in code with the blades, playing faster (`rev_pitch`) and louder (`rev_db`), and winds down as it recovers; a screech and a slash lie low over it, repeated twice by an echo (`echo_delay`, `echo_fade_db`). It breaks with the shared blast. The loop (`src/enemies/spinner/audio/hum.wav`) is a propeller synthesized locally, mixed with a whir generated on ElevenLabs, as the screech and the slash are; volumes are in `gamedata/enemies/spinner/audio.csv`.

It is placed in Stages 02, 04, 05, 07, 09, 10 and 11 ([difficulty by stage](../stages/enemies/encounters.md#difficulty-by-stage)) and does not go in Stage 00.

Model: `src/enemies/spinner/`. Values: `gamedata/enemies/spinner/spinner.csv`.

| Value | Meaning |
| --- | --- |
| `hover_height` | Height above the ground it flies at; the same as the shared `aim_height`, so that its dash is level |
| `bob_amplitude`, `bob_frequency` | Floating motion, in units and cycles per second |
| `attack_windup`, `aim_lock` | Spin up before the dash, and how long before its end the aim is fixed |
| `dash_speed`, `dash_overshoot`, `dash_range` | Speed of the dash, how far past Hope it goes and its longest length |
| `dash_angle` | Steepest slant of the dash, in degrees |
| `attack_recover`, `cooldown` | Pause after the dash and rest before the next one |
| `return_speed` | Speed back to its flying height |
| `rev_pitch`, `rev_db` | With the blades flat out, how many times faster the rotor sounds and how much louder |
| `echo_delay`, `echo_fade_db` | Seconds between the repeats of the attack's sound, and how much quieter each one is, in dB |
