class_name WorkerVisual
extends EnemyVisual
## The worker: a corrupted construction android that punches. Faces +Z.

var rig: HopeRig
## Holds the whole rig.
var body: Node3D
var _wreck: EnemyWreck
var _sound := WorkerSound.new()
var _heard := State.IDLE
var _footfall := 0


func _ready() -> void:
	definition = ConfigService.worker
	palette = EnemyPalette.new("worker")
	body = Node3D.new()
	add_child(body)
	rig = HopeRig.new(body)
	WorkerModel.build(rig, palette)
	add_child(_sound)
	struck.connect(_sound.play.bind("punch"))
	_pose(0.0)


func strike_times() -> PackedFloat32Array:
	return PackedFloat32Array([ConfigService.worker.attack_windup])


func attack_time() -> float:
	return ConfigService.worker.attack_windup + ConfigService.worker.attack_recover


func _start_death() -> void:
	_wreck = EnemyWreck.new(self, body)
	effect.puff(Vector3(0, 0.9, 0), 1.0)
	_sound.play("death")


func _end_death() -> void:
	_wreck.restore()
	_wreck = null


func _pose(_delta: float) -> void:
	_listen()
	if _wreck == null:
		WorkerAnimator.pose(self)
	else:
		_wreck.pose(time, definition.death_time + definition.smoke_time)
		palette.set_alert(0.0)
		palette.set_power(1.0 - collapse())


## Sounds that follow the pose: the warning as an attack starts and a step each time a foot lands.
func _listen() -> void:
	if state != _heard:
		if state == State.ATTACK:
			_sound.play("windup")
		elif _heard == State.ATTACK:
			_sound.stop("windup")
		_heard = state
		_footfall = 0
	if state != State.MOVE:
		return
	# Matches the walk cycle of the animator: two steps each.
	var footfall := floori(time * ConfigService.worker.move_speed * 1.2 + 0.5)
	if footfall != _footfall:
		_footfall = footfall
		_sound.play("step")
