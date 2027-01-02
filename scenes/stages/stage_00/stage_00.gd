extends Node3D
## Stage 00, Dead Signal: the ruined city. Collision is built from the lists below.

## Right on the ground: the opening holds Hope without physics, so any gap would show as a fall.
const SPAWN := Vector3.ZERO
## Solid blocks on the play plane: left edge, top edge, width, height.
const BLOCKS: Array[Rect2] = [
	# A: warehouse
	Rect2(-6, 0, 24, 4),
	# B: street
	Rect2(21, 0, 17, 4), Rect2(41, 0, 18, 4),
	Rect2(62, 0, 35, 4), Rect2(100, 0, 9, 4), Rect2(112, 0, 7, 4), Rect2(122, 0, 4, 14),
	# C: metro. The collapsed building (first block) forces the way down.
	Rect2(132, 20, 44, 23), Rect2(126, -8, 22, 4), Rect2(151, -8, 18, 4),
	Rect2(172, -8, 8, 4), Rect2(180, -6, 3, 6), Rect2(183, -4, 3, 8),
	Rect2(186, -2, 3, 10),
	# D: street, second part
	Rect2(189, 0, 20, 12), Rect2(212, 0, 31, 12), Rect2(246, 0, 32, 12), Rect2(281, 0, 12, 12),
	Rect2(296, 0, 4, 12),
	# E: sewers, with room for LANDCRUSHER; the way out is ROAD_UP
	Rect2(312, 20, 20, 21), Rect2(309, -6, 20, 8),
	# F: back in the city, with the communications station
	Rect2(338, 0, 20, 12),
]
## Ceilings climbing to the way out of the underground: X and lower edge at the start, then at the
## exit portal's lintel.
const CEILING_RAMPS: Array[Vector4] = [Vector4(176, -3, 189, 4.1), Vector4(332, -1, 338.6, 4.5)]
## Slanted sides of a drop: the X of the edge, its top, how far the foot reaches out and its height.
const SLOPES: Array[Rect2] = [Rect2(126, 0, 1.6, 8), Rect2(309, -2.5, 1.2, 3.5)]
## The road going down into the sewers: X and Y of its upper end, then of its lower one.
const ROAD_DOWN := Vector4(300, 0, 309, -2.5)
## The road before the sewers, as before the metro: it turns to the back on the last block, and the way
## down past it is left broken.
const SEWER_TURN := Vector3(296.0, 300.0, 2.5)
## The climb out of the sewers up to the station, the same way.
const ROAD_UP := Vector4(329, -6, 338, 0)
## The road before the metro: from this X it turns to the back, on ground that ends at the second, with
## this radius. The branch_road prop carries it on.
const ROAD_BREAK := Vector3(122.0, 126.0, 2.5)
## Past the metro the road comes in from the back: its ground starts at this X, it is straight from the
## second and turns with this radius. The branch_road_in prop brings it there.
const ROAD_ARRIVAL := Vector3(189.0, 193.0, 2.5)
## What is left of the road in front of the closed tunnel, and the unseen stop at its barriers.
const TUNNEL_LEDGE := Rect2(129.2, 0, 2.8, 0.9)
const TUNNEL_STOP := Rect2(130.1, 4.6, 1.9, 4.6)
## Solid ends of the stage: too high to jump and without wall jump, so Hope cannot leave it.
const BOUNDARIES: Array[Rect2] = [Rect2(-16, 12, 10, 24), Rect2(358, 12, 10, 24)]
## Blocks topping out higher than this are ceilings of the underground zones.
const FLOOR_MAX_TOP := 16.0
## Unseen lid over the boss's arena, so climbing its walls never leads out of it.
const ARENA_ROOF := Rect2(338.6, 10, 19.4, 3)
const FALL_LIMIT := -16.0
const GOAL_X := 348.0
const CAMERA_MIN := Vector2(0.0, -5.8)
const CAMERA_MAX := Vector2(352.0, 10.6)

## Tests of the route switch the opening off, before adding the stage.
var play_intro := true

var _player: Player
var _camera := Camera3D.new()
var _message := Label.new()
var _checkpoint := 0
var _checkpoints := ConfigService.stage_00_checkpoints
var _intro: StageIntro
var _boss := BossEncounter.new()
var _music: StageMusic
var _backgrounds := StageBackgrounds.new()
var _exit: StageExit


