class_name TurretVisual
extends EnemyVisual
## The turret: a fixed gun firing bursts, on any surface. Its origin sits on the surface and its local
## +Y points away from it, so `mount` is all it takes to hang it from a ceiling, a wall or a slope.

var head: Node3D
## While it can see Hope the head stays on her side; otherwise it scans.
var tracking := false
## Slower than this the head is only adjusting, in radians per second.
const TURNING_SPEED := 0.5
var barrel: Node3D
## Where its shots leave from.
var muzzle: Node3D
var flash: MeshInstance3D
## Everything that the explosion takes away.
var _parts: Array[Node3D] = []
var _sound := TurretSound.new()
var _heard := State.IDLE


func _ready() -> void:
	definition = ConfigService.turret
	palette = EnemyPalette.new("turret")
	# The whole gun is drawn `size` times bigger, and its outline is to stay as thin as the others.
	for material: ShaderMaterial in [palette.armor, palette.accent, palette.frame, palette.metal, palette.trim]:
		Finish.outline(material, Finish.OUTLINE / ConfigService.turret.size)
	TurretModel.build(self)
	for child in get_children():
		_parts.append(child as Node3D)
	flash = Shapes.sphere(muzzle, 0.12, Vector3.ZERO, CelMaterials.beam(ConfigService.enemy_palette["turret_shot"], 0.2))
	flash.visible = false
	# Added after the parts were listed, so dying leaves it playing.
	add_child(_sound)


## Places the base on a surface of the play plane whose outward direction is `normal` (+Y up).
func mount(normal: Vector2) -> void:
	rotation = Vector3(0, 0, Vector2(0, 1).angle_to(normal))


## Head angle from the surface normal that points at `aim`, inside the arc it can cover.
func aim_angle() -> float:
	var half := deg_to_rad(ConfigService.turret.aim_arc) / 2.0
	return clampf(Vector2(0, 1).angle_to(aim.rotated(-rotation.z)), -half, half)


func strike_times() -> PackedFloat32Array:
	var values := ConfigService.turret
	var times := PackedFloat32Array()
	for shot in int(values.burst_count):
		times.append(values.aim_windup + shot * values.burst_interval)
	return times


func attack_time() -> float:
	var values := ConfigService.turret
	return values.aim_windup + (values.burst_count - 1) * values.burst_interval + values.attack_recover


func _pose(delta: float) -> void:
	var before := head.rotation.z
	TurretAnimator.pose(self, delta)
	# Only as it follows Hope: the idle scan of every turret would hum all the time.
	_sound.turning(tracking and state != State.DEATH and absf(head.rotation.z - before) > TURNING_SPEED * delta)
	# The servo as it locks on, before the burst.
	if state != _heard:
		if state == State.ATTACK:
			_sound.play("aim")
		elif _heard == State.ATTACK:
			_sound.stop("aim")
		_heard = state


func _start_death() -> void:
	for part in _parts:
		part.visible = false
	effect.explode(Vector3(0, TurretModel.PIVOT, 0), 1.0, palette.armor)
	effect.boom()
	_sound.play("scrap")


func _end_death() -> void:
	for part in _parts:
		part.visible = true


func _strike() -> void:
	_sound.play("shot")
	var bullet := TurretBullet.new()
	bullet.direction = Vector3(muzzle.global_basis.y.x, muzzle.global_basis.y.y, 0).normalized()
	add_child(bullet)
	# Starts in the air, clear of the barrel.
	bullet.launch(muzzle.global_position + bullet.direction * ConfigService.turret.muzzle_gap)
