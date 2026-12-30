# Title screen backdrop

A ruined city in late afternoon fills a canvas behind Hope. The relay tower is visible between the menu and the character. The title still renders Hope in 3D with the original idle animation, camera and lights.

The painting lives in `scenes/menus/title/background/afternoon.png`. The shader crops around the bottom center to retain the rooftop. In `gamedata/menus/title/background/afternoon.csv`, the two shade values control contrast under the menu and on the roof, and `menu_gray` sets the gray the menu side fades into (0.0 is black). Boot offsets are measured from screen center in units of viewport height. Sole height is measured from the top in the same units.

The skyline slowly zooms in and back out with sinusoidal easing. In the same CSV, `zoom_seconds` sets the full round trip and `zoom_peak` sets maximum magnification (1.0 disables motion). The effect fades across the rooftop, keeping both boots and shadows anchored. The menu and 3D camera stay fixed.

Pass an existing folder to capture the title. Check the orange tagline against the distant buildings and the contact shadows under both boots.

```sh
/Applications/Godot.app/Contents/MacOS/Godot --path . res://tests/menus/title/background/capture.tscn -- "$HOME/Pictures"
```

For a frame-by-frame check, append a frame count after the output folder and use a fixed frame rate. With the default 14-second cycle at 24 fps, capture 337 frames. Compare the skyline at frames 0, 168 and 336. The final frame should match the starting zoom while Hope continues the independent idle animation.

## Airborne dust

The background draws warm motes above the painting and behind the 3D character. They drift at different speeds, brighten near the sun and fade near the menu and rooftop. Each path starts at a different phase and fades out before wrapping. All paths repeat with the zoom period, including when magnification is disabled.

Tune the particle count, radius range in canvas pixels, opacity, displacement per cycle and swirl amplitude in `gamedata/menus/title/background/dust/motes.csv`. Set `count` to zero to disable dust. In the sequence test, check the dark clouds near the tower for motion and compare the first and last frames for continuity.