func _ready() -> void:
	_build_sky()
	for block in BLOCKS:
		if block.position.y > FLOOR_MAX_TOP:
			_hide_meshes(_add_block(block))
			Ceiling.build(self, block, Ceiling.zone_of(ConfigService.stage_00_ceiling, block.position.x))
			continue
		# The plain block stays only as collision under the zone's floor.
		_hide_meshes(_add_block(block))
		var road_end := ROAD_BREAK if is_equal_approx(block.end.x, ROAD_BREAK.y) else Vector3.ZERO
		if is_equal_approx(block.end.x, SEWER_TURN.y):
			road_end = SEWER_TURN
		var road_start := ROAD_ARRIVAL if is_equal_approx(block.position.x, ROAD_ARRIVAL.x) else Vector3.ZERO
		Floor.build(self, block, Floor.zone_of(ConfigService.stage_00_floor, block.position.x), road_end, _track_level(block.position.x), road_start, road_end != SEWER_TURN)
	_hide_meshes(_add_block(TUNNEL_LEDGE))
	# Past the gap it is the building's ground, in the warehouse's finish.
	Floor.build(self, TUNNEL_LEDGE, ConfigService.stage_00_floor[0])
	var stop := _add_block(TUNNEL_STOP)
	_hide_meshes(stop)
	stop.add_to_group(Player.NO_WALL_JUMP_GROUP)
	for ramp in CEILING_RAMPS:
		Ceiling.ramp(self, ramp, Ceiling.zone_of(ConfigService.stage_00_ceiling, ramp.x))
	Floor.ramp(self, ROAD_DOWN, -12.0, Floor.zone_of(ConfigService.stage_00_floor, ROAD_DOWN.x), SEWER_TURN)
	Floor.ramp(self, ROAD_UP, -14.0, Floor.zone_of(ConfigService.stage_00_floor, ROAD_UP.x))
	for wall in ConfigService.stage_00_walls:
		BackWall.build(self, wall, _roofline(wall.from_x, wall.to_x))
	for slope in SLOPES:
		Floor.slope(self, slope, Floor.zone_of(ConfigService.stage_00_floor, slope.position.x - 0.1))
	# Only the start refuses the wall jump; the far end is a wall of the boss's arena, to be climbed.
	var start_stop := _add_block(BOUNDARIES[0])
	start_stop.add_to_group(Player.NO_WALL_JUMP_GROUP)
	# Nothing is drawn there: a shot fired back flies on out of view.
	start_stop.add_to_group(Shot.UNSEEN_GROUP)
	_add_block(BOUNDARIES[1])
	# The warehouse is what is seen of the first boundary; its plain block stays only as collision.
	var start_wall := get_child(get_child_count() - BOUNDARIES.size())
	_hide_meshes(start_wall)
	# The same at the other end, under the station's wall.
	_hide_meshes(get_child(get_child_count() - 1))
	_hide_meshes(_add_block(ARENA_ROOF))
	var door := Warehouse.build(self, BOUNDARIES[0], SPAWN.x, SPAWN.y)
	PerimeterWall.build(self, BOUNDARIES[1], 0.0)
	for prop in ConfigService.stage_00_props:
		CityProps.build(self, prop)
	ArenaFence.build(self, BOUNDARIES[1].position.x - 19.2, BOUNDARIES[1].position.x, 0.0)
	_player = Player.new()
	_player.position = SPAWN
	add_child(_player)
	var enemies: Array[Enemy] = []
	for placement in ConfigService.stage_00_enemies:
		enemies.append(placement.spawn(self, _player, _ceiling_rise(placement.position.x)))
	_player.died.connect(_on_player_died)
	_camera.fov = ConfigService.camera.fov
	add_child(_camera)
	_camera.position = _camera_goal()
	_camera.reset_physics_interpolation()
	_camera.make_current()
	_boss.player = _player
	_boss.definition = ConfigService.stage_00_boss
	add_child(_boss)
	_build_backgrounds()
	var air := AirDust.new()
	air.camera = _camera
	add_child(air)
	_music = StageMusic.start(self, preload("res://scenes/stages/stage_00/music.ogg"), ConfigService.stage_00_music["volume_db"])
	_boss.phase_changed.connect(_on_boss_phase_changed)
	_build_hud()
	_build_pause_menu(enemies)
	_build_debug_menu()
	if play_intro:
		_intro = StageIntro.new()
		_intro.player = _player
		_intro.door = door
		_intro.enemies = enemies
		_intro.code = ConfigService.stage_00_pause.code
		_intro.title = ConfigService.stage_00_pause.name
		_intro.location = ConfigService.stage_00_pause.location
		_intro.definition = ConfigService.stage_00_intro
		add_child(_intro)
		# Opens framed on Hope, still inside the building.
		_camera.position = _camera_goal()
		_camera.reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	if _checkpoint + 1 < _checkpoints.size() and _player.is_on_floor() and _player.position.x >= _checkpoints[_checkpoint + 1].position.x:
		_checkpoint += 1
	if _player.position.y < FALL_LIMIT:
		_player.respawn(_checkpoints[_checkpoint].position)
	_camera.position = _camera.position.lerp(_camera_goal(), 1.0 - exp(-ConfigService.camera.follow_rate * delta)) + _boss.shake
	if _player.position.x > GOAL_X and not _boss.started():
		_message.text = "COMMUNICATIONS STATION REACHED\nPress Esc to open the menu"


