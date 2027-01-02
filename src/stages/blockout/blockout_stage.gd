extends Node3D
## Stages 01 to 11: the route built from gamedata/stages/ with its detours, surroundings and enemies,
## and its boss if it has one yet. Falling into a pit returns Hope to the last checkpoint. At the end a gate shuts Hope
## into the arena, a closed room.

## Right on the ground: the opening holds Hope without physics, so any gap would show as a fall.
const SPAWN := Vector3.ZERO
## The arena, measured from the gate as in Stage 00.
const TRIGGER := 2.3
const STOP := 3.3
const DOOR_TIME := 0.7
const WARNING_TIME := 2.6
const DROP_TIME := 0.55
const FILL_TIME := 1.4
## How far before the gate, and past it, the camera goes into the light of an arena without current.
const DUSK := Vector2(-7.0, 1.0)
## How far from the far wall the boss lands.
const BOSS_INSET := 4.0
## Ground drawn past both ends of the route, so the camera never shows its edge.
const APRON := 16.0
const ArenaDecor := preload("res://src/stages/arena/decor/arena_decor.gd")
## The track of every boss fight, Stage 00's.
const BOSS_TRACK := preload("res://scenes/stages/stage_00/boss_music.ogg")

enum Arena { OPEN, CLOSING, WARNING, SHUT }

## Two digits, as in the data file names.
@export var stage := "01"

var _end := 0.0
## The lowest walking surface.
var _low := 0.0
## Each pit: from X, to X, the ground around it.
var _pits: Array[Vector3] = []
var _arena := Arena.OPEN
var _arena_time := 0.0
## The gate's X and the floor under it.
var _door := Vector2.ZERO
var _gate := BossGate.new()
var _room: ArenaDefinition
## The one in the far wall, which some bosses come in by; null if the wall is solid.
var _far_door: ArenaDoor
var _banner: WarningBanner
var _layer := CanvasLayer.new()
var _alarm := AudioStreamPlayer.new()
var _blocks: Array[Dictionary] = []
var _player: Player
var _camera := Camera3D.new()
var _message := Label.new()
var _checkpoint := 0
var _checkpoints: Array[CheckpointDefinition] = []
var _floors: Array[FloorDefinition] = []
var _backgrounds := StageBackgrounds.new()
var _plan: RoutePlan
var _zones: Array[DressingZone] = []
var _landmarks: Array[LandmarkDefinition] = []
var _briefing: StageBriefing
var _mood := StageMood.new()
var _intro: StageIntro
## Tests of the route switch the opening off, before adding the stage.
var play_intro := true
## Null on a stage whose boss is not built.
var _boss: BossEncounter
var _exit: StageExit
var _music: StageMusic
## How far the camera stands during the fight, and how much higher; a tall boss asks for both.
## The least the boss asks for.
var _arena_distance := 0.0
var _arena_rise := 0.0
## The change of scenery after CHORUS.
var _shift: CoreShift
## Whether the fight is with CHORUS's final form; falling to it starts that fight again.
var _final_form := false


func _ready() -> void:
	for row in _table("checkpoints", CheckpointDefinition.schema()):
		_checkpoints.append(CheckpointDefinition.from_row(row))
	for row in _table("floor", FloorDefinition.schema()):
		_floors.append(FloorDefinition.from_row(row))
		_floors[-1].cliffs = true
	_read_blocks()
	_read_dressing()
	_room = ArenaDefinition.from_values(_values("arena", ArenaDefinition.schema()))
	_build_blocks()
	_build_scenery()
	_build_boundaries()
	_build_arena()
	_player = Player.new()
	_player.position = SPAWN
	add_child(_player)
	_player.died.connect(func() -> void: _on_player_died.call_deferred())
	_build_surroundings()
	var enemies := _build_enemies()
	_camera.fov = ConfigService.camera.fov
	add_child(_camera)
	_camera.position = _camera_goal()
	_camera.reset_physics_interpolation()
	_camera.make_current()
	_mood.follow(_camera)
	_build_backgrounds()
	_build_weather()
	_build_music()
	_build_hud()
	_build_boss()
	_build_pause_menu(enemies)
	_build_debug_menu()
	if play_intro:
		_build_intro(enemies)


func _exit_tree() -> void:
	Paint.mood = {}


