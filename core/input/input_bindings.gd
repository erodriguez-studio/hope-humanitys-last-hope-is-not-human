extends Node
## Autoload. Registers the keyboard and gamepad controls.


func _ready() -> void:
	_add("move_left", [KEY_A, KEY_LEFT], [JOY_BUTTON_DPAD_LEFT])
	_add("move_right", [KEY_D, KEY_RIGHT], [JOY_BUTTON_DPAD_RIGHT])
	_add("jump", [KEY_SPACE, KEY_K], [JOY_BUTTON_A])
	_add("dash", [KEY_SHIFT, KEY_L], [JOY_BUTTON_B, JOY_BUTTON_RIGHT_SHOULDER])
	_add("shoot", [KEY_J], [JOY_BUTTON_X])
	_add("hyperbeam", [KEY_I], [JOY_BUTTON_Y])
	_add("store_charge", [KEY_S, KEY_DOWN], [JOY_BUTTON_DPAD_DOWN])
	_add("back", [KEY_ESCAPE], [JOY_BUTTON_START])
	_add("debug_menu", [KEY_F1], [JOY_BUTTON_BACK])
	# Godot's own ui_accept has no gamepad button, so menus could be browsed but not used.
	_add("ui_accept", [], [JOY_BUTTON_A])
	_add_stick("move_left", -1.0)
	_add_stick("move_right", 1.0)
	_add_stick("store_charge", 1.0, JOY_AXIS_LEFT_Y)
	# A run that leans a little downward must not put the charge away.
	InputMap.action_set_deadzone("store_charge", 0.7)


func _add(action: StringName, keys: Array, buttons: Array) -> void:
	if not InputMap.has_action(action):
		InputMap.add_action(action, 0.3)
	for key: Key in keys:
		var event := InputEventKey.new()
		event.physical_keycode = key
		InputMap.action_add_event(action, event)
	for button: JoyButton in buttons:
		var event := InputEventJoypadButton.new()
		event.button_index = button
		event.device = -1
		InputMap.action_add_event(action, event)


func _add_stick(action: StringName, value: float, axis: JoyAxis = JOY_AXIS_LEFT_X) -> void:
	var event := InputEventJoypadMotion.new()
	event.axis = axis
	event.axis_value = value
	event.device = -1
	InputMap.action_add_event(action, event)
