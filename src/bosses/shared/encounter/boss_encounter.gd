class_name BossEncounter
extends Node3D
## The boss at the end of a stage: the gate shuts behind Hope, the alarm sounds off, the boss drops in, comes
## in by the door of the far wall or wakes up where it was, and its health fills; then control is given back and the fight runs until the boss is destroyed.

enum Phase { WAITING, CLOSING, WARNING, ARRIVING, FILLING, FIGHT, DEFEATED }

signal phase_changed(phase: Phase)

const SHAKE := 0.22
const ALARM := preload("audio/warning.wav")

var player: Player
var definition: BossDefinition
var floor_y := 0.0
## Height of the arena's roof over its floor.
var ceiling := 6.0
## Set before adding to use a gate the stage already dressed.
var gate: BossGate
## The door of the far wall, for a boss that comes in by it; null if the arena has none.
var far_door: ArenaDoor
var phase := Phase.WAITING
## Added to the camera while the ground trembles.
var shake := Vector3.ZERO

var _time := 0.0
var _trembling := 0.0
var _boss: Boss
var _layer := CanvasLayer.new()
var _banner: WarningBanner
var _bar: BossHealthBar
var _alarm := AudioStreamPlayer.new()


func _ready() -> void:
	if gate == null:
		gate = BossGate.new()
	gate.position = Vector3(definition.door_x, floor_y, 0)
	if gate.get_parent() == null:
		add_child(gate)
	add_child(_layer)
	_alarm.stream = ALARM
	_alarm.volume_db = definition.warning_volume_db
	add_child(_alarm)


func started() -> bool:
	return phase != Phase.WAITING


## How much current the arena has: none until a boss asleep in it gives it.
func power() -> float:
	if not definition.asleep:
		return 1.0
	return _boss.power() if is_instance_valid(_boss) else 0.0


## Straight to the warning, for a boss that follows another in the same shut arena, Hope already in place.
func start_shut() -> void:
	player.set_physics_process(false)
	gate.close(1.0)
	_warn()


func _physics_process(delta: float) -> void:
	_time += delta
	_trembling = maxf(_trembling - delta, 0.0)
	shake = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * SHAKE * _trembling
	match phase:
		Phase.WAITING:
			if player.position.x >= definition.trigger_x and player.position.y >= floor_y - 0.5 and player.is_on_floor():
				player.set_physics_process(false)
				if definition.asleep:
					_spawn()
				_to(Phase.CLOSING)
		Phase.CLOSING:
			var there := player.run_in(definition.stop_x, delta)
			gate.close(_time / definition.door_time)
			if there and _time >= definition.door_time:
				_warn()
		Phase.WARNING:
			_banner.advance(_time)
			player.run_in(definition.stop_x, delta)
			if _time >= definition.warning_time:
				_banner.queue_free()
				if _boss == null:
					_spawn()
				_to(Phase.ARRIVING)
		Phase.ARRIVING:
			player.run_in(definition.stop_x, delta)
			var share := minf(_time / definition.drop_time, 1.0)
			_boss.enter(share)
			if _by_door():
				far_door.open(_time / definition.door_time)
			if share >= 1.0:
				if not definition.asleep:
					_trembling = 0.35 if _by_door() else 0.7
				_boss.arrive()
				_bar = BossHealthBar.new()
				_bar.boss_name = definition.name
				_bar.unit = definition.unit
				_layer.add_child(_bar)
				_to(Phase.FILLING)
		Phase.FILLING:
			player.run_in(definition.stop_x, delta)
			_bar.share = _time / definition.fill_time
			if _by_door():
				far_door.open(1.0 - _time / definition.door_time)
			if _time >= definition.fill_time:
				player.velocity = Vector3.ZERO
				player.set_physics_process(true)
				_boss.active = true
				_to(Phase.FIGHT)
		Phase.FIGHT:
			_bar.share = _boss.health / _boss.visual.definition.health


## Back to before the gate shut, for when Hope is sent to a checkpoint.
func reset() -> void:
	if not started():
		return
	# Some are already gone, so none is typed until checked.
	for node: Variant in [_banner, _bar, _boss]:
		if is_instance_valid(node):
			(node as Node).queue_free()
	_boss = null
	_alarm.stop()
	_trembling = 0.0
	gate.close(0.0)
	if far_door != null:
		far_door.open(0.0)
	player.set_physics_process(true)
	_to(Phase.WAITING)


func _spawn() -> void:
	_boss = BossCatalog.create(definition.unit)
	_boss.target = player
	_boss.floor_y = floor_y
	_boss.arena_left = definition.door_x
	_boss.arena_right = definition.arena_right
	_boss.ceiling = ceiling
	_boss.position = Vector3(definition.boss_x, floor_y, 0)
	_boss.entry_x = definition.boss_x
	add_child(_boss)
	_boss.visual.facing = -1.0
	# Asked once it is built: how it comes in is among its own values.
	_boss.enter(0.0)
	_boss.reset_physics_interpolation()
	_boss.crashed.connect(func() -> void: _trembling = 0.35)
	_boss.destroyed.connect(player.win)
	_boss.defeated.connect(func() -> void:
		player.celebrate()
		_bar.queue_free()
		_to(Phase.DEFEATED))


func _by_door() -> bool:
	return far_door != null and _boss.uses_door()


func _warn() -> void:
	_trembling = 0.4
	_banner = WarningBanner.new(definition.name, definition.warning_time)
	_layer.add_child(_banner)
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		_alarm.play()
	_to(Phase.WARNING)


func _to(next: Phase) -> void:
	phase = next
	_time = 0.0
	phase_changed.emit(next)
