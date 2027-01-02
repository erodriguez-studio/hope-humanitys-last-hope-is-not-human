class_name StageIntro
extends CanvasLayer
## Opening of every stage: the title card, then a blinking READY, and only then control. Enemies wait until it
## ends. With a door, it rolls up under the card, Hope walks out toward the camera and turns to the route.

var player: Player
var enemies: Array[Enemy] = []
## What the title card reads: the stage's number, its name and where it is.
var code: String
var title: String
var location: String
var definition: IntroDefinition
## The warehouse door Hope comes out of; null on a stage where she already stands on the route.
var door: Node3D

var _time := 0.0
var _ready_time := 0.0
var _turned := 0.0
var _shut := 0.0
var _card: StageTitleCard
var _prompt := ReadyBanner.new()


func _ready() -> void:
	if door != null:
		player.position.z = definition.start_depth
		_face_camera(1.0)
		player.reset_physics_interpolation()
	player.set_physics_process(false)
	player.hold_sentinel(true)
	for enemy in enemies:
		enemy.process_mode = Node.PROCESS_MODE_DISABLED
	_card = StageTitleCard.new(code, title, location)
	add_child(_card)
	add_child(_prompt)


func _physics_process(delta: float) -> void:
	_time += delta
	var card_time := definition.title_time if door != null else definition.card_time
	if not _come_out(delta) or _time < card_time:
		_card.advance(_time, 0.0)
		return
	_ready_time += delta
	# The card goes as READY comes in.
	_card.advance(_time, _ready_time / StageTitleCard.EXIT_TIME)
	var wait := StageTitleCard.EXIT_TIME * 0.6
	if _ready_time > wait:
		player.hold_sentinel(false)
	_prompt.advance(_ready_time - wait, definition.ready_time - wait, definition.blink_rate)
	if _ready_time >= definition.ready_time:
		finish()


## Door, walk and turn. True once Hope stands on the route.
func _come_out(delta: float) -> bool:
	if door == null:
		player.visual.animate(HopeVisual.State.IDLE, player.facing, delta)
		return true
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
	if door != null:
		Warehouse.open(door, 0.0)
	player.position.z = 0.0
	player.rotation.y = 0.0
	player.set_physics_process(true)
	player.hold_sentinel(false)
	for enemy in enemies:
		enemy.process_mode = Node.PROCESS_MODE_INHERIT
	queue_free()
