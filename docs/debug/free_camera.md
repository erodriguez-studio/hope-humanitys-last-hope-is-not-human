# Free camera

Pick it in the [debug menu](debug_menu.md) to look over a stage. The game stays frozen, so enemies ignore
you, and the game's HUD is hidden. Hope stays where she was.

| Action | Keyboard | Gamepad |
| --- | --- | --- |
| Move (side view) | WASD, arrows left and right | Left stick |
| Turn and walk (first person) | A/D turn, W/S walk | Left stick |
| Zoom (side view), down and up (first person) | Q / E | L2 / R2 |
| Look up, down and around (first person) | Right-button drag, I J K L | Right stick |
| Faster | Shift | L1 |
| Switch view | V | R1 |
| Hide or show the help text | H | |
| Back to the game | F1, Esc | Start |

The **side view** keeps the game's angle and moves in X and Y. **First person** stands on the play
plane: it looks in any direction but never leaves Z = 0, so walking goes along X toward the side being
looked at. It starts facing the way Hope does.

Both views stop at the left, right, top and bottom limits of the stage camera (`CAMERA_MIN` and
`CAMERA_MAX` in the stage script).

The mouse pointer is never captured, so screenshots can be taken at any moment.

Values are in `gamedata/debug/free_camera/`.
