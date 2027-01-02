class_name MortarVisual
extends EnemyVisual
## The Mortar: a slender eight-legged unit that lobs bombs from the launcher on its back. Faces +Z.

## Into DEATH, when its legs have given way and it blows apart.
const BLAST_AT := 0.9

var rig: MortarRig
## Holds the whole rig.
var body: Node3D
## Flash at the mouth of the launcher.
var flash: Node3D
## Where on the play plane its next bomb lands; unset, it lobs ahead of itself.
var mark := Vector3.INF
var _wreck: EnemyWreck
var _sound := MortarSound.new()
var _heard := State.IDLE
var _footfall := 0
var _reloading := false


func _ready() -> void:
	definition = ConfigService.mortar
	palette = EnemyPalette.new("mortar")
	body = Node3D.new()
	add_child(body)
	rig = MortarRig.new(body)
	flash = MortarModel.build(rig, palette)
	add_child(_sound)
	_pose(0.0)


func strike_times() -> PackedFloat32Array:
	return PackedFloat32Array([ConfigService.mortar.aim_windup])


func attack_time() -> float:
	var values := ConfigService.mortar
	return values.aim_windup + values.fire_recover + values.reload_time


## With its back open to reload.
func exposed() -> bool:
	var values := ConfigService.mortar
	var reload := time - values.aim_windup - values.fire_recover
	return state == State.ATTACK and reload > 0.1 and reload < values.reload_time - 0.15


func _strike() -> void:
	_sound.stop("aim")
	_sound.play("fire")
	var spot := mark if mark.is_finite() else global_position + Vector3(facing * 5.0, 0, 0)
	spot.z = 0.0
	MortarBomb.lob(get_parent(), flash.global_position, spot)


func _start_death() -> void:
	_sound.stop("aim")
	_sound.stop("reload")
	_sound.play("collapse")


func _end_death() -> void:
	if _wreck == null:
		return
	_wreck.restore()
	_wreck = null
	rig.tube.add_child(flash)


func _pose(_delta: float) -> void:
	_listen()
	if state == State.DEATH and time >= BLAST_AT and _wreck == null:
		# The flash is light, not a part that can fall.
		rig.tube.remove_child(flash)
		_wreck = EnemyWreck.new(self, body)
		effect.explode(Vector3(0, 0.9, 0), 1.7, palette.armor)
		effect.boom()
	if _wreck == null:
		MortarAnimator.pose(self)
	else:
		_wreck.pose(time - BLAST_AT, definition.death_time + definition.smoke_time - BLAST_AT)
		palette.set_alert(0.0)
		palette.set_power(0.0)


## The launcher rising, the back opening and each step.
func _listen() -> void:
	if state != _heard:
		if state == State.ATTACK:
			_sound.play("aim")
		elif _heard == State.ATTACK:
			_sound.stop("aim")
			_sound.stop("reload")
		_heard = state
		_footfall = 0
		_reloading = false
	var values := ConfigService.mortar
	if state == State.ATTACK and not _reloading and time >= values.aim_windup + values.fire_recover:
		_reloading = true
		_sound.play("reload")
	if state != State.MOVE:
		return
	# Matches the walk cycle of the animator: a tap each quarter of it.
	var footfall := floori(time * values.move_speed * 3.2)
	if footfall != _footfall:
		_footfall = footfall
		_sound.play("step")


func _notification(what: int) -> void:
	# Out of the tree while blown apart, so it would not be freed with the rest.
	if what == NOTIFICATION_PREDELETE and is_instance_valid(flash) and flash.get_parent() == null:
		flash.free()