## The stage track leaves as the gate shuts, and the boss's comes in with the warning.
func _on_boss_phase_changed(phase: BossEncounter.Phase) -> void:
	var music := ConfigService.stage_00_music
	if phase == BossEncounter.Phase.CLOSING:
		_music.fade_out(music["fade_out_time"])
	elif phase == BossEncounter.Phase.WARNING:
		_music = StageMusic.start(self, preload("res://scenes/stages/stage_00/boss_music.ogg"), music["boss_volume_db"], music["fade_in_time"])
	elif phase == BossEncounter.Phase.DEFEATED:
		_music.fade_out(music["fade_out_time"])
		_message.text = "LANDCRUSHER DESTROYED\nCOMMUNICATIONS STATION REACHED"
		_exit = StageExit.new(ConfigService.stage_00_exit["delay"], ConfigService.stage_00_exit["fade_time"])
		add_child(_exit)
	elif phase == BossEncounter.Phase.WAITING:
		# The fight was called off: the stage track comes back.
		if is_instance_valid(_music):
			_music.fade_out(music["fade_out_time"])
		_music = StageMusic.start(self, preload("res://scenes/stages/stage_00/music.ogg"), music["volume_db"], music["fade_in_time"])


## Deferred, so whatever dealt the last hit finishes first.
func _on_player_died() -> void:
	_return_to_checkpoint.call_deferred()


func _return_to_checkpoint() -> void:
	_player.respawn(_checkpoints[_checkpoint].position)
	_player.heal_full()
	if _boss.started():
		_boss.reset()
		if is_instance_valid(_exit):
			_exit.queue_free()
		_message.text = ""
		_camera.position = _camera_goal()
		_camera.reset_physics_interpolation()


func _build_pause_menu(enemies: Array[Enemy]) -> void:
	var menu := PauseMenu.new(ConfigService.stage_00_pause, ConfigService.chips)
	# The list keeps freed enemies, so its size stays the stage's total.
	var total := enemies.size()
	menu.opened.connect(func() -> void:
		var destroyed := 0
		for i in total:
			if not is_instance_valid(enemies[i]) or enemies[i].health <= 0.0:
				destroyed += 1
		menu.hope.refresh(_player)
		menu.stage.refresh(_checkpoints[_checkpoint].zone, (_player.position.x - SPAWN.x) / (GOAL_X - SPAWN.x), destroyed, total))
	add_child(menu)


## Debug tool: moves Hope to any checkpoint with full health, skipping the opening.
func go_to_checkpoint(index: int) -> void:
	if is_instance_valid(_intro) and not _intro.is_queued_for_deletion():
		_intro.finish()
	_checkpoint = index
	_message.text = ""
	_return_to_checkpoint()
	_camera.position = _camera_goal()
	_camera.reset_physics_interpolation()


func _build_debug_menu() -> void:
	var menu := DebugMenu.new()
	var picker := CheckpointPicker.new(_checkpoints)
	picker.picked.connect(func(index: int) -> void:
		menu.close()
		go_to_checkpoint(index))
	menu.add_tab("Checkpoints", picker, picker.cards[0])
	menu.opened.connect(func() -> void:
		picker.set_current(_checkpoint)
		picker.cards[_checkpoint].grab_focus())
	add_child(menu)
	ChipPicker.add_to(menu, _player)
	StagePicker.add_to(menu)
	_build_free_camera(menu)


## Added after the menu, so it hears F1 first while it is roaming.
func _build_free_camera(menu: DebugMenu) -> void:
	var free := FreeCamera.new()
	free.definition = ConfigService.free_camera
	free.stage_camera = _camera
	free.hope = _player
	free.backgrounds = _backgrounds
	free.bounds = Rect2(CAMERA_MIN, CAMERA_MAX - CAMERA_MIN)
	add_child(free)
	var panel := FreeCameraPanel.new()
	panel.picked.connect(func() -> void:
		menu.close()
		free.start())
	menu.add_tab("Free camera", panel, panel.button)


