extends Node3D
## A shot in flight, with volume: a round plasma body that tapers into its tail, a halo, rings tilted in
## space, strands winding round the tail and the light it throws. Its visual size per level comes from
## gamedata/player/weapon/bolt/; the collision stays the shot's radius.

const VALUES := "res://gamedata/player/weapon/bolt/bolt.csv"
const COUNTS: PackedStringArray = ["rings", "strands"]
const AMOUNTS: PackedStringArray = ["thickness", "tail", "halo", "light_energy", "light_range"]
const BODY := preload("res://src/player/weapon/effects/bolt/body.gdshader")
const HALO := preload("res://src/player/weapon/effects/bolt/halo.gdshader")
const RING := preload("res://src/player/weapon/effects/bolt/ring.gdshader")
const STRAND := preload("res://src/player/weapon/effects/bolt/strand.gdshader")
const AROUND := 24
const STRAND_STEPS := 40

static var _rows := {}

var _growing: Array[ShaderMaterial] = []


## Added to `parent`, its head at the origin, flying toward `direction` (1 right, -1 left).
static func build(parent: Node3D, shot: ShotDefinition, direction: float) -> void:
	var values := _read(shot.id)
	if values.is_empty():
		return
	var bolt: Node3D = new()
	if direction < 0.0:
		bolt.rotation.y = PI
	parent.add_child(bolt)
	bolt._assemble(values, shot)


static func _read(id: String) -> Dictionary:
	if _rows.is_empty():
		var schema: Array[ColumnSpec] = [ColumnSpec.id("id")]
		for column in AMOUNTS:
			schema.append(ColumnSpec.number(column, 0.01))
		for column in COUNTS:
			schema.append(ColumnSpec.integer(column))
		for row in CsvTableLoader.load_table(VALUES, schema, ConfigService.errors):
			_rows[row["id"]] = row
	return _rows.get(id, {})


func _assemble(values: Dictionary, shot: ShotDefinition) -> void:
	var radius: float = shot.radius * values["thickness"]
	var tail: float = radius * values["tail"]
	var shape := _teardrop(radius, tail)
	var halo := _material(HALO, shot.color, radius, tail)
	halo.set_shader_parameter("swell", radius * (float(values["halo"]) - 1.0))
	halo.render_priority = -1
	_add(shape, halo)
	_add(shape, _material(BODY, shot.color, radius, tail))
	for index in int(values["rings"]):
		_ring(index, shot.color, radius)
	var strands := int(values["strands"])
	if strands > 0:
		var ribbon := _ribbon()
		for index in strands:
			var strand := _material(STRAND, shot.color, radius, tail)
			strand.set_shader_parameter("phase", TAU * index / strands)
			_add(ribbon, strand)
	var light := OmniLight3D.new()
	light.light_color = shot.color
	light.light_energy = values["light_energy"]
	light.omni_range = values["light_range"]
	light.position.z = 0.2
	add_child(light)
	# The tail draws out of the muzzle instead of through the player.
	var tween := create_tween().set_process_mode(Tween.TWEEN_PROCESS_PHYSICS)
	tween.tween_method(_grow, 0.0, 1.0, tail / shot.speed)
	_grow(0.0)


func _grow(amount: float) -> void:
	for material in _growing:
		material.set_shader_parameter("growth", amount)


## Each ring turns about the line of flight, leaning so the camera sees it as an ellipse.
func _ring(index: int, tint: Color, radius: float) -> void:
	var torus := TorusMesh.new()
	var reach := radius * (1.45 - index * 0.14)
	torus.inner_radius = reach - radius * 0.09
	torus.outer_radius = reach + radius * 0.09
	torus.rings = 36
	torus.ring_segments = 6
	var material := ShaderMaterial.new()
	material.shader = RING
	material.set_shader_parameter("tint", tint)
	material.set_shader_parameter("phase", index * 0.37)
	var ring := _add(torus, material)
	# The torus lies flat: stand it across the flight, then lean it, each one its own way.
	ring.basis = Basis(Vector3.UP, 0.62 - index * 0.2) * Basis(Vector3.BACK, PI / 2.0 + (index - 1) * 0.35)
	ring.position.x = -radius * index * 0.95


func _material(shader: Shader, tint: Color, radius: float, tail: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = shader
	material.set_shader_parameter("tint", tint)
	material.set_shader_parameter("radius", radius)
	material.set_shader_parameter("tail", tail)
	_growing.append(material)
	return material


func _add(mesh: Mesh, material: Material) -> MeshInstance3D:
	var instance := Shapes.add(self, mesh, Vector3.ZERO, material)
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	# Shaders draw the strands and the halo past their meshes.
	instance.extra_cull_margin = 4.0
	return instance


## A ball at the head drawn out to a point behind, turned round the line of flight.
static func _teardrop(radius: float, tail: float) -> ArrayMesh:
	# Each profile entry: distance along the flight, radius, slope of the radius.
	var profile: Array[Vector3] = []
	for step in 17:
		var s := 1.0 - step / 16.0
		profile.append(Vector3(-s * tail, radius * (1.0 - s * s * (3.0 - 2.0 * s)), 6.0 * radius * s * (1.0 - s) / tail))
	for step in range(1, 11):
		var angle := step / 10.0 * PI / 2.0
		profile.append(Vector3(radius * sin(angle), radius * cos(angle), -tan(minf(angle, 1.54))))
	var vertices := PackedVector3Array()
	var normals := PackedVector3Array()
	var indices := PackedInt32Array()
	for entry in profile:
		for side in AROUND + 1:
			var turn := TAU * side / AROUND
			vertices.append(Vector3(entry.x, cos(turn) * entry.y, sin(turn) * entry.y))
			normals.append(Vector3(-entry.z, cos(turn), sin(turn)).normalized())
	for row in profile.size() - 1:
		for side in AROUND:
			var a := row * (AROUND + 1) + side
			var b := a + AROUND + 1
			indices.append_array([a, b, a + 1, a + 1, b, b + 1])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_NORMAL] = normals
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh


## A flat strip the strand shader winds into a helix: UV.x runs head to tail, UV.y across.
static func _ribbon() -> ArrayMesh:
	var vertices := PackedVector3Array()
	var uvs := PackedVector2Array()
	for step in STRAND_STEPS + 1:
		for side in 2:
			vertices.append(Vector3(-float(step) / STRAND_STEPS, side, 0))
			uvs.append(Vector2(float(step) / STRAND_STEPS, side))
	var indices := PackedInt32Array()
	for step in STRAND_STEPS:
		var a := step * 2
		indices.append_array([a, a + 2, a + 1, a + 1, a + 2, a + 3])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_TEX_UV] = uvs
	arrays[Mesh.ARRAY_INDEX] = indices
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	return mesh
