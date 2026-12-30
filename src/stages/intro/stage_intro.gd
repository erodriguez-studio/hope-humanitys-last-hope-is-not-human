class_name StageIntro
extends CanvasLayer
## Opening of a stage: under its name a door rolls up, Hope walks out of it toward the camera and turns
## to the route as it shuts again, then a blinking READY before control is given. Enemies wait until it ends.

var player: Player
var enemies: Array[Enemy] = []
var title: String
var definition: IntroDefinition
## The warehouse door Hope comes out of.
var door: Node3D

var _time := 0.0
var _ready_time := 0.0
var _turned := 0.0
var _shut := 0.0
var _title := Label.new()
var _prompt := Label.new()


func _ready() -> void:
	player.position.z = definition.start_depth
	_face_camera(1.0)
	player.reset_physics_interpolation()
	player.set_physics_process(false)
	for enemy in enemies:
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	_setup_label(_title, title, 44, -250.0)
	_setup_label(_prompt, "READY", 72, -120.0)
	_prompt.visible = false


func _physics_process(delta: float) -> void:
	_time += delta
	if not _come_out(delta) or _time < definition.title_time:
		return
	_ready_time += delta
	_prompt.visible = int(_ready_time * definition.blink_rate * 2.0) % 2 == 0
	if _ready_time >= definition.ready_time:
		finish()


## Door, walk and turn. True once Hope stands on the route.
func _come_out(delta: float) -> bool:
	var opened := (_time - definition.wait_time) / definition.door_time
	if player.position.z < 0.0:
		Warehouse.open(door, opened)
	else:
		_shut += delta / definition.door_time
		Warehouse.open(door, 1.0 - _shut)
	var state := HopeVisual.State.IDLE
	var arrived := false
	if opened >= 1.0:
		if player.position.z < 0.0:
			player.position.z = move_toward(player.position.z, 0.0, definition.walk_speed * delta)
			state = HopeVisual.State.RUN
		else:
			_turned += delta / definition.turn_time
			_face_camera(1.0 - smoothstep(0.0, 1.0, _turned))
			arrived = _turned >= 1.0
	player.visual.animate(state, player.facing, delta)
	return arrived


## Turns all of Hope from the side view; 1 faces the camera.
func _face_camera(amount: float) -> void:
	player.rotation.y = -player.facing * ConfigService.animation.turn_angle * amount


## Gives control and wakes the enemies.
func finish() -> void:
	Warehouse.open(door, 0.0)
	player.position.z = 0.0
	player.rotation.y = 0.0
	player.set_physics_process(true)
	for enemy in enemies:
		enemy.process_mode = Node.PROCESS_MODE_INHERIT
	queue_free()


func _setup_label(label: Label, text: String, size: int, top: float) -> void:
	label.text = text
	label.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	label.add_theme_font_size_override("font_size", size)
	label.add_theme_color_override("font_outline_color", Color(0.04, 0.05, 0.12))
	label.add_theme_constant_override("outline_size", 12)
	label.set_anchors_and_offsets_preset(Control.PRESET_CENTER)
	label.grow_horizontal = Control.GROW_DIRECTION_BOTH
	label.offset_top = top
	add_child(label)
