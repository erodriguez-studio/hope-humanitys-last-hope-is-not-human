class_name BranchRoad
## A raised stretch of road behind the route, with its guard rails and piers: where the road goes
## instead of on, turning right behind the ruined building, or, `incoming`, where it comes from, out of
## the left behind the metro's exit. The turn that joins it is painted by the street floor. No
## collision.

## Radius of the first turn: it must match the one in the stage's ROAD_BREAK.
const TURN := 2.5
## How far it runs straight back before turning behind the building, and the radius of that turn.
const BACK_LEG := 4.5
const BEHIND := 3.5
const ARC_STEPS := 10
const CONCRETE := Color(0.17, 0.18, 0.27)
const RAIL := Color(0.14, 0.17, 0.28)
const DECK := 0.6
## Distance between piers, and how far down they reach.
const SPAN := 6.0
const PIER := 14.0


## Local origin is the middle of the road where it leaves or reaches the ground; it is `width` across and runs
## `run` to one side once behind.
static func build(root: Node3D, width: float, run: float, incoming := false) -> void:
	var path := _path(-run if incoming else run, -BEHIND if incoming else BEHIND)
	_surface(root, path, width, incoming)
	var piece := Sculpt.new(0.8)
	piece.rust = 0.08
	var half := width / 2.0
	var travelled := 0.0
	var next_pier := SPAN * 0.8
	for index in path.size() - 1:
		var from := path[index]
		var to := path[index + 1]
		var along := to - from
		var long := along.length()
		var turn := Vector3(0, atan2(-along.x, -along.z), 0)
		var middle := (from + to) / 2.0
		piece.box(CONCRETE, Vector3(width + 0.16, DECK, long + 0.12), middle + Vector3(0, -DECK / 2.0 - 0.03, 0), turn)
		for side: float in [-1.0, 1.0]:
			var out := _right(along) * side * (half + 0.04)
			piece.box(CONCRETE.lightened(0.1), Vector3(0.16, 0.18, long + 0.06), middle + out + Vector3(0, 0.05, 0), turn)
			for y: float in [0.55, 0.95]:
				piece.rod(RAIL, from + out + Vector3(0, y, 0), to + out + Vector3(0, y, 0), 0.024)
			var count := maxi(1, roundi(long / 0.9))
			for post in count:
				var at := from.lerp(to, float(post) / count) + out
				piece.rod(RAIL, at + Vector3(0, 0.1, 0), at + Vector3(0, 0.95, 0), 0.03)
		while next_pier < travelled + long:
			var at := from.lerp(to, (next_pier - travelled) / long)
			piece.box(CONCRETE.darkened(0.2), Vector3(0.7, PIER, 0.7), at + Vector3(0, -DECK - PIER / 2.0, 0), turn)
			piece.box(CONCRETE.darkened(0.1), Vector3(width, 0.3, 0.8), at + Vector3(0, -DECK - 0.1, 0), turn)
			next_pier += SPAN
		travelled += long
	piece.commit(root, root.position.y)


## The middle of the road from the ground outward: back, round the turn and on to the side. `radius`
## and `run` are negative to turn left.
static func _path(run: float, radius: float) -> PackedVector3Array:
	var result := PackedVector3Array([Vector3.ZERO])
	var centre := Vector3(radius, 0, -BACK_LEG)
	for step in ARC_STEPS + 1:
		var angle := PI / 2.0 * step / ARC_STEPS
		result.append(centre + Vector3(-cos(angle) * radius, 0, -sin(angle) * absf(radius)))
	var corner := result[result.size() - 1]
	var pieces := maxi(1, roundi(absf(run) / SPAN))
	for step in pieces:
		result.append(corner + Vector3(run * (step + 1) / pieces, 0, 0))
	return result


static func _right(along: Vector3) -> Vector3:
	return Vector3(-along.z, 0, along.x).normalized()


## The same asphalt as the street's, with its lane line carried on from the turn: UV is the distance
## along the road and across it.
static func _surface(root: Node3D, path: PackedVector3Array, width: float, incoming: bool) -> void:
	var zone := Floor.zone_of(ConfigService.stage_00_floor, root.position.x)
	var material := ShaderMaterial.new()
	material.shader = load("res://src/stages/floor/%s/%s_floor.gdshader" % [zone.kind, zone.kind])
	material.set_shader_parameter("surface_color", zone.surface)
	material.set_shader_parameter("face_color", zone.face)
	material.set_shader_parameter("accent_color", zone.accent)
	material.set_shader_parameter("top_y", root.position.y)
	material.set_shader_parameter("ribbon", true)
	# The distance along the painted road where the two meet, so the dashes carry on. Coming in, that
	# distance falls away from the ground and the two sides swap.
	var sense := -1.0 if incoming else 1.0
	var travelled := root.position.x - sense * TURN + sense * (TURN * PI / 2.0 - TURN - root.position.z)
	var start := travelled
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for index in path.size() - 1:
		var from := path[index]
		var to := path[index + 1]
		var long := from.distance_to(to)
		var right := _right(to - from) * width / 2.0
		# Each end leans with the stretch beside it, so no wedge opens on the turn.
		var from_right := right if index == 0 else _right(to - path[index - 1]) * width / 2.0
		var to_right := right if index == path.size() - 2 else _right(path[index + 2] - from) * width / 2.0
		var corners := [
			[from - from_right, Vector2(travelled, -width / 2.0)], [to - to_right, Vector2(travelled + long, -width / 2.0)],
			[from + from_right, Vector2(travelled, width / 2.0)], [to + to_right, Vector2(travelled + long, width / 2.0)],
		]
		for corner: int in [0, 1, 2, 2, 1, 3]:
			var uv: Vector2 = corners[corner][1]
			tool.set_normal(Vector3.UP)
			tool.set_uv(Vector2(start + sense * (uv.x - start), sense * uv.y))
			tool.add_vertex(corners[corner][0])
		travelled += long
	var mesh := MeshInstance3D.new()
	mesh.mesh = tool.commit()
	mesh.material_override = material
	root.add_child(mesh)