func _physics_process(delta: float) -> void:
	if _checkpoint + 1 < _checkpoints.size() and _player.is_on_floor():
		var next := _checkpoints[_checkpoint + 1].position
		if _player.position.x >= next.x and _player.position.y >= next.y - 1.0:
			_checkpoint += 1
	if _fallen():
		_return_to_checkpoint()
	if _boss == null:
		_run_arena(delta)
	_camera.position = _camera.position.lerp(_camera_goal(), 1.0 - exp(-ConfigService.camera.follow_rate * delta))
	if _boss != null:
		_camera.position += _boss.shake
		_light_arena()


## An arena whose boss waits asleep is in the dark until it gives it current.
func _light_arena() -> void:
	if _room.asleep_light >= 1.0:
		return
	var power := _boss.power()
	get_tree().call_group(ArenaDecor.DecorMotion.POWERED, "set_power", power)
	var inside := smoothstep(_door.x + DUSK.x, _door.x + DUSK.y, _camera.position.x)
	_mood.dim(lerpf(1.0, lerpf(_room.asleep_light, 1.0, power), inside))


## Well down a pit, or below everything.
func _fallen() -> bool:
	var at := _player.position
	for pit in _pits:
		if at.x > pit.x and at.x < pit.y and at.y < pit.z - 6.0 and at.y > pit.z - 12.0:
			return true
	return at.y < _low - 10.0


func _build_arena() -> void:
	var zone := DressingZone.at(_zones, _door.x + 1.0)
	_gate.position = Vector3(_door.x, _door.y, 0)
	_gate.steel = zone.trim
	_gate.plate = zone.trim.darkened(0.3)
	_gate.concrete = zone.base.darkened(0.15)
	add_child(_gate)
	_far_door = ArenaHall.build(self, _room, zone, _door, _end - _door.x)
	# Unseen: over the gate, so it cannot be climbed, and under the roof of the room.
	_add_block(Rect2(_door.x - 0.6, _door.y + 40.0, 1.2, 35.5))
	_add_block(Rect2(_door.x + 0.6, _door.y + _room.height + 3.0, _end - _door.x, 3.0))
	_alarm.stream = BossEncounter.ALARM
	add_child(_alarm)


## The fight in the arena, from gamedata/bosses/shared/encounter/units.csv.
func _build_boss() -> void:
	var unit := BossCatalog.unit_of(stage)
	if not unit.is_empty():
		_add_encounter(unit)


func _add_encounter(unit: Dictionary) -> void:
	var definition := BossDefinition.new()
	definition.name = unit["name"]
	definition.unit = unit["unit"]
	definition.door_x = _door.x
	definition.trigger_x = _door.x + TRIGGER
	definition.stop_x = _door.x + STOP
	var stats := BossStats.load_for(unit["unit"])
	_arena_distance = stats.values.get("arena_camera_distance", 0.0)
	_arena_rise = stats.values.get("arena_camera_rise", 0.0)
	definition.boss_x = _end - BOSS_INSET
	definition.arena_right = _end
	definition.door_time = DOOR_TIME
	definition.warning_time = WARNING_TIME
	definition.drop_time = stats.values.get("arrival_time", DROP_TIME)
	definition.fill_time = FILL_TIME
	definition.asleep = stats.values.get("asleep", 0.0) > 0.0
	_boss = BossEncounter.new()
	_boss.player = _player
	_boss.definition = definition
	_boss.floor_y = _door.y
	_boss.gate = _gate
	_boss.far_door = _far_door
	_boss.ceiling = _room.height
	add_child(_boss)
	_boss.phase_changed.connect(_on_boss_phase_changed.bind(unit))


## The stage track gives way to the fight's, and a destroyed boss leaves its chip and ends the stage.
func _on_boss_phase_changed(phase: BossEncounter.Phase, unit: Dictionary) -> void:
	var music := ConfigService.stage_00_music
	match phase:
		BossEncounter.Phase.CLOSING:
			_fade_music(music["fade_out_time"])
		BossEncounter.Phase.WARNING:
			_music = StageMusic.start(self, BOSS_TRACK, music["boss_volume_db"], music["fade_in_time"])
		BossEncounter.Phase.FILLING:
			if unit["unit"] == BossCatalog.FINAL_FORM["unit"]:
				_message.text = ""
		BossEncounter.Phase.WAITING:
			# The fight was called off: the stage track comes back.
			_fade_music(music["fade_out_time"])
			_build_music(music["fade_in_time"])
		BossEncounter.Phase.DEFEATED:
			_fade_music(music["fade_out_time"])
			_clear_stage(unit)


