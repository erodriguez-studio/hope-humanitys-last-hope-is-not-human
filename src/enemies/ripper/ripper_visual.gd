class_name RipperVisual
extends EnemyVisual
## The Ripper: a slim android in gray armor with a saber of light coming out of its right forearm. It slashes up
## close or slides in low. Faces +Z.

enum Attack { SLASH, SLIDE }

## Set before playing ATTACK.
var attack := Attack.SLASH
var rig: HopeRig
## Holds the whole rig.
var body: Node3D
## Root of the saber, at the mouth of the right forearm.
var blade: Node3D
var _swoosh := RipperSwoosh.new()
var _wreck: EnemyWreck
var _sound := RipperSound.new()
var _heard := State.IDLE
var _footfall := 0
var _swung := false


func _ready() -> void:
	definition = ConfigService.ripper
	palette = EnemyPalette.new("ripper")
	body = Node3D.new()
	add_child(body)
	rig = HopeRig.new(body)
	blade = RipperModel.build(rig, palette)
	add_child(_swoosh)
	add_child(_sound)
	_pose(0.0)


## Low along the floor, in the travelling part of its slide.
func sliding() -> bool:
	var values := ConfigService.ripper
	return (state == State.ATTACK and attack == Attack.SLIDE
		and time >= values.slide_windup and time < values.slide_windup + values.slide_time)


func strike_times() -> PackedFloat32Array:
	var values := ConfigService.ripper
	if attack == Attack.SLASH:
		return PackedFloat32Array([values.slash_windup])
	return PackedFloat32Array([values.slide_windup + values.slide_time * 0.5])


func attack_time() -> float:
	var values := ConfigService.ripper
	if attack == Attack.SLASH:
		return values.slash_windup + values.slash_recover
	return values.slide_windup + values.slide_time + values.slide_recover


func _start_death() -> void:
	# The blade goes out: it is light, not a part that can fall.
	rig.elbows[0].remove_child(blade)
	_wreck = EnemyWreck.new(self, body)
	effect.puff(Vector3(0, 0.9, 0), 1.0)
	_sound.play("death")


func _end_death() -> void:
	_wreck.restore()
	_wreck = null
	rig.elbows[0].add_child(blade)


func _pose(_delta: float) -> void:
	_listen()
	var values := ConfigService.ripper
	_swoosh.show_at(time - values.slash_windup + RipperAnimator.SNAP
		if state == State.ATTACK and attack == Attack.SLASH else -1.0)
	if _wreck == null:
		RipperAnimator.pose(self)
	else:
		_wreck.pose(time, definition.death_time + definition.smoke_time)
		palette.set_alert(0.0)
		palette.set_power(1.0 - collapse())


## The blade lighting up as an attack starts, the cut or the slide, and each step.
func _listen() -> void:
	if state != _heard:
		if state == State.ATTACK:
			_sound.play("windup")
		elif _heard == State.ATTACK:
			_sound.stop("windup")
			_sound.stop("slide")
		_heard = state
		_footfall = 0
		_swung = false
	var values := ConfigService.ripper
	if state == State.ATTACK and not _swung:
		var slashing := attack == Attack.SLASH
		if time >= (values.slash_windup - RipperAnimator.SNAP if slashing else values.slide_windup - 0.08):
			_swung = true
			_sound.play("slash" if slashing else "slide")
	if state != State.MOVE:
		return
	# Matches the walk cycle of the animator: two steps each.
	var footfall := floori(time * values.move_speed * 1.1 + 0.5)
	if footfall != _footfall:
		_footfall = footfall
		_sound.play("step")


func _notification(what: int) -> void:
	# Out of the tree while dead, so it would not be freed with the rest.
	if what == NOTIFICATION_PREDELETE and is_instance_valid(blade) and blade.get_parent() == null:
		blade.free()