func _camera_goal() -> Vector3:
	var framing := ConfigService.camera
	var focus := Vector2(_player.position.x + _player.facing * framing.look_ahead, _player.position.y + framing.height_offset)
	focus = focus.clamp(CAMERA_MIN, CAMERA_MAX)
	# The arena is framed still, and whole.
	if _boss.started():
		var arena := ConfigService.stage_00_boss
		return Vector3((arena.door_x + arena.arena_right) / 2.0, framing.height_offset,
			framing.arena_distance(arena.arena_right - arena.door_x, get_viewport().get_visible_rect().size.aspect()))
	return Vector3(focus.x, focus.y, framing.distance)


func _add_block(block: Rect2) -> StaticBody3D:
	var size := Vector3(block.size.x, block.size.y, 3.0)
	var body := StaticBody3D.new()
	body.position = Vector3(block.position.x + size.x / 2.0, block.position.y - size.y / 2.0, 0.0)
	add_child(body)
	var shape := BoxShape3D.new()
	shape.size = size
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	Shapes.box(body, size, Vector3.ZERO, Shapes.material(Color(0.22, 0.24, 0.29)))
	Shapes.box(body, Vector3(size.x, 0.12, 3.05), Vector3(0, size.y / 2.0 - 0.06, 0), Shapes.material(Color(0.5, 0.52, 0.56)))
	return body


## The level of the metro track behind the route at this X; NAN where there is none.
func _track_level(x: float) -> float:
	for wall in ConfigService.stage_00_walls:
		if wall.kind == "metro" and x >= wall.from_x and x < wall.to_x:
			return wall.floor_y
	return NAN


## How much the ceiling climbs per unit of X here; zero away from the ramps.
func _ceiling_rise(x: float) -> float:
	for ramp in CEILING_RAMPS:
		if x >= ramp.x and x <= ramp.z:
			return (ramp.w - ramp.y) / (ramp.z - ramp.x)
	return 0.0


## The lower edge of the roof between two X: level under a ceiling block, then up its ramp.
func _roofline(from: float, to: float) -> PackedVector2Array:
	for ramp in CEILING_RAMPS:
		if ramp.x > from and ramp.x < to:
			var rise := (ramp.w - ramp.y) / (ramp.z - ramp.x)
			return PackedVector2Array([Vector2(from, ramp.y), Vector2(ramp.x, ramp.y), Vector2(to, ramp.y + (to - ramp.x) * rise)])
	return PackedVector2Array([Vector2(from, FALL_LIMIT), Vector2(to, FALL_LIMIT)])


func _hide_meshes(body: Node) -> void:
	for mesh in body.find_children("*", "MeshInstance3D", false, false):
		(mesh as MeshInstance3D).visible = false


func _build_sky() -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_CANVAS
	environment.background_canvas_max_layer = -1
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.45, 0.45, 0.6)
	environment.fog_enabled = true
	environment.fog_light_color = Color(0.3, 0.16, 0.16)
	environment.fog_density = 0.008
	environment.glow_enabled = true
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, 0.5, 0)
	sun.light_color = Color(1.0, 0.85, 0.7)
	sun.shadow_enabled = true
	add_child(sun)


func _build_backgrounds() -> void:
	_backgrounds.camera = _camera
	_backgrounds.zones = ConfigService.stage_00_backgrounds
	_backgrounds.folder = "res://scenes/stages/stage_00/backgrounds"
	_backgrounds.end_x = CAMERA_MAX.x
	add_child(_backgrounds)


func _build_hud() -> void:
	var layer := CanvasLayer.new()
	add_child(layer)
	var help := Label.new()
	help.text = "Move A/D   Jump Space   Dash Shift   Shoot J (hold to charge)   Pause Esc"
	help.set_anchors_and_offsets_preset(Control.PRESET_BOTTOM_LEFT, Control.PRESET_MODE_MINSIZE, 16)
	help.grow_vertical = Control.GROW_DIRECTION_BEGIN
	layer.add_child(help)
	var hud := PlayerHud.new()
	layer.add_child(hud)
	_player.health_changed.connect(hud.set_health)
	_player.power_changed.connect(hud.set_power)
	_message.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_message.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_message.offset_top = 120
	_message.horizontal_alignment = HORIZONTAL_ALIGNMENT_CENTER
	_message.add_theme_font_size_override("font_size", 28)
	layer.add_child(_message)
