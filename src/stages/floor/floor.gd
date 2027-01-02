class_name Floor
## The visible ground of a solid block, styled by zone: a textured body as deep as the ground behind
## the route, flat, with nothing sticking out. No collision.

const KINDS: Array[String] = ["yard", "street", "metro", "sewers", "station", "metal", "tile", "tech"]
## Half depth of the play blocks, and where the ground behind them ends.
const FRONT := 1.5
const BACK := -4.5
## Blocks thinner than this are ledges: they are drawn as thick as they are.
const LEDGE := 1.0
## Depth of the layer that has fallen away beside a turning road, and its broken edge: X back from the
## block's end, and Z.
const CRUMBLED := 1.1
const BROKEN_EDGE: Array[Vector2] = [Vector2(0, -1.5), Vector2(-0.25, -0.8), Vector2(0, 0.2), Vector2(-0.55, 0.5),
		Vector2(-0.7, 0.95), Vector2(-1.5, 1.05), Vector2(-2.0, 1.45), Vector2(-2.7, 1.5)]
## Where the platform ends and the track behind it starts: see the metro floor shader.
const TRACK_EDGE := -1.5


## The floor of the zone a block starts in; `zones` are in stage order.
static func zone_of(zones: Array[FloorDefinition], x: float) -> FloorDefinition:
	var result := zones[0]
	for zone in zones:
		if x >= zone.from_x:
			result = zone
	return result


## `block` is left edge, top edge, width, height.
## `road_end` breaks a street off: see the street floor shader.
## Without `crumbles` the block stays whole beside the turn, for a road whose ground carries on past it.
## A block raised over `track_y` is only as deep as the platform, so the track runs on behind it.
static func build(parent: Node3D, block: Rect2, zone: FloorDefinition, road_end := Vector3.ZERO, track_y := NAN, road_start := Vector3.ZERO, crumbles := true) -> void:
	# Local X is 0 at the left edge and local Y is 0 on the walking surface.
	var root := Node3D.new()
	root.position = Vector3(block.position.x, block.position.y, 0)
	parent.add_child(root)
	var width := block.size.x
	var deep := block.size.y if block.size.y < LEDGE else maxf(block.size.y, zone.depth)
	var material := zone_material(zone, block.position.y)
	if road_end != Vector3.ZERO:
		material.set_shader_parameter("road_end", road_end)
	if road_start != Vector3.ZERO:
		material.set_shader_parameter("road_start", road_start)
	var back := BACK
	if not is_nan(track_y) and block.position.y > track_y:
		back = TRACK_EDGE
		var rise := block.position.y - track_y
		Shapes.box(root, Vector3(width, LEDGE, TRACK_EDGE - BACK), Vector3(width / 2.0, -rise - LEDGE / 2.0, (TRACK_EDGE + BACK) / 2.0),
				zone_material(zone, track_y))
	var under := 0.0
	if road_end != Vector3.ZERO and crumbles:
		under = CRUMBLED
		_broken_top(root, width, material)
	Shapes.box(root, Vector3(width, deep - under, FRONT - back), Vector3(width / 2.0, -under - (deep - under) / 2.0, (FRONT + back) / 2.0), material)


## The top layer of a block whose road turns away: its outline follows the turn, so the ground reads as
## broken off outside it. It still reaches the whole block where Hope walks.
static func _broken_top(root: Node3D, width: float, material: Material) -> void:
	# X from the block's end, and Z.
	var outline := PackedVector2Array([Vector2(-width, BACK), Vector2(0, BACK)])
	for point: Vector2 in BROKEN_EDGE:
		outline.append(point)
	outline.append(Vector2(-width, FRONT))
	var builder := MeshBuilder.new()
	builder.plate(material, outline, CRUMBLED, MeshBuilder.place(0, -CRUMBLED / 2.0, 0, 0.0, PI / 2.0), 0.0)
	var mesh := builder.build(root)
	mesh.position.x = width


