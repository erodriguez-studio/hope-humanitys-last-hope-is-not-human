class_name BossEncounter
extends Node3D
## The boss at the end of a stage: the gate shuts behind Hope, the alarm sounds off, the boss drops in
## and its health fills; then control is given back and the fight runs until the boss is destroyed.

enum Phase { WAITING, CLOSING, WARNING, ARRIVING, FILLING, FIGHT, DEFEATED }

signal phase_changed(phase: Phase)

const DROP_HEIGHT := 9.0
const SHAKE := 0.22
const ALARM := preload("audio/warning.wav")

var player: Player
var definition: BossDefinition
var floor_y := 0.0
var phase := Phase.WAITING
## Added to the camera while the ground trembles.
var shake := Vector3.ZERO

var _time := 0.0
var _trembling := 0.0
var _gate := BossGate.new()
var _boss: Landcrusher
var _layer := CanvasLayer.new()
var _banner: WarningBanner
var _bar: BossHealthBar
var _alarm := AudioStreamPlayer.new()


func _ready() -> void:
	_gate.position = Vector3(definition.door_x, floor_y, 0)
	add_child(_gate)
	add_child(_layer)
	_alarm.stream = ALARM
	_alarm.volume_db = definition.warning_volume_db
	add_child(_alarm)


func started() -> bool:
	return phase != Phase.WAITING


func _physics_process(delta: float) -> void:
	_time += delta
	_trembling = maxf(_trembling - delta, 0.0)
	shake = Vector3(randf_range(-1, 1), randf_range(-1, 1), 0) * SHAKE * _trembling
	match phase:
		Phase.WAITING:
			if player.position.x >= definition.trigger_x and player.is_on_floor():
				player.set_physics_process(false)
				_to(Phase.CLOSING)
		Phase.CLOSING:
			var there := player.run_in(definition.stop_x, delta)
			_gate.close(_time / definition.door_time)
			if there and _time >= definition.door_time:
				_trembling = 0.4
				_banner = WarningBanner.new(definition.name)
				_layer.add_child(_banner)
				# Headless runs have no audio output and would leak the playback on exit.
				if AudioServer.get_driver_name() != "Dummy":
					_alarm.play()
				_to(Phase.WARNING)
		Phase.WARNING:
			_banner.advance(_time / definition.warning_time)
			player.run_in(definition.stop_x, delta)
			if _time >= definition.warning_time:
				_banner.queue_free()
				_spawn()
				_to(Phase.ARRIVING)
		Phase.ARRIVING:
			player.run_in(definition.stop_x, delta)
			var fall := minf(_time / definition.drop_time, 1.0)
			_boss.position.y = floor_y + DROP_HEIGHT * (1.0 - fall * fall)
			if fall >= 1.0:
				_trembling = 0.7
				_boss.arrive()
				_bar = BossHealthBar.new()
				_bar.boss_name = definition.name
				_layer.add_child(_bar)
				_to(Phase.FILLING)
		Phase.FILLING:
			player.run_in(definition.stop_x, delta)
			_bar.share = _time / definition.fill_time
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
	_gate.close(0.0)
	player.set_physics_process(true)
	_to(Phase.WAITING)


func _spawn() -> void:
	_boss = Landcrusher.new()
	_boss.target = player
	_boss.floor_y = floor_y
	_boss.arena_left = definition.door_x
	_boss.arena_right = definition.arena_right
	_boss.position = Vector3(definition.boss_x, floor_y + DROP_HEIGHT, 0)
	add_child(_boss)
	_boss.visual.facing = -1.0
	_boss.crashed.connect(func() -> void: _trembling = 0.35)
	_boss.defeated.connect(func() -> void:
		_bar.queue_free()
		_to(Phase.DEFEATED))


func _to(next: Phase) -> void:
	phase = next
	_time = 0.0
	phase_changed.emit(next)