func _clear_stage(unit: Dictionary) -> void:
	_message.text = "%s DESTROYED" % unit["name"]
	# One she already has is not presented again.
	var won := ""
	if unit["chip"] != "-" and not ChipLoadout.has(unit["chip"]):
		won = unit["chip"]
		ChipLoadout.set_active(won, true)
	if unit["unit"] == "chorus":
		# Its head gone, the stage goes on: the room changes and its final form comes out.
		_shift = CoreShift.new(self, _door, _end - _door.x, _message)
		_shift.changed.connect(_start_final_form)
		add_child(_shift)
		return
	_exit = StageExit.new(ConfigService.stage_00_exit["delay"], ConfigService.stage_00_exit["fade_time"], won)
	add_child(_exit)


## Hope, whole again, takes her place in the shut arena and the final form's fight takes over.
func _start_final_form() -> void:
	_final_form = true
	_player.respawn(Vector3(_door.x + STOP, _door.y, 0))
	_player.facing = 1.0
	_player.heal_full()
	_fade_music(ConfigService.stage_00_music["fade_out_time"])
	_boss.queue_free()
	_add_encounter(BossCatalog.FINAL_FORM)
	_boss.start_shut()


## From CHORUS's final form she gets up where that fight began; anywhere else, at the last checkpoint.
func _on_player_died() -> void:
	if not _final_form:
		_return_to_checkpoint()
		return
	if is_instance_valid(_exit):
		_exit.queue_free()
	_message.text = ""
	_start_final_form()


func _fade_music(time: float) -> void:
	if is_instance_valid(_music):
		_music.fade_out(time)
		_music = null


func _in_arena() -> bool:
	return _boss.started() if _boss != null else _arena != Arena.OPEN


## The gate shuts behind Hope and the warning runs; then she has control again, inside.
func _run_arena(delta: float) -> void:
	_arena_time += delta
	match _arena:
		Arena.OPEN:
			if _player.position.x >= _door.x + TRIGGER and _player.position.y >= _door.y - 0.5 and _player.is_on_floor():
				_player.set_physics_process(false)
				_to(Arena.CLOSING)
		Arena.CLOSING:
			var there := _player.run_in(_door.x + STOP, delta)
			_gate.close(_arena_time / DOOR_TIME)
			if there and _arena_time >= DOOR_TIME:
				_banner = WarningBanner.new("STAGE %s BOSS" % stage, WARNING_TIME)
				_layer.add_child(_banner)
				# Headless runs have no audio output and would leak the playback on exit.
				if AudioServer.get_driver_name() != "Dummy":
					_alarm.play()
				_to(Arena.WARNING)
		Arena.WARNING:
			_banner.advance(_arena_time)
			_player.run_in(_door.x + STOP, delta)
			if _arena_time >= WARNING_TIME:
				_banner.queue_free()
				_player.velocity = Vector3.ZERO
				_player.set_physics_process(true)
				_message.text = "BOSS PENDING"
				_to(Arena.SHUT)


func _to(next: Arena) -> void:
	_arena = next
	_arena_time = 0.0


func _table(folder: String, schema: Array[ColumnSpec]) -> Array:
	var errors: PackedStringArray = []
	var rows := CsvTableLoader.load_table("res://gamedata/stages/%s/stage_%s.csv" % [folder, stage], schema, errors)
	for message in errors:
		push_error("Configuration error: " + message)
	return rows


static func block_schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.choice("kind", ["block", "ramp"]), ColumnSpec.number("x", -1000.0),
		ColumnSpec.number("y", -1000.0), ColumnSpec.number("width", 0.1), ColumnSpec.number("height", -1000.0),
	]


## Reads the blocks; the stage ends where the last one does.
func _read_blocks() -> void:
	_blocks.assign(_table("blocks", block_schema()))
	var routes: Array[RouteDefinition] = []
	for row in _table("routes", RouteDefinition.schema()):
		routes.append(RouteDefinition.from_row(row))
	_plan = RoutePlan.make(_blocks, routes)
	_blocks = _plan.blocks
	for row in _blocks:
		_end = maxf(_end, row["x"] + row["width"])
		_low = minf(_low, row["y"] + minf(row["height"], 0.0) if row["kind"] == "ramp" else row["y"])


