class_name Hyperbeam
extends Node3D
## The Hyperbeam chip: a sustained beam from the cannon that goes through enemies and hurts each one
## once per tick, harder and wider the longer it is held. Values in gamedata/player/chips/hyperbeam/.

const Pulse := preload("res://src/player/weapon/effects/pulse.gd")

var visual: HopeVisual
var shooter: CollisionObject3D
var active := false
var aim := 1.0
var _left: float
var _cooldown: float
## The wait left when the last beam ended; the bar fills from empty over it.
var _wait: float
var _time: float
## Seconds until each enemy in the beam is hurt again, by instance id.
var _next := {}
var _color: Color
## The beam itself, hidden between shots; the dust it lifted outlives it.
var _ray := Node3D.new()
var _wind := BeamWind.new()
var _dust := BeamDust.new()
var _halo: MeshInstance3D
var _core: MeshInstance3D
var _mouth: MeshInstance3D
var _tip: MeshInstance3D
var _light := OmniLight3D.new()
var _sound := BeamSound.new()


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	global_transform = Transform3D.IDENTITY
	var radius: float = ConfigService.chip_values["hyperbeam"]["radius"]
	add_child(_ray)
	add_child(_wind)
	add_child(_dust)
	_halo = _column(radius * 1.35, 0.2)
	_core = _column(radius * 0.55, 0.7)
	_mouth = Shapes.sphere(_ray, radius * 1.3, Vector3.ZERO, CelMaterials.beam(Color.WHITE, 0.3))
	_tip = Shapes.sphere(_ray, radius * 1.6, Vector3.ZERO, CelMaterials.beam(Color.WHITE, 0.2))
	_ray.add_child(_light)
	add_child(_sound)
	_ray.visible = false


## Charge of the next beam: empty while one fires, then 0 to 1 over the wait left, however short.
func share() -> float:
	if _cooldown <= 0.0:
		return 1.0
	return 0.0 if active else 1.0 - _cooldown / _wait


## Fires toward `direction` if the chip is on and the beam is charged.
func fire(direction: float) -> bool:
	if not ChipLoadout.has("hyperbeam") or active or _cooldown > 0.0:
		return false
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	active = true
	aim = direction
	_left = values["duration"]
	_cooldown = values["cooldown"]
	_next.clear()
	_color = ConfigService.lethal_color if ChipLoadout.has("damage") else Color.html(values["color"])
	for mesh: MeshInstance3D in [_halo, _core, _mouth, _tip]:
		(mesh.material_override as ShaderMaterial).set_shader_parameter("color", _color)
	_light.light_color = _color
	visual.shoot(aim, 0.1, 1.0)
	_sound.start()
	_intensify(0.0)
	return true


func update(delta: float) -> void:
	_cooldown = ChipLoadout.cool(_cooldown, delta)
	if not active:
		return
	_left -= delta
	if _left <= delta * 0.5:
		stop()


## Over: the button let go, a hit, a grab or the end of its time. Only letting go (`released`) brings the
## next one sooner, the less of it was used.
func stop(released := false) -> void:
	if not active:
		return
	active = false
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	var unused := clampf(_left / float(values["duration"]), 0.0, 1.0) if released else 0.0
	var saved := float(values["cooldown"]) * (1.0 - float(values["early_cooldown"])) * unused
	_cooldown = maxf(_cooldown - saved, 0.0)
	_wait = _cooldown
	_ray.visible = false
	_wind.calm()
	_dust.settle()
	visual.set_brace(false)
	visual.set_cast_light(_color, Vector3.ZERO, 0.0)
	_sound.stop()


func reset() -> void:
	stop()
	_cooldown = 0.0


## Draw it and hurt what it crosses once the arm is posed.
func after_pose(delta: float) -> void:
	if not active:
		return
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	var muzzle := visual.muzzle.global_position
	var from := Vector3(muzzle.x, muzzle.y, shooter.global_position.z)
	var to := from + Vector3(aim * float(values["length"]), 0, 0)
	var passed: Array[RID] = [shooter.get_rid()]
	for body in get_tree().get_nodes_in_group(Shot.UNSEEN_GROUP):
		passed.append((body as CollisionObject3D).get_rid())
	# The sweep starts at her middle, so a barrel through a wall does not shoot past it.
	var ray := PhysicsRayQueryParameters3D.create(Vector3(shooter.global_position.x, from.y, from.z), to,
			0xFFFFFFFF & ~Enemy.HITBOX_LAYER, passed)
	var wall := get_world_3d().direct_space_state.intersect_ray(ray)
	if not wall.is_empty():
		to = wall.position
	var length := maxf((to.x - from.x) * aim, 0.05)
	var power := _power()
	_intensify(power)
	_strike(from, length, power, delta)
	_draw(from, length, power, delta)
	_wind.blow(from, aim, _color, power, delta)
	_dust.raise(from, aim, length, power, passed)


