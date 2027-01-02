extends Node3D
## A closed room, the size of a boss arena and framed as one, to try the chips against any enemy or
## boss. Its menu (Start, Esc or F1) picks what is
## in it; values in gamedata/debug/lab/.

const BossPicker := preload("boss_picker.gd")
const LabOptions := preload("lab_options.gd")
const LabPanel := preload("lab_panel.gd")
const LabRoom := preload("lab_room.gd")
const StageArena := preload("stage_arena.gd")

var _values := {}
var _width := 0.0
## The arena the room copies, as StageArena measures it.
var _arena := {}
## The room with its collision, built again when the arena changes.
var _room: Node3D
var _slots := PackedFloat32Array()
var _mix: Array[String] = []

## Everything spawned hangs from here, with its shots and wrecks, so one free clears it all.
var _pack := Node3D.new()
var _roster: Array[String] = []
var _unit: Dictionary = {}
## The stage of the boss picked, in two digits.
var _stage := ""
## The only attack it uses, or -1 for all of them.
var _only := -1
var _boss: Boss
var _bar: BossHealthBar

var _player: Player
var _camera := Camera3D.new()
var _menu := DebugMenu.new()
var _options := LabOptions.new()
var _panel := LabPanel.new()
var _bosses := BossPicker.new()
var _layer := CanvasLayer.new()
var _trembling := 0.0
## Where the camera is, before any shake.
var _view: Vector3


func _ready() -> void:
	_read_data()
	_fit_room()
	add_child(_pack)
	_player = Player.new()
	_player.position = Vector3(_arena["start_x"], 0, 0)
	add_child(_player)
	_player.died.connect(func() -> void: _restart.call_deferred())
	_camera.fov = ConfigService.camera.fov
	add_child(_camera)
	_view = _camera_goal()
	_camera.position = _view
	_camera.make_current()
	_build_hud()
	_build_menu()
	_menu.open.call_deferred()


func _exit_tree() -> void:
	ChipLoadout.no_cooldown = false


func _physics_process(delta: float) -> void:
	_trembling = maxf(_trembling - delta, 0.0)
	_view = _view.lerp(_camera_goal(), 1.0 - exp(-ConfigService.camera.follow_rate * delta))
	_camera.position = _view + Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * BossEncounter.SHAKE * _trembling
	if is_instance_valid(_bar):
		_bar.share = maxf(_boss.health, 0.0) / _boss.visual.definition.health


## Start and Esc open the menu; it closes itself with them.
func _input(event: InputEvent) -> void:
	if event.is_action_pressed("back") and not _menu.is_open() and not get_tree().paused:
		_menu.open()
		get_viewport().set_input_as_handled()


func _camera_goal() -> Vector3:
	# Still and with the whole room in view, as in an arena.
	var framing := ConfigService.camera
	return Vector3(_width / 2.0, framing.height_offset + _arena["camera_rise"],
		framing.arena_distance(_width, get_viewport().get_visible_rect().size.aspect(), _arena["camera_distance"]))


func _read_data() -> void:
	var errors: PackedStringArray = []
	_values = CsvTableLoader.load_values("res://gamedata/debug/lab/lab.csv", [ColumnSpec.text("stage"),
		ColumnSpec.number("open_height", 6.0)], errors)
	for row in CsvTableLoader.load_table("res://gamedata/debug/lab/slots.csv",
			[ColumnSpec.id("id"), ColumnSpec.number("x")], errors):
		_slots.append(row["x"])
	for row in CsvTableLoader.load_table("res://gamedata/debug/lab/mix.csv",
			[ColumnSpec.id("id"), ColumnSpec.choice("kind", EnemyPlacement.KINDS)], errors):
		_mix.append(row["kind"])
	for message in errors:
		push_error("Configuration error: " + message)


## The room of the stage of the boss picked, or the one enemies are tried in.
func _fit_room() -> void:
	var arena: Dictionary = StageArena.measure(_values["stage"] if _unit.is_empty() else _stage, _unit.get("unit", ""))
	if arena == _arena:
		return
	_arena = arena
	_width = arena["width"]
	if _room != null:
		remove_child(_room)
		_room.queue_free()
	_room = Node3D.new()
	add_child(_room)
	var shell := LabRoom.new()
	_room.add_child(shell)
	shell.build(_width, _arena["lid"] if _arena["roofed"] else _values["open_height"])
	# Both walls can be slid down and jumped off.
	_add_solid(Rect2(-10, 40, 10, 40))
	_add_solid(Rect2(_width, 40, 10, 40))
	_add_solid(Rect2(-1, 0, _width + 2.0, 2.0))
	# Unseen where the room is taller: it keeps Hope in view.
	_add_solid(Rect2(0, _arena["lid"] + 2.0, _width, 2.0))


