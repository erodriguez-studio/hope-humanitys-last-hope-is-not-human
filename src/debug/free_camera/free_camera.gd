class_name FreeCamera
extends Node
## Debug camera that roams the frozen stage. The side view keeps the game's angle; the first person
## view stands on the play plane (Z = 0) and looks around, moving only in X and Y.

var definition: FreeCameraDefinition
var stage_camera: Camera3D
var hope: Player
var backgrounds: StageBackgrounds
## How far the side view can roam, in X and Y.
var bounds: Rect2

var camera := Camera3D.new()
var first_person := false

## Stands where the side view would, so the painted backdrops keep working in first person.
var _backdrop_eye := Camera3D.new()
var _distance: float
var _yaw: float
var _pitch: float
## Way along X that walking forward takes: the side last looked to.
var _heading := 1.0
var _hidden: Array[CanvasLayer] = []
var _overlay := CanvasLayer.new()
var _help := Label.new()


func _ready() -> void:
	process_mode = Node.PROCESS_MODE_ALWAYS
	for node: Camera3D in [camera, _backdrop_eye]:
		node.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(node)
	_overlay.layer = 5
	_overlay.visible = false
	add_child(_overlay)
	_help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	_help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	_help.add_theme_color_override("font_outline_color", Color.BLACK)
	_help.add_theme_constant_override("outline_size", 6)
	_overlay.add_child(_help)
	set_process(false)


func is_active() -> bool:
	return is_processing()


## Freezes the game and takes over from where the stage camera is.
func start() -> void:
	if is_active():
		return
	get_tree().paused = true
	first_person = false
	_distance = stage_camera.position.z
	camera.position = stage_camera.position
	camera.rotation = Vector3.ZERO
	camera.fov = stage_camera.fov
	camera.make_current()
	_backdrop_eye.fov = stage_camera.fov
	backgrounds.process_mode = Node.PROCESS_MODE_ALWAYS
	backgrounds.camera = _backdrop_eye
	_follow_backdrop()
	# The game's HUD would only be in the way.
	_hidden.clear()
	for layer: CanvasLayer in get_parent().find_children("*", "CanvasLayer", true, false):
		if layer.visible and layer != backgrounds and layer != _overlay and not layer is DebugMenu:
			layer.visible = false
			_hidden.append(layer)
	_overlay.visible = true
	_show_help()
	set_process(true)


func stop() -> void:
	if not is_active():
		return
	set_process(false)
	if first_person:
		_leave_first_person()
	_overlay.visible = false
	for layer in _hidden:
		if is_instance_valid(layer):
			layer.visible = true
	backgrounds.camera = stage_camera
	backgrounds.process_mode = Node.PROCESS_MODE_INHERIT
	stage_camera.make_current()
	get_tree().paused = false


func toggle_view() -> void:
	if first_person:
		_leave_first_person()
	else:
		first_person = true
		# Looks down the stage, the way Hope faces, so walking forward works at once.
		_heading = hope.facing
		_yaw = -_heading * PI / 2.0
		_pitch = 0.0
		# Stands in the middle of the play plane, at eye height over Hope's level.
		camera.position = Vector3(camera.position.x, camera.position.y - ConfigService.camera.height_offset + definition.eye_height, 0.0)
		camera.rotation = Vector3(0.0, _yaw, 0.0)
		camera.fov = definition.first_person_fov
		hope.visual.visible = false
	_show_help()


func _leave_first_person() -> void:
	first_person = false
	camera.position = Vector3(camera.position.x, camera.position.y - definition.eye_height + ConfigService.camera.height_offset, _distance)
	camera.rotation = Vector3.ZERO
	camera.fov = stage_camera.fov
	hope.visual.visible = true


