class_name FreeCameraPanel
extends VBoxContainer
## Debug tab that starts the free camera and lists its controls.

signal picked

var button := Button.new()


func _init() -> void:
	add_theme_constant_override("separation", 12)
	button.text = "Start free camera"
	button.custom_minimum_size = Vector2(260, 48)
	button.size_flags_horizontal = Control.SIZE_SHRINK_BEGIN
	button.pressed.connect(picked.emit)
	add_child(button)
	var help := Label.new()
	help.text = "The game freezes and enemies ignore you.\n\nSide view: WASD / left stick to move, Q/E / L2/R2 to zoom.\nV / R1 switches to first person, on the middle of the play plane: A/D turns, W/S walks.\nH hides the help for screenshots. F1, Esc or Start goes back to the game."
	add_child(help)