## Strength of the beam: 0 as it is fired, 1 from `ramp_time` on.
func _power() -> float:
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	return clampf((float(values["duration"]) - _left) / float(values["ramp_time"]), 0.0, 1.0)


## Share of a full shot's damage a touch does now; it climbs a step every `ramp_step` seconds.
func _bite(delta: float) -> float:
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	var step: float = values["ramp_step"]
	# Half a frame of slack, so rounding does not hold a step back.
	var reached := floorf((float(values["duration"]) - _left + delta * 0.5) / step) * step
	return lerpf(values["damage_start"], values["damage_end"], clampf(reached / float(values["ramp_time"]), 0.0, 1.0))


## Her trembling and the sound rise with the beam.
func _intensify(power: float) -> void:
	visual.set_brace(true, lerpf(0.5, 1.25, power))
	_sound.swell(power)


func _strike(from: Vector3, length: float, power: float, delta: float) -> void:
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	var full: ShotDefinition = ConfigService.shots.back()
	var box := BoxShape3D.new()
	box.size = Vector3(length, lerpf(values["radius"], values["radius_end"], power) * 2.0, 1.0)
	var middle := from + Vector3(aim * length * 0.5, 0, 0)
	for enemy in EnemyQuery.overlapping(self, box, middle):
		var at := Vector3(enemy.aim_point().x, from.y, from.z)
		if not ScreenView.shows(self, at, 0.8) or enemy.deflects(full.level):
			continue
		var id := enemy.get_instance_id()
		var wait: float = _next.get(id, 0.0) - delta
		if wait <= 0.001:
			wait = values["tick"]
			enemy.take_damage(ChipLoadout.shot(full, "damage") * _bite(delta))
			Pulse.hit(shooter.get_parent(), at, full)
		_next[id] = wait


func _draw(from: Vector3, length: float, power: float, delta: float) -> void:
	var values: Dictionary = ConfigService.chip_values["hyperbeam"]
	_time += delta
	_ray.visible = true
	var swell := 1.0 + sin(_time * 34.0) * lerpf(0.05, 0.11, power)
	# The meshes are built `radius` wide.
	var girth := lerpf(values["radius_start"], values["radius_end"], power) / float(values["radius"])
	# The beam is added light: the less it adds, the more shows through it.
	var glow := lerpf(values["glow_start"], values["glow_end"], pow(power, values["glow_curve"]))
	for mesh: MeshInstance3D in [_halo, _core, _mouth, _tip]:
		(mesh.material_override as ShaderMaterial).set_shader_parameter("energy", glow)
	for column: MeshInstance3D in [_halo, _core]:
		var mesh := column.mesh as CylinderMesh
		mesh.height = length
		# Longer than the mesh, so only its very end fades.
		(column.material_override as ShaderMaterial).set_shader_parameter("span", length * 1.5)
		column.position = from + Vector3(aim * length * 0.5, 0, 0)
		column.rotation.z = -aim * PI / 2.0
		column.scale = Vector3(swell * girth, 1.0, swell * girth)
	_mouth.position = from
	_mouth.scale = Vector3.ONE * (2.0 - swell) * girth
	_tip.position = from + Vector3(aim * length, 0, 0)
	_tip.scale = Vector3.ONE * swell * girth
	_light.position = from + Vector3(aim * minf(length * 0.3, 1.5), 0, 0.6)
	_light.light_energy = lerpf(1.4, 3.2, power) * swell
	_light.omni_range = lerpf(3.0, 4.5, power)
	# Her own body catches the light at the mouth of the beam.
	var body_light := float(values["body_light"]) * lerpf(0.6, 1.4, power)
	visual.set_cast_light(_color, from + Vector3(aim * 0.2, 0, 0.45), body_light * swell)


## A column of light along the beam; its +Y end is the far one.
func _column(radius: float, hot: float) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = radius
	mesh.bottom_radius = radius
	mesh.cap_top = false
	mesh.cap_bottom = false
	var column := Shapes.add(_ray, mesh, Vector3.ZERO, CelMaterials.beam(Color.WHITE, hot, 1.0))
	column.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return column