## A solid wedge against the side of a block, so the drop goes down slightly on the diagonal.
## `shape` is the X of the edge, its top, how far the foot reaches out and its height.
static func slope(parent: Node3D, shape: Rect2, zone: FloorDefinition) -> void:
	var run := shape.size.x
	var drop := shape.size.y
	var body := StaticBody3D.new()
	body.position = Vector3(shape.position.x, shape.position.y, 0)
	parent.add_child(body)
	var points := PackedVector3Array()
	for z: float in [-FRONT, FRONT]:
		points.append_array([Vector3(0, 0, z), Vector3(run, -drop, z), Vector3(0, -drop, z)])
	var convex := ConvexPolygonShape3D.new()
	convex.points = points
	var collision := CollisionShape3D.new()
	collision.shape = convex
	body.add_child(collision)
	var outline := PackedVector2Array([Vector2(0, 0), Vector2(run, -drop), Vector2(0, -drop)])
	var builder := MeshBuilder.new()
	builder.plate(zone_material(zone, shape.position.y), outline, FRONT - BACK, MeshBuilder.place(0, 0, (FRONT + BACK) / 2.0), 0.0)
	builder.build(body)


## Ground that goes downhill, solid down to `bottom`. `shape` is the X and Y of its upper end, then of
## its lower one.
static func ramp(parent: Node3D, shape: Vector4, bottom: float, zone: FloorDefinition, road_end := Vector3.ZERO) -> void:
	var material := zone_material(zone, shape.y)
	if road_end != Vector3.ZERO:
		material.set_shader_parameter("road_end", road_end)
	material.set_shader_parameter("slope", (shape.y - shape.w) / (shape.z - shape.x))
	material.set_shader_parameter("slope_from_x", shape.x)
	var high := Vector2(shape.x, shape.y)
	var low := Vector2(shape.z, shape.w)
	var outline := PackedVector2Array([high, low, Vector2(low.x, bottom), Vector2(high.x, bottom)])
	var body := StaticBody3D.new()
	parent.add_child(body)
	var points := PackedVector3Array()
	for point in outline:
		points.append_array([Vector3(point.x, point.y, -FRONT), Vector3(point.x, point.y, FRONT)])
	var convex := ConvexPolygonShape3D.new()
	convex.points = points
	var collision := CollisionShape3D.new()
	collision.shape = convex
	body.add_child(collision)
	var builder := MeshBuilder.new()
	builder.plate(material, outline, FRONT - BACK, MeshBuilder.place(0, 0, (FRONT + BACK) / 2.0), 0.0)
	builder.build(body)


## A solid rise of the ground over `base`: a ramp of `run` up, a level stretch and a ramp down.
static func mound(parent: Node3D, from: float, to: float, base: float, height: float, run: float, zone: FloorDefinition) -> void:
	var top := base + height
	var up := zone_material(zone, base)
	up.set_shader_parameter("slope", -height / run)
	up.set_shader_parameter("slope_from_x", from)
	var down := zone_material(zone, top)
	down.set_shader_parameter("slope", height / run)
	down.set_shader_parameter("slope_from_x", to - run)
	_solid(parent, PackedVector2Array([Vector2(from, base), Vector2(from + run, top), Vector2(from + run, base)]), up)
	_solid(parent, PackedVector2Array([Vector2(from + run, base), Vector2(from + run, top), Vector2(to - run, top), Vector2(to - run, base)]), zone_material(zone, top))
	_solid(parent, PackedVector2Array([Vector2(to - run, base), Vector2(to - run, top), Vector2(to, base)]), down)


## A convex body with its ground drawn on it; `outline` is in world X and Y.
static func _solid(parent: Node3D, outline: PackedVector2Array, material: Material) -> void:
	var body := StaticBody3D.new()
	parent.add_child(body)
	var points := PackedVector3Array()
	for point in outline:
		points.append_array([Vector3(point.x, point.y, -FRONT), Vector3(point.x, point.y, FRONT)])
	var convex := ConvexPolygonShape3D.new()
	convex.points = points
	var collision := CollisionShape3D.new()
	collision.shape = convex
	body.add_child(collision)
	var builder := MeshBuilder.new()
	builder.plate(material, outline, FRONT - BACK, MeshBuilder.place(0, 0, (FRONT + BACK) / 2.0), 0.0)
	builder.build(body)


static func zone_material(zone: FloorDefinition, top_y: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://src/stages/floor/%s/%s_floor.gdshader" % [zone.kind, zone.kind])
	material.set_shader_parameter("surface_color", zone.surface)
	material.set_shader_parameter("face_color", zone.face)
	material.set_shader_parameter("accent_color", zone.accent)
	material.set_shader_parameter("top_y", top_y)
	material.set_shader_parameter("cliffs", 1.0 if zone.cliffs else 0.0)
	return material
