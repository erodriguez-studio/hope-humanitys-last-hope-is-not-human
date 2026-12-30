class_name BackWall
## The wall where the ground behind the route ends, up to the ceiling or, in an open shaft, up to the
## street. No collision.

const KINDS: Array[String] = ["metro", "sewers"]
const Z := -4.55
## How far below the floor it reaches, behind the pits.
const DEPTH := 10.0
const COPING := Color(0.15, 0.16, 0.24)
const RAIL := Color(0.14, 0.17, 0.28)


## `ceiling` is the lower edge of the roof along the wall, from left to right.
static func build(parent: Node3D, wall: WallDefinition, ceiling: PackedVector2Array) -> void:
	var outline := PackedVector2Array([Vector2(wall.from_x, wall.floor_y - DEPTH), Vector2(wall.to_x, wall.floor_y - DEPTH)])
	if wall.is_shaft():
		outline.append_array([Vector2(wall.to_x, wall.top), Vector2(wall.from_x, wall.top)])
	else:
		for index in range(ceiling.size() - 1, -1, -1):
			# Tucked a little behind the roof, so no gap shows between them.
			outline.append(ceiling[index] + Vector2(0, 0.3))
	var material := ShaderMaterial.new()
	material.shader = load("res://src/stages/wall/%s/%s_wall.gdshader" % [wall.kind, wall.kind])
	material.set_shader_parameter("tile_color", wall.tile)
	material.set_shader_parameter("base_color", wall.base)
	material.set_shader_parameter("accent_color", wall.accent)
	material.set_shader_parameter("floor_y", wall.floor_y)
	var builder := MeshBuilder.new()
	builder.plate(material, outline, 0.04, MeshBuilder.place(0, 0, Z), 0.0)
	builder.build(parent)
	if wall.is_shaft():
		_street_edge(parent, wall)
		return
	# The sewers' fittings are props of the decoration list.
	if wall.kind == "metro":
		MetroWall.details(parent, wall)


## The coping of a shaft's retaining wall and the guard rail along the street above it.
static func _street_edge(parent: Node3D, wall: WallDefinition) -> void:
	var root := Node3D.new()
	root.position = Vector3(wall.from_x, wall.top, Z)
	parent.add_child(root)
	var width := wall.to_x - wall.from_x
	var piece := Sculpt.new(0.7)
	piece.rust = 0.12
	var start := maxf(wall.rail_from - wall.from_x, 0.0)
	piece.box(COPING, Vector3(width - start, 0.24, 0.34), Vector3((start + width) / 2.0, -0.1, 0.12))
	var x := start + 0.2
	while x < width:
		# A few posts bent where something broke through.
		var lean := 0.35 if int(x / 0.7) % 6 == 3 else 0.0
		piece.rod(RAIL, Vector3(x, 0.0, 0.16), Vector3(x + lean, 0.95, 0.16), 0.03)
		x += 0.7
	for y: float in [0.5, 0.95]:
		piece.rod(RAIL, Vector3(start, y, 0.16), Vector3(width, y, 0.16), 0.024)
	piece.commit(root, root.position.y)