func _build_blocks() -> void:
	for row in _blocks:
		var zone := Floor.zone_of(_floors, row["x"])
		if row["kind"] == "ramp":
			# `height` is how much it climbs from its left end; negative goes down.
			var shape := Vector4(row["x"], row["y"], row["x"] + row["width"], row["y"] + row["height"])
			Floor.ramp(self, shape, minf(shape.y, shape.w) - 6.0, zone)
		else:
			var block := Rect2(row["x"], row["y"], row["width"], row["height"])
			_add_block(block)
			# A thick "ledge" is a piece standing on the ground or over it, not ground itself.
			if (row["id"] as String).begins_with("ledge") and block.size.y >= Floor.LEDGE:
				RaisedBlock.build(self, block, zone)
				continue
			# A gallery under a street has no street of its own.
			if (row["id"] as String).begins_with("gallery"):
				zone = zone.as_kind("metal")
			Floor.build(self, block, zone)
	var map := GroundMap.make(_plan)
	for x: float in [-6.0 - APRON, _end]:
		var ground := map.near(clampf(x, -6.0, _end))
		Floor.build(self, Rect2(x, ground, APRON, 8.0), Floor.zone_of(_floors, maxf(x, -6.0)))


## Zones, signs, name and light of the stage, from gamedata/stages/dressing/.
func _read_dressing() -> void:
	for row in _table("dressing", DressingZone.schema()):
		_zones.append(DressingZone.from_row(row))
	for row in _table("dressing/landmarks", LandmarkDefinition.schema()):
		_landmarks.append(LandmarkDefinition.from_row(row))
	_briefing = StageBriefing.from_row(_values("dressing/briefing", StageBriefing.schema()))
	var values := _values("dressing/mood", StageMood.schema())
	Paint.mood = StageMood.paint(values, stage)
	_mood.setup(values, _zones)
	add_child(_mood)


## Detours, what waits on them and everything that stands around the route.
func _build_surroundings() -> void:
	var map := GroundMap.make(_plan)
	var signs := PackedFloat32Array()
	for mark in _landmarks:
		signs.append(mark.x)
	RouteBuilder.build(self, _plan, _zones, _floors, map, _player, signs)
	for reward in _plan.rewards:
		var item: Item = ExtraLife.new() if reward["kind"] == "life" else HealthCapsule.new(reward["kind"])
		item.position = reward["at"]
		add_child(item)
	var dressing := StageDressing.new()
	dressing.name = "Dressing%s" % stage
	dressing.zones = _zones
	dressing.map = map
	dressing.landmarks = _landmarks
	dressing.decks = _plan.platforms
	for row in _blocks:
		if (row["id"] as String).begins_with("ledge") and row["width"] <= 4.0:
			dressing.steps.append(Rect2(row["x"], row["y"], row["width"], row["height"]))
	for wall in _plan.walls:
		dressing.walls.append(wall["rect"])
	dressing.end_x = _end
	dressing.arena_from = _door.x - ArenaHall.FACADE
	dressing.origin = _briefing.origin
	add_child(dressing)
	dressing.build()


## From gamedata/stages/enemies/; a destroyed one stays destroyed after returning to a checkpoint.
func _build_enemies() -> Array[Enemy]:
	var enemies: Array[Enemy] = []
	for row in _table("enemies", EnemyPlacement.schema()):
		enemies.append(EnemyPlacement.from_row(row).spawn(self, _player))
	return enemies


## The stage card and mission selector own the player's location and objective.
func _pause_definition() -> PauseStageDefinition:
	var data := PauseStageDefinition.new()
	data.code = _briefing.code
	data.name = _briefing.title
	data.location = _briefing.location
	var schema_columns: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.text("briefing"), ColumnSpec.text("objective")]
	for row in CsvTableLoader.load_table("res://gamedata/stages/pause/diagnostics/briefings.csv", schema_columns, ConfigService.errors):
		if row["id"] == "stage_" + stage:
			data.briefing = row["briefing"]
			data.objective = row["objective"]
			break
	for mission in ConfigService.missions:
		if mission.id == "stage_" + stage:
			data.objective = mission.objective
			break
	data.threat = _boss.definition.name if _boss != null else "Hostile units"
	return data


func _build_pause_menu(enemies: Array[Enemy]) -> void:
	var menu := PauseMenu.new(_pause_definition(), ConfigService.chips)
	menu.opened.connect(func() -> void:
		var destroyed := 0
		for i in enemies.size():
			if not is_instance_valid(enemies[i]) or enemies[i].health <= 0.0:
				destroyed += 1
		menu.hope.refresh(_player)
		menu.stage.refresh(_checkpoints[_checkpoint].zone, _player.position.x / _end, destroyed, enemies.size()))
	add_child(menu)


