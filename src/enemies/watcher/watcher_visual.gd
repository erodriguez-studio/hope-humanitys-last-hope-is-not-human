class_name WatcherVisual
extends EnemyVisual
## The watcher: a flying drone that fires a laser. The origin is where it hovers; the eye faces +Z.

var body: Node3D
var arms: Array[Node3D] = []
## Where the laser leaves from.
var muzzle: Node3D
var laser: WatcherLaser
## Where the body is turned to, eased toward Hope.
var yaw := 0.0
var pitch := 0.0
var _trail: CPUParticles3D
var _sound := WatcherSound.new()
var _heard := State.IDLE
var _flared := false


func _ready() -> void:
	definition = ConfigService.watcher
	palette = EnemyPalette.new("watcher")
	body = Node3D.new()
	add_child(body)
	WatcherModel.build(self)
	laser = WatcherLaser.new()
	add_child(laser)
	add_child(_sound)
	struck.connect(_sound.play.bind("laser"))
	_pose(0.0)


func strike_times() -> PackedFloat32Array:
	return PackedFloat32Array([ConfigService.watcher.aim_windup])


func attack_time() -> float:
	var values := ConfigService.watcher
	return values.aim_windup + values.laser_time + values.attack_recover


func _start_death() -> void:
	_trail = effect.trail()
	_sound.stop("fly")
	_sound.stop("laser")
	_sound.play("deactivate")


func _end_death() -> void:
	body.visible = true


func _pose(delta: float) -> void:
	WatcherAnimator.pose(self, delta)
	_listen()
	if effect == null:
		return
	# Smokes on the way down, then breaks against the ground.
	if body.visible:
		_trail.global_position = body.global_position
		if collapse() >= 1.0:
			body.visible = false
			_trail.emitting = false
			effect.explode(body.position, 1.1, palette.armor)
			effect.boom()


## The hum while it flies and the charge just before the shot.
func _listen() -> void:
	if state != _heard:
		if _heard == State.ATTACK:
			_sound.stop("charge")
		_heard = state
		_flared = false
	# The charge is only heard at the end of the windup.
	if state == State.ATTACK and not _flared and time >= ConfigService.watcher.aim_windup - WatcherAnimator.FLARE_TIME:
		_flared = true
		_sound.play("charge")
	if state != State.DEATH:
		_sound.hover(global_position.x)
