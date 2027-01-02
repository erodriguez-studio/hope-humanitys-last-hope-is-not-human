class_name Ceiling
## The visible roof of an underground zone and the walls that rise with it, flat and textured by
## zone, and the slab over the rooms and galleries of stages 01 to 11. No collision of its own.

const KINDS: Array[String] = ["metro", "sewers"]
## Half depth of the play blocks, and where the roof behind them ends.
const FRONT := 1.5
const BACK := -4.5
## How high the solid above a climbing ceiling reaches, out of the view.
const TOP := 20.0


## The ceiling of the zone at this X; `zones` are in stage order.
static func zone_of(zones: Array[CeilingDefinition], x: float) -> CeilingDefinition:
	var result := zones[0]
	for zone in zones:
		if x >= zone.from_x:
			result = zone
	return result


## `block` is left edge, top edge, width, height.
static func build(parent: Node3D, block: Rect2, zone: CeilingDefinition) -> void:
	var bottom := block.position.y - block.size.y
	var material := _material(zone, bottom)
	var x := block.position.x + block.size.x / 2.0
	# As deep as the ground behind the route, so its side reads as a solid mass.
	Shapes.box(parent, Vector3(block.size.x, block.size.y, FRONT - BACK), Vector3(x, bottom + block.size.y / 2.0, (FRONT + BACK) / 2.0), material)


## A ceiling that carries on from a level one and climbs towards the way out, with the same depth.
## `shape` is the X and height of its lower edge where it starts, then where it ends.
static func ramp(parent: Node3D, shape: Vector4, zone: CeilingDefinition) -> void:
	var material := _material(zone, shape.y)
	material.set_shader_parameter("slope", (shape.w - shape.y) / (shape.z - shape.x))
	material.set_shader_parameter("slope_from_x", shape.x)
	var low := Vector2(shape.x, shape.y)
	var high := Vector2(shape.z, shape.w)
	var outline := PackedVector2Array([low, high, Vector2(high.x, TOP), Vector2(low.x, TOP)])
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


## The solid over a room or a gallery of stages 01 to 11, from `bottom` up and as deep as the ground,
## so its underside recedes as the metro's does. It casts no shadow: the lamps under it light the place.
static func slab(parent: Node3D, from: float, to: float, bottom: float, height: float, color: Color, light: Color) -> void:
	var material := ShaderMaterial.new()
	material.shader = preload("res://src/stages/ceiling/slab/slab_ceiling.gdshader")
	material.set_shader_parameter("surface_color", color.darkened(0.3))
	material.set_shader_parameter("face_color", color)
	material.set_shader_parameter("accent_color", light)
	material.set_shader_parameter("bottom_y", bottom)
	var size := Vector3(to - from, height, FRONT - BACK)
	var mesh := Shapes.box(parent, size, Vector3((from + to) / 2.0, bottom + height / 2.0, (FRONT + BACK) / 2.0), material)
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A wall behind the route, standing on the local origin of `root`, in the ceiling's finish.
static func wall(root: Node3D, width: float, height: float, zone: CeilingDefinition) -> void:
	Shapes.box(root, Vector3(width, height, 0.5), Vector3(0, height / 2.0, 0), _material(zone, root.position.y))


## A piece of wall of any outline, in the ceiling's finish: its facade starts `base` over the local
## origin of `root`.
static func panel(root: Node3D, outline: PackedVector2Array, at: Vector3, depth: float, base: float, zone: CeilingDefinition) -> void:
	var builder := MeshBuilder.new()
	builder.plate(_material(zone, root.position.y + base), outline, depth, MeshBuilder.place(at.x, at.y, at.z), 0.0)
	builder.build(root)


static func _material(zone: CeilingDefinition, bottom_y: float) -> ShaderMaterial:
	var material := ShaderMaterial.new()
	material.shader = load("res://src/stages/ceiling/%s/%s_ceiling.gdshader" % [zone.kind, zone.kind])
	material.set_shader_parameter("surface_color", zone.surface)
	material.set_shader_parameter("face_color", zone.face)
	material.set_shader_parameter("accent_color", zone.accent)
	material.set_shader_parameter("bottom_y", bottom_y)
	return material
