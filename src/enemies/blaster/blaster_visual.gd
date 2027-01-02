class_name BlasterVisual
extends EnemyVisual
## The Blaster: a slim android with a plasma cannon for a left arm, which it charges and fires in fuchsia.
## Faces +Z.

var rig: HopeRig
## Holds the whole rig.
var body: Node3D
## Where the shot leaves from.
var muzzle: Node3D
## Cooling vents of the cannon.
var vents: Array[Node3D] = []
## Charge at the muzzle, and its light.
var orb: Node3D
var glow: OmniLight3D
var _wreck: EnemyWreck
var _sound := BlasterSound.new()
var _heard := State.IDLE
var _footfall := 0


func _ready() -> void:
	definition = ConfigService.blaster
	palette = EnemyPalette.new("blaster")
	body = Node3D.new()
	add_child(body)
	rig = HopeRig.new(body)
	var parts := BlasterModel.build(rig, palette)
	muzzle = parts.muzzle
	vents = parts.vents
	orb = muzzle.get_node("Orb")
	glow = muzzle.get_node("Glow")
	add_child(_sound)
	_pose(0.0)


func strike_times() -> PackedFloat32Array:
	return PackedFloat32Array([ConfigService.blaster.aim_windup])


func attack_time() -> float:
	return ConfigService.blaster.aim_windup + ConfigService.blaster.attack_recover


func _start_death() -> void:
	# The charge dies with it: it is light, not a part that can fall.
	rig.elbows[BlasterModel.ARM].remove_child(muzzle)
	_wreck = EnemyWreck.new(self, body)
	effect.puff(Vector3(0, 0.9, 0), 1.0)
	_sound.play("death")


func _end_death() -> void:
	_wreck.restore()
	_wreck = null
	rig.elbows[BlasterModel.ARM].add_child(muzzle)


func _strike() -> void:
	var values := ConfigService.blaster
	_sound.stop("charge")
	_sound.play("shot")
	EnemyShot.fire(get_parent(), muzzle.global_position, aim, values.shot_speed, values.shot_radius,
		values.shot_damage, ConfigService.enemy_palette["blaster_plasma"], 0.6)


func _pose(_delta: float) -> void:
	_listen()
	if _wreck == null:
		BlasterAnimator.pose(self)
	else:
		_wreck.pose(time, definition.death_time + definition.smoke_time)
		palette.set_alert(0.0)
		palette.set_power(1.0 - collapse())


## The charge as it takes aim, cut off if the shot never comes, and each step.
func _listen() -> void:
	if state != _heard:
		if state == State.ATTACK:
			_sound.play("charge")
		elif _heard == State.ATTACK:
			_sound.stop("charge")
		_heard = state
		_footfall = 0
	if state != State.MOVE:
		return
	# Matches the walk cycle of the animator: two steps each.
	var footfall := floori(time * ConfigService.blaster.move_speed * 1.2 + 0.5)
	if footfall != _footfall:
		_footfall = footfall
		_sound.play("step")


func _notification(what: int) -> void:
	# Out of the tree while dead, so it would not be freed with the rest.
	if what == NOTIFICATION_PREDELETE and is_instance_valid(muzzle) and muzzle.get_parent() == null:
		muzzle.free()
