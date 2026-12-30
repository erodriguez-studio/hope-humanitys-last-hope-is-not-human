extends Node3D
## A shot landing: a burst of plasma with a shock ring, sparks and shards thrown out in 3D, a lit puff of
## smoke and a flash of light. Sizes and counts per shot level come from gamedata/player/weapon/impact/.

const VALUES := "res://gamedata/player/weapon/impact/impact.csv"
const COUNTS: PackedStringArray = ["sparks", "chips", "smoke"]
const AMOUNTS: PackedStringArray = ["size", "duration", "spark_speed", "light_energy", "light_range"]
## Metal thrown off an enemy, and grit knocked out of a wall.
const METAL := Color(0.3, 0.34, 0.44)
const GRIT := Color(0.33, 0.31, 0.36)
const FLASH := preload("res://src/player/weapon/effects/impact/flash.gdshader")
const RING := preload("res://src/player/weapon/effects/impact/ring.gdshader")
const SPARKS := preload("res://src/player/weapon/effects/impact/sparks.gdshader")
const CHIPS := preload("res://src/player/weapon/effects/impact/chips.gdshader")
const SMOKE := preload("res://src/player/weapon/effects/impact/smoke.gdshader")

static var _rows := {}

var _values: Dictionary
var _materials: Array[ShaderMaterial] = []
var _light := OmniLight3D.new()
var _age := 0.0


## `away` is the direction the spray is thrown off a wall; zero sprays all round, as off an enemy.
static func spawn(parent: Node3D, at: Vector3, shot: ShotDefinition, away: float) -> void:
	var values := _read(shot.id)
	if values.is_empty():
		return
	var impact: Node3D = new()
	impact._values = values
	parent.add_child(impact)
	impact.global_position = at
	impact.reset_physics_interpolation()
	impact._build(shot.color, away)


static func _read(id: String) -> Dictionary:
	if _rows.is_empty():
		var schema: Array[ColumnSpec] = [ColumnSpec.id("id")]
		for column in AMOUNTS:
			schema.append(ColumnSpec.number(column, 0.01))
		for column in COUNTS:
			schema.append(ColumnSpec.integer(column, 1))
		for row in CsvTableLoader.load_table(VALUES, schema, ConfigService.errors):
			_rows[row["id"]] = row
	return _rows.get(id, {})


func _process(delta: float) -> void:
	_age += delta
	var life: float = _values["duration"]
	# The smoke and the last shards outlast the flash.
	if _age >= life * 1.6:
		queue_free()
		return
	for material in _materials:
		material.set_shader_parameter("age", _age)
	var left := maxf(1.0 - _age / (life * 0.8), 0.0)
	_light.light_energy = _values["light_energy"] * left * left


func _build(tint: Color, away: float) -> void:
	var size: float = _values["size"]
	var random := RandomNumberGenerator.new()
	random.randomize()
	_smoke(size, tint, away, random)
	_flash(size, tint, random)
	_ring(size, tint, away, random)
	_chips(size, tint, away, random)
	_sparks(size, tint, away, random)
	_light.light_color = tint
	_light.light_energy = _values["light_energy"]
	_light.omni_range = _values["light_range"]
	_light.position.z = 0.25
	add_child(_light)


func _flash(size: float, tint: Color, random: RandomNumberGenerator) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size
	var material := _material(FLASH, tint)
	material.set_shader_parameter("seed", random.randf() * 40.0)
	_add(quad, material).position.z = 0.02


## A thin pressure wave, turned away from the camera so it reads as a ring in space.
func _ring(size: float, tint: Color, away: float, random: RandomNumberGenerator) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * size * 1.35
	var material := _material(RING, tint)
	material.set_shader_parameter("seed", random.randf() * 40.0)
	var ring := _add(quad, material)
	if away == 0.0:
		ring.rotation = Vector3(random.randf_range(0.5, 1.0), random.randf_range(-0.5, 0.5), 0)
	else:
		# Flat against the wall it struck.
		ring.rotation = Vector3(0, 1.15 * away, 0)


func _sparks(size: float, tint: Color, away: float, random: RandomNumberGenerator) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var speed: float = _values["spark_speed"]
	var field := _field(quad, int(_values["sparks"]), func() -> Vector3:
		return _spray(away, random) * speed * random.randf_range(0.2, 1.15), random)
	var material := _material(SPARKS, tint)
	material.set_shader_parameter("size", size)
	_add_field(field, material)


func _chips(size: float, tint: Color, away: float, random: RandomNumberGenerator) -> void:
	var box := BoxMesh.new()
	box.size = Vector3(0.075, 0.045, 0.03) * (0.6 + size * 0.4)
	var speed: float = _values["spark_speed"] * 0.5
	var field := _field(box, int(_values["chips"]), func() -> Vector3:
		return (_spray(away, random) + Vector3(0, 0.45, 0)) * speed * random.randf_range(0.5, 1.0), random)
	var material := _material(CHIPS, tint)
	material.set_shader_parameter("body", METAL if away == 0.0 else GRIT)
	_add_field(field, material)


func _smoke(size: float, tint: Color, away: float, random: RandomNumberGenerator) -> void:
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE
	var field := _field(quad, int(_values["smoke"]), func() -> Vector3:
		var drift := _spray(away, random) * size * random.randf_range(0.3, 0.9)
		return Vector3(drift.x, drift.y, 0), random)
	var material := _material(SMOKE, tint)
	material.set_shader_parameter("size", size)
	_add_field(field, material)


## A unit direction: all round, or in a wide cone off a wall. Leans toward the camera.
func _spray(away: float, random: RandomNumberGenerator) -> Vector3:
	var angle := random.randf() * TAU
	var direction := Vector3(cos(angle), sin(angle), random.randf_range(-0.35, 0.9))
	if away != 0.0:
		direction.x = absf(direction.x) * away + away * 0.35
	return direction.normalized()


## Copies of `mesh` whose start velocity and seed travel to the shader as custom data.
func _field(mesh: Mesh, count: int, velocity: Callable, random: RandomNumberGenerator) -> MultiMesh:
	var field := MultiMesh.new()
	field.transform_format = MultiMesh.TRANSFORM_3D
	field.use_custom_data = true
	field.mesh = mesh
	field.instance_count = count
	for index in count:
		var start: Vector3 = velocity.call()
		field.set_instance_transform(index, Transform3D.IDENTITY)
		field.set_instance_custom_data(index, Color(start.x, start.y, start.z, random.randf()))
	return field


func _material(shader: Shader, tint: Color) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tint", tint)
	material.set_shader_parameter("life", _values["duration"])
	material.set_shader_parameter("age", 0.0)
	_materials.append(material)
	return material


func _add(mesh: Mesh, material: Material) -> MeshInstance3D:
	var plane := Shapes.add(self, mesh, Vector3.ZERO, material)
	plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return plane


func _add_field(field: MultiMesh, material: Material) -> void:
	var instance := MultiMeshInstance3D.new()
	instance.multimesh = field
	instance.material_override = material
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# The shader carries the pieces well past the mesh it starts from.
	instance.custom_aabb = AABB(Vector3.ONE * -6.0, Vector3.ONE * 12.0)
	add_child(instance)
