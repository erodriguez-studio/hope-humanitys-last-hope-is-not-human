extends Node3D
## The lab's chamber: gridded concrete floor, back wall, sides and ceiling, with its own light. No
## collision of its own. Values in gamedata/debug/lab/room.csv.

const SHADER := preload("grid_concrete.gdshader")
const PATH := "res://gamedata/debug/lab/room.csv"


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = [ColumnSpec.text("concrete"), ColumnSpec.text("line"), ColumnSpec.text("light"),
		ColumnSpec.text("ambient")]
	for key: String in ["front", "cell", "ambient_energy", "sun_energy", "glow"]:
		columns.append(ColumnSpec.number(key, 0.05))
	return columns


func build(width: float, height: float) -> void:
	var errors: PackedStringArray = []
	var values := CsvTableLoader.load_values(PATH, schema(), errors)
	for message in errors:
		push_error("Configuration error: " + message)
	var back := -ArenaHall.WALL_Z
	var front: float = values["front"]
	var material := ShaderMaterial.new()
	material.shader = SHADER
	material.set_shader_parameter("concrete", Color.html(values["concrete"]))
	material.set_shader_parameter("line", Color.html(values["line"]))
	material.set_shader_parameter("light", Color.html(values["light"]))
	material.set_shader_parameter("glow", values["glow"])
	material.set_shader_parameter("cell", values["cell"])
	material.set_shader_parameter("center_x", width / 2.0)
	var depth := back + front
	var middle := (front - back) / 2.0
	# Floor, ceiling, back wall and both sides, as slabs whose inner face is the surface.
	_slab(material, Vector3(width + 2.0, 1.0, depth), Vector3(width / 2.0, -0.5, middle))
	_slab(material, Vector3(width + 2.0, 1.0, depth), Vector3(width / 2.0, height + 0.5, middle))
	_slab(material, Vector3(width + 2.0, height, 1.0), Vector3(width / 2.0, height / 2.0, -back - 0.5))
	for x: float in [-0.5, width + 0.5]:
		_slab(material, Vector3(1.0, height, depth), Vector3(x, height / 2.0, middle))
	_light(values)


func _slab(material: ShaderMaterial, size: Vector3, at: Vector3) -> void:
	var box := BoxMesh.new()
	box.size = size
	var mesh := MeshInstance3D.new()
	mesh.mesh = box
	mesh.material_override = material
	mesh.position = at
	# The room is closed: its shell must not keep the sun from what is inside.
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)


func _light(values: Dictionary) -> void:
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = Color.BLACK
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color.html(values["ambient"])
	environment.ambient_light_energy = values["ambient_energy"]
	environment.glow_enabled = true
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var sun := DirectionalLight3D.new()
	sun.rotation = Vector3(-0.8, -0.35, 0)
	sun.light_energy = values["sun_energy"]
	sun.shadow_enabled = true
	add_child(sun)
