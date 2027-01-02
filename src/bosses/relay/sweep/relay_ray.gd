extends Node3D
## The red beam of RELAY's sweep, from its eye to where it meets the floor, placed in the world: plasma
## wound by two strands, sparks and light where it lands and the line it burns into the floor. Looks only.

const RAY := preload("ray.gdshader")
const SCORCH := preload("scorch.gdshader")
## Radius of the beam, of the strands around it and of the line that warns of it.
const BEAM := 0.15
const COIL := 0.2
const SIGHT := 0.03
## How wide the burnt line is, across the view, and how far it lies off the floor.
const BURNT := 0.5
const LIFT := 0.015

var _tube: MeshInstance3D
var _coil: MeshInstance3D
var _splash: MeshInstance3D
var _scorch: MeshInstance3D
var _sparks := CPUParticles3D.new()
var _light := OmniLight3D.new()
var _time := 0.0
## Where the burnt line starts; not finite until it burns.
var _began := Vector3.INF


func _init(color: Color) -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_tube = _column(color, false)
	_coil = _column(color, true)
	_splash = Shapes.sphere(self, 0.3, Vector3.ZERO, CelMaterials.beam(color, 0.12))
	var floor_plane := PlaneMesh.new()
	floor_plane.size = Vector2.ONE
	_scorch = Shapes.add(self, floor_plane, Vector3.ZERO, _paint(SCORCH, color))
	for mesh: MeshInstance3D in lights():
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_build_sparks(color)
	_light.light_color = color
	_light.omni_range = 3.2
	add_child(_light)
	rest()


## Its meshes of light, which take no part in the white blink of a hit.
func lights() -> Array[MeshInstance3D]:
	return [_tube, _coil, _splash, _scorch]


## The thin broken line that warns of it.
func sight(from: Vector3, to: Vector3, lit: bool) -> void:
	rest()
	_tube.visible = lit
	_span(_tube, from, to, SIGHT)
	_set_power(0.0)


## Burning from `from` down to `to`, the last `bite` metres hottest.
func burn(from: Vector3, to: Vector3, bite: float, delta: float) -> void:
	_time += delta
	if not _began.is_finite():
		_began = to
	_set_power(1.0)
	var swell := 1.0 + 0.07 * sin(_time * 57.0) + 0.05 * sin(_time * 91.0)
	for column: MeshInstance3D in [_tube, _coil]:
		column.visible = true
		_span(column, from, to, (BEAM if column == _tube else COIL) * swell)
		(column.material_override as ShaderMaterial).set_shader_parameter("bite", bite)
	_splash.visible = true
	_splash.position = to
	_splash.scale = Vector3(1.5, 0.75, 1.0) * swell
	_light.visible = true
	_light.position = to + Vector3(0, 0.45, 0.5)
	_light.light_energy = 2.6 * swell
	# They spray back over the line it has burnt.
	_sparks.position = to + Vector3(0, 0.05, 0)
	_sparks.direction = Vector3(clampf(_began.x - to.x, -1.0, 1.0) * 0.8, 1.0, 0.15)
	_sparks.emitting = true
	_lay(to)


## Gone cold: only the line on the floor is left, `heat` from 1 to 0.
func cool(heat: float) -> void:
	for mesh: MeshInstance3D in [_tube, _coil, _splash]:
		mesh.visible = false
	_sparks.emitting = false
	_light.visible = heat > 0.0
	_light.light_energy = 1.2 * heat * heat
	(_scorch.material_override as ShaderMaterial).set_shader_parameter("heat", heat)


## Out of sight, ready for another.
func rest() -> void:
	for mesh in lights():
		mesh.visible = false
	_sparks.emitting = false
	_light.visible = false
	_began = Vector3.INF


func _lay(to: Vector3) -> void:
	var run := to.x - _began.x
	_scorch.visible = absf(run) > 0.02
	if not _scorch.visible:
		return
	_scorch.position = Vector3((_began.x + to.x) / 2.0, to.y + LIFT, to.z)
	# Its +X end is always the one under the beam.
	_scorch.rotation.y = 0.0 if run > 0.0 else PI
	_scorch.scale = Vector3(absf(run), 1.0, BURNT)
	var material := _scorch.material_override as ShaderMaterial
	material.set_shader_parameter("reach", absf(run))
	material.set_shader_parameter("heat", 1.0)


func _set_power(power: float) -> void:
	for column: MeshInstance3D in [_tube, _coil]:
		(column.material_override as ShaderMaterial).set_shader_parameter("power", power)


func _span(column: MeshInstance3D, from: Vector3, to: Vector3, radius: float) -> void:
	var along := to - from
	var length := maxf(along.length(), 0.01)
	column.transform = Transform3D(Basis(Quaternion(Vector3.UP, along / length))
		* Basis.from_scale(Vector3(radius, length, radius)), from + along / 2.0)
	(column.material_override as ShaderMaterial).set_shader_parameter("reach", length)


func _column(color: Color, coil: bool) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = 1.0
	mesh.radial_segments = 20
	# Enough of them for it to swell at its foot.
	mesh.rings = 32
	mesh.cap_top = false
	mesh.cap_bottom = false
	var material := _paint(RAY, color)
	material.set_shader_parameter("coil", coil)
	return Shapes.add(self, mesh, Vector3.ZERO, material)


func _paint(shader: Shader, color: Color) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = shader
	result.set_shader_parameter("color", color)
	return result


func _build_sparks(color: Color) -> void:
	var bit := BoxMesh.new()
	bit.size = Vector3(0.011, 0.12, 0.011)
	bit.material = CelMaterials.glow(color.lerp(Color(1.0, 0.8, 0.5), 0.55), 2.6)
	_sparks.mesh = bit
	_sparks.amount = 42
	_sparks.lifetime = 0.45
	_sparks.local_coords = false
	_sparks.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_sparks.spread = 48.0
	_sparks.initial_velocity_min = 2.0
	_sparks.initial_velocity_max = 6.5
	_sparks.gravity = Vector3(0, -14.0, 0)
	_sparks.particle_flag_align_y = true
	_sparks.scale_amount_min = 0.4
	_sparks.scale_amount_max = 1.0
	var shrink := Curve.new()
	shrink.add_point(Vector2(0, 1))
	shrink.add_point(Vector2(1, 0))
	_sparks.scale_amount_curve = shrink
	add_child(_sparks)
