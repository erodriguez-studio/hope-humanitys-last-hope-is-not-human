class_name SentinelDrone
extends Node3D
## The Sentinel chip: a drone that follows Hope and fires at the nearest enemy. Its shots are her plain
## one and, every few of them after gathering energy, her green one: smaller, and weaker than hers by the
## same share whatever chips are on. Values in gamedata/player/chips/sentinel/.

## Where it hovers from her feet: behind her and over her shoulder.
const PERCH := Vector2(0.85, 2.05)
## Past this it is put straight back at her side.
const LOST := 7.0
## How far its nose turns toward the camera, and the most it tips up or down at its target.
const SHOWN := 0.45
const TILT := 0.9

var player: Player
## Set by a stage's opening: it stays away, and teleports in once let go.
var held := false
var _model := DroneModel.new()
var _teleport := SentinelTeleport.new()
var _arrived: float
var _sound := AudioStreamPlayer.new()
var _time: float
var _wait: float
var _flash_left: float
var _fired: int
## Where its nose points on the play plane, and the enemy it is watching.
var _aim := Vector2.RIGHT
var _target: Enemy
## Its copies of Hope's plain and green shots.
var _shots: Array[ShotDefinition] = []


func _ready() -> void:
	top_level = true
	add_child(_model)
	add_child(_teleport)
	_sound.volume_db = ConfigService.chip_values["sentinel"]["volume_db"]
	_sound.max_polyphony = 2
	add_child(_sound)
	var values: Dictionary = ConfigService.chip_values["sentinel"]
	for level in 2:
		_shots.append(ConfigService.shots[level].scaled(values["shot_size"], values["damage_share"]))
	visible = false


## Back to her side at once.
func snap() -> void:
	global_position = _perch()
	_flash_left = 0.0
	_model.set_flash(0.0)
	_target = null
	_aim = Vector2(player.facing, 0)
	_turn(1.0)
	reset_physics_interpolation()


func _physics_process(delta: float) -> void:
	if held or not ChipLoadout.has("sentinel"):
		visible = false
		return
	if not visible:
		visible = true
		snap()
		_arrived = 0.0
		_teleport.start(global_position)
	_time += delta
	_arrived = minf(_arrived + delta / float(ConfigService.chip_values["sentinel"]["teleport_time"]), 1.0)
	_model.visible = _teleport.show_at(_arrived)
	# It holds the spot it is arriving at until it is there.
	if _model.visible:
		global_position = global_position.lerp(_perch(), 1.0 - exp(-8.0 * delta))
	if global_position.distance_to(player.global_position) > LOST:
		snap()
	_watch()
	_turn(1.0 - exp(-14.0 * delta))
	_model.animate(delta)
	if _arrived < 1.0:
		return
	# It holds its fire through scripted moments.
	if not player.is_physics_processing() or player.health <= 0:
		return
	_attack(delta)


func _perch() -> Vector3:
	return player.global_position + Vector3(-player.facing * PERCH.x, PERCH.y + sin(_time * 3.0) * 0.08, 0)


## Looks at its target while there is one, else the way Hope faces.
func _watch() -> void:
	if is_instance_valid(_target) and _target.health > 0.0:
		var to := _target.aim_point() - global_position
		# Its range is measured from Hope, and it hovers a little way off her.
		if to.length() <= float(ConfigService.chip_values["sentinel"]["range"]) + PERCH.length():
			_aim = Vector2(to.x, to.y)
			return
	_target = null
	_aim = Vector2(player.facing, 0)


## Turns the model toward `_aim`; `weight` 1 gets it there at once.
func _turn(weight: float) -> void:
	var side := signf(_aim.x) if _aim.x != 0.0 else player.facing
	var yaw := -SHOWN if side > 0.0 else PI + SHOWN
	var tilt := clampf(atan2(_aim.y, absf(_aim.x)), -TILT, TILT) * side
	var facing := Basis(Vector3.BACK, tilt) * Basis(Vector3.UP, yaw)
	_model.basis = _model.basis.orthonormalized().slerp(facing, weight)


func _attack(delta: float) -> void:
	var values: Dictionary = ConfigService.chip_values["sentinel"]
	var powered := (_fired + 1) % int(values["power_every"]) == 0
	var definition := _shots[1 if powered else 0]
	_wait -= delta
	var gathering := _flash_left > 0.0
	if gathering:
		_flash_left -= delta
		_model.set_flash(1.0 - maxf(_flash_left, 0.0) / float(values["flash_time"]))
		if _flash_left > 0.0:
			return
		_model.set_flash(0.0)
	elif _wait > 0.0:
		return
	var enemy := _nearest(definition.level)
	if enemy == null:
		return
	if powered and not gathering:
		_flash_left = values["flash_time"]
		return
	_fire(definition, enemy)
	_fired += 1
	_wait = values["interval"]


## The nearest enemy in range that it can see and that armor would not protect from this shot.
func _nearest(level: int) -> Enemy:
	var reach := SphereShape3D.new()
	reach.radius = ConfigService.chip_values["sentinel"]["range"]
	var best: Enemy = null
	var best_distance := INF
	for enemy in EnemyQuery.overlapping(self, reach, player.global_position + Vector3(0, 0.85, 0)):
		var at := enemy.aim_point()
		var distance := global_position.distance_to(at)
		if distance >= best_distance or (enemy is Boss and not (enemy as Boss).active):
			continue
		if not ScreenView.shows(self, at) or not enemy.stops_shots() or enemy.deflects(level) or EnemyShot.blocked(self, global_position, at):
			continue
		best = enemy
		best_distance = distance
	return best


func _fire(definition: ShotDefinition, enemy: Enemy) -> void:
	_target = enemy
	_watch()
	_turn(1.0)
	var body := Vector3(global_position.x, global_position.y, player.global_position.z)
	var muzzle := _model.muzzle.global_position
	muzzle.z = body.z
	var to := enemy.aim_point() - muzzle
	to.z = 0.0
	var shot := Shot.new()
	shot.definition = definition
	shot.heading = to.normalized()
	shot.direction = signf(to.x) if to.x != 0.0 else player.facing
	shot.shooter = player.get_rid()
	player.get_parent().add_child(shot)
	shot.launch(body, muzzle)
	_model.kick()
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		_sound.stream = ShotSound.STREAMS["partial" if definition.level > 0 else "normal"]
		_sound.pitch_scale = 1.5
		_sound.play()