## `rect` by its top left corner, as the stage blocks are.
func _add_solid(rect: Rect2) -> void:
	var body := StaticBody3D.new()
	body.position = Vector3(rect.position.x + rect.size.x / 2.0, rect.position.y - rect.size.y / 2.0, 0.0)
	var shape := BoxShape3D.new()
	shape.size = Vector3(rect.size.x, rect.size.y, 3.0)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	body.add_child(collision)
	_room.add_child(body)


func _build_hud() -> void:
	add_child(_layer)
	var hud := PlayerHud.new()
	_layer.add_child(hud)
	_player.health_changed.connect(hud.set_health)
	_player.power_changed.connect(hud.set_power)
	var hint := Label.new()
	hint.text = "LAB   ·   Start / Esc: menu"
	hint.set_anchors_and_offsets_preset(Control.PRESET_CENTER_TOP)
	hint.grow_horizontal = Control.GROW_DIRECTION_BOTH
	hint.offset_top = 16
	_layer.add_child(hint)


func _build_menu() -> void:
	_panel.enemy_added.connect(_add_enemy)
	_panel.mix_requested.connect(func() -> void:
		_unit = {}
		_roster.assign(_mix)
		_restart()
		_menu.close())
	_panel.respawn_requested.connect(func() -> void:
		_restart()
		_menu.close())
	_panel.clear_requested.connect(func() -> void:
		_unit = {}
		_roster.clear()
		_restart())
	_panel.play_requested.connect(_menu.close)
	_panel.exit_requested.connect(func() -> void:
		_menu.close()
		SceneRouter.go_to_title())
	_options.attack.toggled.connect(func(on: bool) -> void:
		for child in _pack.get_children():
			if child is Enemy:
				(child as Enemy).passive = not on)
	_options.no_cooldown.toggled.connect(func(on: bool) -> void: ChipLoadout.no_cooldown = on)
	_options.invulnerable.toggled.connect(func(on: bool) -> void: _player.invulnerable = on)
	_menu.add_tab("Options", _options, _options.attack)
	_menu.add_tab("Enemies", _panel, _panel.first)
	_bosses.picked.connect(_fight_boss)
	_bosses.attack_changed.connect(_use_only)
	_menu.add_tab("Bosses", _bosses, _bosses.first)
	ChipPicker.add_to(_menu, _player)
	add_child(_menu)


func _fight_boss(unit: Dictionary, stage: String, attack: int) -> void:
	_unit = unit
	_stage = stage
	_use_only(attack)
	_roster.clear()
	_restart()
	_menu.close()


## The only attack of the boss, -1 for all; one already in the room takes it from its next attack.
func _use_only(attack: int) -> void:
	_only = attack
	if is_instance_valid(_boss):
		_boss.forced_attack = attack
	# Picked to see that attack: it has to throw it.
	if attack >= 0:
		_options.attack.button_pressed = true


func _add_enemy(kind: String) -> void:
	if not _unit.is_empty():
		_unit = {}
		_restart()
	_roster.append(kind)
	_spawn_enemy(_roster.size() - 1)
	_panel.show_roster(_roster)


## Hope and everything in the room, back as picked.
func _restart() -> void:
	_pack.queue_free()
	_pack = Node3D.new()
	add_child(_pack)
	if is_instance_valid(_bar):
		_bar.queue_free()
	_bar = null
	_boss = null
	_fit_room()
	_view = _camera_goal()
	_player.respawn(Vector3(_arena["start_x"], 0, 0))
	_player.heal_full()
	for index in _roster.size():
		_spawn_enemy(index)
	if not _unit.is_empty():
		_spawn_boss()
	else:
		_bosses.clear()
	_panel.show_roster(_roster)


func _spawn_enemy(index: int) -> void:
	var placement := EnemyPlacement.new()
	placement.kind = _roster[index]
	placement.position = Vector2(_slots[index % _slots.size()], 0.0)
	placement.spawn(_pack, _player).passive = not _options.attack.button_pressed


## Without the gate, the warning or the victory pose: it is there and fighting.
func _spawn_boss() -> void:
	_boss = BossCatalog.create(_unit["unit"])
	_boss.target = _player
	_boss.floor_y = 0.0
	_boss.arena_left = 0.0
	_boss.arena_right = _width
	_boss.ceiling = _arena["lid"]
	_boss.position = Vector3(_arena["boss_x"], 0, 0)
	_pack.add_child(_boss)
	_boss.visual.facing = -1.0
	_boss.forced_attack = _only
	_boss.passive = not _options.attack.button_pressed
	_boss.crashed.connect(func() -> void: _trembling = 0.35)
	_boss.defeated.connect(func() -> void: _bar.queue_free())
	_boss.arrive()
	_boss.active = true
	_bar = BossHealthBar.new()
	_bar.boss_name = _unit["name"]
	_bar.unit = _unit["unit"]
	_bar.share = 1.0
	_layer.add_child(_bar)
