class_name ChargeOrb
extends Node3D
## The ball at the muzzle: fine sparks orbiting on a small sphere. It keeps the same size for the whole
## charge, while a soft core gradually fills it in.

const SPARKS := 190
## Radius of the ball, from the first spark to the full charge.
const RADIUS := 0.075
## The bare lines look wider than the soft core, so they orbit inside its radius.
const LINE_REACH := RADIUS * 0.65

## Furthest the ball trembles from its place once fully charged.
const SHAKE := 0.012
const CORE := preload("res://src/player/weapon/effects/orb.gdshader")

var _sparks := MultiMeshInstance3D.new()
var _spark_material := StandardMaterial3D.new()
var _core_material := ShaderMaterial.new()
var _core: MeshInstance3D
## Orbit plane of each spark.
var _orbits: Array[Basis] = []
var _time: float


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	var streak := BoxMesh.new()
	streak.size = Vector3(0.018, 0.0032, 0.0032)
	_spark_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	streak.material = _spark_material
	var multimesh := MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.mesh = streak
	multimesh.instance_count = SPARKS
	_sparks.multimesh = multimesh
	_sparks.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_sparks)
	var random := RandomNumberGenerator.new()
	random.seed = 11
	for index in SPARKS:
		var tilt := Vector3(random.randf_range(-PI, PI), random.randf_range(-PI, PI), random.randf_range(-PI, PI))
		_orbits.append(Basis.from_euler(tilt))
	_core_material.shader = CORE
	_core = Shapes.sphere(self, RADIUS, Vector3.ZERO, _core_material)
	_core.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func set_core(shader: Shader) -> void:
	if _core_material.shader != shader:
		_core_material.shader = shader


## `grown` goes from 0 when the charge starts to 1 when it is full.
func animate(grown: float, color: Color, delta: float) -> void:
	_time += delta
	_spark_material.albedo_color = color * 1.15
	_core_material.set_shader_parameter("tint", color)
	# It trembles more as it fills, as if it wanted to break loose. Two unrelated rates avoid a visible loop.
	var jitter := Vector3(
		sin(_time * 47.0) + 0.5 * sin(_time * 83.0),
		sin(_time * 59.0) + 0.5 * sin(_time * 71.0), 0.0) / 1.5 * SHAKE * smoothstep(0.1, 1.0, grown)
	_core.position = jitter
	_sparks.position = jitter
	# Only lines at first; the sphere fills in without changing size.
	var formed := smoothstep(0.2, 1.0, grown)
	_core.visible = formed > 0.0
	_core.scale = Vector3.ONE * (1.0 + sin(_time * 24.0) * 0.06)
	_core_material.set_shader_parameter("density", formed)
	_sparks.multimesh.visible_instance_count = int(lerpf(0.45, 1.0, minf(grown * 2.0, 1.0)) * SPARKS)
	for index in SPARKS:
		var speed := 6.0 + fposmod(index * 0.618, 1.0) * 7.0
		var angle := _time * speed + index * 2.4
		var reach := LINE_REACH * (0.75 + 0.25 * fposmod(index * 0.37, 1.0))
		var orbit := _orbits[index]
		var at := orbit * (Vector3(cos(angle), sin(angle), 0.0) * reach)
		# Each streak lies along its path.
		var turn := orbit * Basis(Vector3.BACK, angle + PI / 2.0)
		_sparks.multimesh.set_instance_transform(index, Transform3D(turn, at))