## Solid ends, too high to jump.
func _build_boundaries() -> void:
	_add_block(Rect2(-16, 40, 10, 100)).add_to_group(Player.NO_WALL_JUMP_GROUP)
	_add_block(Rect2(_end, 400, 10, 500))


func _add_block(block: Rect2) -> StaticBody3D:
	var body := StaticBody3D.new()
	body.position = Vector3(block.position.x + block.size.x / 2.0, block.position.y - block.size.y / 2.0, 0.0)
	add_child(body)
	var shape := BoxShape3D.new()
	shape.size = Vector3(block.size.x, block.size.y, 3.0)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	return body


static func scenery_schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.choice("kind", ["gate", "pit"]),
		ColumnSpec.number("from_x", -1000.0), ColumnSpec.number("to_x", -1000.0),
		ColumnSpec.number("bottom", -1000.0), ColumnSpec.number("top", -1000.0),
	]


## The pits and the gate of the arena.
func _build_scenery() -> void:
	for row in _table("scenery", scenery_schema()):
		match row["kind"]:
			"pit":
				_pits.append(Vector3(row["from_x"], row["to_x"], row["bottom"]))
			"gate":
				_door = Vector2(row["from_x"], row["bottom"])


func _build_backgrounds() -> void:
	for row in _table("backgrounds", BackgroundDefinition.schema()):
		_backgrounds.zones.append(BackgroundDefinition.from_row(row))
	_backgrounds.camera = _camera
	_backgrounds.folder = "res://scenes/stages/stage_%s/backgrounds" % stage
	_backgrounds.end_x = _end - 8.0
	var path := "res://gamedata/stages/energy/stage_%s.csv" % stage
	if FileAccess.file_exists(path):
		var values := _values("energy", BackdropEnergy.schema())
		if not values.is_empty():
			_backgrounds.effect = BackdropEnergy.material(values)
	add_child(_backgrounds)


## Rain, on the stages that have a weather file; it stops indoors and in the passages under the route.
func _build_weather() -> void:
	var path := "res://gamedata/stages/weather/stage_%s.csv" % stage
	if not FileAccess.file_exists(path):
		return
	var errors: PackedStringArray = []
	var values := CsvTableLoader.load_values(path, Rain.schema(), errors)
	for message in errors:
		push_error("Configuration error: " + message)
	if values.is_empty():
		return
	var rain := Rain.new(values)
	rain.camera = _camera
	for zone in _zones:
		if zone.indoor():
			rain.shelters.append(Vector2(zone.from_x, zone.to_x))
	rain.shelters.append(Vector2(_door.x, _end + APRON))
	for passage in _plan.passages:
		rain.hollows.append(Rect2(passage["from"], passage["floor"] - 1.0, passage["to"] - passage["from"], passage["ground"] - passage["floor"]))
	add_child(rain)


## On the stages that have a track of their own.
func _build_music(fade_in: float = 0.0) -> void:
	var path := "res://scenes/stages/stage_%s/music.ogg" % stage
	if not ResourceLoader.exists(path):
		return
	var values := _values("music", [ColumnSpec.number("volume_db", -80.0)])
	if not values.is_empty():
		_music = StageMusic.start(self, load(path), values["volume_db"], fade_in)


func _build_hud() -> void:
	add_child(_layer)
	var hud := PlayerHud.new()
	_layer.add_child(hud)
	_player.health_changed.connect(hud.set_health)
	_player.power_changed.connect(hud.set_power)
	_message.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	_message.grow_horizontal = Control.GROW_DIRECTION_BOTH
	_message.offset_top = 120
	_message.add_theme_font_size_override("font_size", 28)
	_layer.add_child(_message)


## The same opening as Stage 00, without its door.
func _build_intro(enemies: Array[Enemy]) -> void:
	_intro = StageIntro.new()
	_intro.player = _player
	_intro.enemies = enemies
	_intro.code = _briefing.code
	_intro.title = _briefing.title
	_intro.location = _briefing.location
	_intro.definition = ConfigService.stage_00_intro
	add_child(_intro)


