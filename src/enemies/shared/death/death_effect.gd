class_name DeathEffect
extends Node3D
## Smoke, fire and scraps of a destroyed enemy. Particles stay in the world where they were thrown.

const FIRE := Color(1.0, 0.55, 0.12)
const FLASH_TIME := 0.12
const EXPLOSION := preload("../audio/explosion.wav")

var _cloud := CloudMesh.create()


## A short burst of smoke.
func puff(at: Vector3, size: float) -> void:
	var smoke := _smoke(at, 10, 0.8, size * 0.45)
	# As wide as the body it comes from.
	smoke.emission_sphere_radius = size * 0.4
	smoke.one_shot = true
	smoke.explosiveness = 0.9
	smoke.spread = 180.0
	smoke.initial_velocity_min = size * 0.2
	smoke.initial_velocity_max = size * 0.8
	smoke.restart()


## Smoke that keeps coming out; move the returned emitter and stop it when done.
func trail() -> CPUParticles3D:
	var smoke := _smoke(Vector3.ZERO, 22, 0.7, 0.35)
	smoke.emission_sphere_radius = 0.25
	smoke.initial_velocity_max = 0.3
	smoke.emitting = true
	return smoke


## The blast of an enemy that explodes, on top of its own death sound.
func boom() -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() == "Dummy":
		return
	var player := AudioStreamPlayer.new()
	player.stream = EXPLOSION
	player.volume_db = ConfigService.explosion_sound_db
	add_child(player)
	player.play()


## A live enemy's smoke has a different motion and material from an explosion.
func wounded(amount: int, size: float, color: Color) -> SmokePlume:
	return SmokePlume.create(self, amount, size, color)


## Flash, fireball, flying scraps of `scrap` and smoke.
func explode(at: Vector3, size: float, scrap: Material) -> void:
	_flash(at, size)
	var fire := _emitter(at, _cloud, 16, 0.3)
	fire.spread = 180.0
	fire.initial_velocity_min = size
	fire.initial_velocity_max = size * 3.0
	fire.damping_min = size * 6.0
	fire.damping_max = size * 8.0
	fire.scale_amount_min = size * 0.3
	fire.scale_amount_max = size * 0.7
	fire.color_ramp = _ramp(Color(1.0, 0.9, 0.5), FIRE, Color(FIRE.darkened(0.5), 0.0))
	fire.restart()
	var chunk := BoxMesh.new()
	chunk.size = Vector3(0.11, 0.07, 0.09) * size
	chunk.material = scrap
	var scraps := _emitter(at, chunk, 14, 0.8)
	scraps.spread = 110.0
	scraps.initial_velocity_min = size * 2.0
	scraps.initial_velocity_max = size * 5.0
	scraps.gravity = Vector3(0, -14.0, 0)
	scraps.angular_velocity_min = -720.0
	scraps.angular_velocity_max = 720.0
	scraps.angle_min = -180.0
	scraps.angle_max = 180.0
	scraps.scale_amount_min = 0.5
	scraps.scale_amount_max = 1.3
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(0.7, 1))
	shrink.add_point(Vector2(1, 0))
	scraps.scale_amount_curve = shrink
	scraps.restart()
	puff(at, size)


func _flash(at: Vector3, size: float) -> void:
	var flash := Shapes.sphere(self, size * 0.45, at, CelMaterials.beam(FIRE, 0.2))
	flash.scale = Vector3.ONE * 0.4
	var tween := flash.create_tween()
	tween.tween_property(flash, "scale", Vector3.ONE * 1.4, FLASH_TIME)
	tween.tween_callback(flash.queue_free)


func _smoke(at: Vector3, amount: int, lifetime: float, size: float) -> CPUParticles3D:
	var smoke := _emitter(at, _cloud, amount, lifetime)
	smoke.explosiveness = 0.0
	smoke.one_shot = false
	smoke.gravity = Vector3(0, 0.9, 0)
	smoke.damping_min = 1.0
	smoke.damping_max = 2.0
	smoke.angle_min = -180.0
	smoke.angle_max = 180.0
	smoke.scale_amount_min = size * 0.6
	smoke.scale_amount_max = size
	var growth := Curve.new()
	growth.max_value = 1.6
	growth.add_point(Vector2(0, 0.5))
	growth.add_point(Vector2(1, 1.6))
	smoke.scale_amount_curve = growth
	var color := _smoke_color()
	smoke.color_ramp = _ramp(Color(color, 0.0), color, Color(color.lightened(0.2), 0.0))
	return smoke


## The colour and transparency of the worst damage smoke, so both read as the same smoke.
func _smoke_color() -> Color:
	var color := Color.html(ConfigService.damage_smoke.back()["color"])
	color.a *= preload("res://src/shared/damage/settings.gd").read()["smoke_opacity"] * 0.8
	return color


## A one-shot burst, not yet emitting.
func _emitter(at: Vector3, mesh: Mesh, amount: int, lifetime: float) -> CPUParticles3D:
	var result := CPUParticles3D.new()
	result.emitting = false
	result.mesh = mesh
	result.amount = amount
	result.lifetime = lifetime
	result.one_shot = true
	result.explosiveness = 0.95
	result.local_coords = false
	result.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	result.emission_shape = CPUParticles3D.EMISSION_SHAPE_SPHERE
	result.emission_sphere_radius = 0.1
	result.gravity = Vector3.ZERO
	result.position = at
	add_child(result)
	return result


func _ramp(start: Color, middle: Color, end: Color) -> Gradient:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.2, 1.0])
	ramp.colors = PackedColorArray([start, middle, end])
	return ramp