func _process(delta: float) -> void:
	var move := Vector2(
		_axis([KEY_A, KEY_LEFT], [KEY_D, KEY_RIGHT], JOY_AXIS_LEFT_X),
		-_axis([KEY_W], [KEY_S], JOY_AXIS_LEFT_Y))
	# Raises the camera in first person, pulls it back in the side view.
	var triggers := Input.get_joy_axis(0, JOY_AXIS_TRIGGER_RIGHT) - Input.get_joy_axis(0, JOY_AXIS_TRIGGER_LEFT)
	var lift := clampf(_axis([KEY_Q], [KEY_E]) + triggers, -1.0, 1.0)
	var fast := Input.is_physical_key_pressed(KEY_SHIFT) or Input.is_joy_button_pressed(0, JOY_BUTTON_LEFT_SHOULDER)
	var step := definition.move_speed * (definition.fast_scale if fast else 1.0) * delta
	if first_person:
		var look := Vector2(
			_axis([KEY_J], [KEY_L], JOY_AXIS_RIGHT_X),
			_axis([KEY_I], [KEY_K], JOY_AXIS_RIGHT_Y))
		look.x = clampf(look.x + move.x, -1.0, 1.0)
		_turn(look * definition.look_speed * delta)
		# Z stays on the play plane, so walking goes along X toward the side being looked at.
		if absf(sin(_yaw)) > 0.1:
			_heading = -signf(sin(_yaw))
		camera.position.x += move.y * _heading * step
		camera.position.y += lift * step
		_keep_inside(definition.eye_height - ConfigService.camera.height_offset)
	else:
		_distance = clampf(_distance - lift * definition.zoom_speed * delta, definition.min_distance, definition.max_distance)
		camera.position += Vector3(move.x * step, move.y * step, 0.0)
		camera.position.z = _distance
		_keep_inside(0.0)
	_follow_backdrop()


func _input(event: InputEvent) -> void:
	if not is_active():
		return
	# Only while dragging: the pointer is never captured, so it stays free for screenshots.
	if first_person and event is InputEventMouseMotion and (event as InputEventMouseMotion).button_mask & MOUSE_BUTTON_MASK_RIGHT:
		_turn((event as InputEventMouseMotion).relative * definition.mouse_sensitivity)
	elif not event.is_pressed() or event.is_echo():
		return
	elif event.is_action("back") or event.is_action("debug_menu"):
		stop()
	elif (event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_V) or (
			event is InputEventJoypadButton and (event as InputEventJoypadButton).button_index == JOY_BUTTON_RIGHT_SHOULDER):
		toggle_view()
	elif event is InputEventKey and (event as InputEventKey).physical_keycode == KEY_H:
		_help.visible = not _help.visible
	else:
		return
	get_viewport().set_input_as_handled()


func _turn(amount: Vector2) -> void:
	_yaw = wrapf(_yaw - amount.x, -PI, PI)
	_pitch = clampf(_pitch - amount.y, -1.4, 1.4)
	camera.rotation = Vector3(_pitch, _yaw, 0.0)


## First person sits lower than the side view, so its limits move down with it.
func _keep_inside(drop: float) -> void:
	camera.position.x = clampf(camera.position.x, bounds.position.x, bounds.end.x)
	camera.position.y = clampf(camera.position.y, bounds.position.y + drop, bounds.end.y + drop)


func _follow_backdrop() -> void:
	_backdrop_eye.position = Vector3(camera.position.x, camera.position.y, ConfigService.camera.distance if first_person else camera.position.z)


func _axis(negative: Array, positive: Array, stick := JOY_AXIS_INVALID) -> float:
	var value := 0.0
	if stick != JOY_AXIS_INVALID:
		var raw := Input.get_joy_axis(0, stick)
		value = raw if absf(raw) > 0.2 else 0.0
	if negative.any(Input.is_physical_key_pressed):
		value -= 1.0
	if positive.any(Input.is_physical_key_pressed):
		value += 1.0
	return clampf(value, -1.0, 1.0)


func _show_help() -> void:
	if first_person:
		_help.text = "FIRST PERSON   Turn A/D · left stick   Walk W/S   Look right-drag, IJKL · right stick   Down/Up Q/E · L2/R2\nFast Shift · L1   Side view V · R1   Hide this H   Exit F1, Esc · Start"
	else:
		_help.text = "FREE CAMERA   Move WASD · left stick   Zoom Q/E · L2/R2   Fast Shift · L1\nFirst person V · R1   Hide this H   Exit F1, Esc · Start"