## A schema's values from one `key,value` file of the stage.
func _values(folder: String, schema: Array[ColumnSpec]) -> Dictionary:
	var errors: PackedStringArray = []
	var values := CsvTableLoader.load_values("res://gamedata/stages/%s/stage_%s.csv" % [folder, stage], schema, errors)
	for message in errors:
		push_error("Configuration error: " + message)
	return values


func _camera_goal() -> Vector3:
	var framing := ConfigService.camera
	if _in_arena():
		# The whole room has to stay in play.
		var aspect := get_viewport().get_visible_rect().size.aspect() if is_inside_tree() else CameraDefinition.ARENA_ASPECT
		return Vector3((_door.x + _end) / 2.0, _door.y + framing.height_offset + _arena_rise,
			framing.arena_distance(_end - _door.x, aspect, _arena_distance))
	var x := clampf(_player.position.x + _player.facing * framing.look_ahead, 0.0, _end - 8.0)
	# Held above the lowest floor, so a fall never shows under the ground.
	return Vector3(x, maxf(_player.position.y, _low) + framing.height_offset, framing.distance)


func _return_to_checkpoint() -> void:
	_player.respawn(_checkpoints[_checkpoint].position)
	_player.heal_full()
	if _final_form:
		# Back to the head's fight, and the stage's own track.
		_final_form = false
		_boss.queue_free()
		_gate.close(0.0)
		_player.set_physics_process(true)
		_fade_music(ConfigService.stage_00_music["fade_out_time"])
		_build_music(ConfigService.stage_00_music["fade_in_time"])
		_build_boss()
	if _boss != null:
		_boss.reset()
		if is_instance_valid(_exit):
			_exit.queue_free()
		if is_instance_valid(_shift):
			_shift.queue_free()
		_message.text = ""
	elif _arena != Arena.OPEN:
		if is_instance_valid(_banner):
			_banner.queue_free()
		_alarm.stop()
		_gate.close(0.0)
		_player.set_physics_process(true)
		_message.text = ""
		_to(Arena.OPEN)


## Debug tool: moves Hope to any checkpoint.
func _build_debug_menu() -> void:
	var menu := DebugMenu.new()
	var picker := CheckpointPicker.new(_checkpoints)
	picker.picked.connect(func(index: int) -> void:
		menu.close()
		if is_instance_valid(_intro) and not _intro.is_queued_for_deletion():
			_intro.finish()
		_checkpoint = index
		_message.text = ""
		_return_to_checkpoint()
		_camera.position = _camera_goal()
		_camera.reset_physics_interpolation())
	menu.add_tab("Checkpoints", picker, picker.cards[0])
	menu.opened.connect(func() -> void:
		picker.set_current(_checkpoint)
		picker.cards[_checkpoint].grab_focus())
	add_child(menu)
	ChipPicker.add_to(menu, _player)
	StagePicker.add_to(menu)
	if BossCatalog.unit_of(stage).get("unit") == "chorus":
		_add_final_form_tab(menu)
	_build_free_camera(menu)


## Debug tool: straight to CHORUS's final form, without destroying its head first.
func _add_final_form_tab(menu: DebugMenu) -> void:
	var button := Button.new()
	button.text = "Fight CHORUS's final form"
	DebugMenu.highlight(button)
	button.pressed.connect(func() -> void:
		menu.close()
		if is_instance_valid(_intro) and not _intro.is_queued_for_deletion():
			_intro.finish()
		_message.text = ""
		# Out of the tree now, or its hall would come back over the new core.
		if is_instance_valid(_shift) and _shift.is_inside_tree():
			remove_child(_shift)
		_return_to_checkpoint()
		_shift = CoreShift.new(self, _door, _end - _door.x, _message, true)
		add_child(_shift)
		_start_final_form()
		_camera.position = _camera_goal()
		_camera.reset_physics_interpolation())
	menu.add_tab("Final form", button, button)


## Added after the menu, so it hears F1 first while it is roaming.
func _build_free_camera(menu: DebugMenu) -> void:
	var free := FreeCamera.new()
	free.definition = ConfigService.free_camera
	free.stage_camera = _camera
	free.hope = _player
	free.backgrounds = _backgrounds
	var top := _low
	for row in _blocks:
		top = maxf(top, row["y"])
	free.bounds = Rect2(0.0, _low - 2.0, _end - 8.0, top - _low + 8.0)
	add_child(free)
	var panel := FreeCameraPanel.new()
	panel.picked.connect(func() -> void:
		menu.close()
		free.start())
	menu.add_tab("Free camera", panel, panel.button)
