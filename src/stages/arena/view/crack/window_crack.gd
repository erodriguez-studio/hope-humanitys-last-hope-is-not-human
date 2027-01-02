extends MeshInstance3D
## A blow in the middle of the panorama window and the cracks that run out from it. It never
## changes. Values in gamedata/stages/arena/view/crack.csv.

const VALUES := "res://gamedata/stages/arena/view/crack.csv"
const SHADER := preload("window_crack.gdshader")
const RAYS := 17
## Length of each stretch of a crack.
const STRIDE := 0.34

var _opening: Rect2
var _reach: float
var _values := {}
var _material := ShaderMaterial.new()
## How much shorter than the longest the crack being drawn stops.
var _lag := 0.0
var _tool := SurfaceTool.new()


## `opening` is the glass and `blow` where it was struck, both seen from the front.
func _init(opening: Rect2, blow: Vector2, random: RandomNumberGenerator) -> void:
	_opening = Rect2(opening.position - blow, opening.size)
	_reach = maxf(-_opening.position.x, _opening.end.x)
	var schema: Array[ColumnSpec] = []
	for key: String in ["size", "width", "opacity"]:
		schema.append(ColumnSpec.number(key, 0.001))
	var errors: PackedStringArray = []
	_values = CsvTableLoader.load_values(VALUES, schema, errors)
	for message in errors:
		push_error("Configuration error: " + message)
	if _values.is_empty():
		return
	_material.shader = SHADER
	_material.render_priority = 1
	_material.set_shader_parameter("opacity", _values["opacity"])
	_material.set_shader_parameter("grown", _values["size"])
	_build(random)
	material_override = _material
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func _build(random: RandomNumberGenerator) -> void:
	_tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	var rays: Array[PackedVector2Array] = []
	for ray in RAYS:
		var angle := TAU * (ray + random.randf_range(-0.48, 0.48)) / RAYS
		var line := _run(Vector2.ZERO, angle, 80, random)
		rays.append(line)
		_lag = random.randf_range(0.0, 0.6)
		_draw_line(line, 0.0, 1.0)
		# Forks, shorter and thinner.
		var at := random.randi_range(2, 5)
		while at < line.size() - 1:
			var way := 1.0 if random.randf() < 0.5 else -1.0
			var fork := _run(line[at], (line[at] - line[at - 1]).angle() + way * random.randf_range(0.4, 0.9), random.randi_range(3, 9), random)
			_draw_line(fork, at * STRIDE, 0.6)
			at += random.randi_range(3, 7)
	# Rings that tie one crack to the next, close together by the blow, and the shards between them.
	_lag = 0.6
	var level := 1
	while level < 26:
		for ray in RAYS:
			var a := rays[ray]
			var b := rays[(ray + 1) % RAYS]
			if level >= mini(a.size(), b.size()):
				continue
			if random.randf() < (0.7 if level < 3 else 0.3):
				_draw_line(PackedVector2Array([a[level], b[clampi(level + random.randi_range(-1, 1), 1, b.size() - 1)]]), level * STRIDE, 0.6, 0.0)
			if random.randf() < 0.5:
				_shard(a[level - 1], b[level - 1], b[level], a[level], level * STRIDE, random.randf_range(0.04, 0.2))
		level += 1 if level < 3 else random.randi_range(2, 3)
	mesh = _tool.commit()


## A crack running out from `from`, straight but for a few sharp turns, until it meets the frame.
func _run(from: Vector2, angle: float, strides: int, random: RandomNumberGenerator) -> PackedVector2Array:
	var points := PackedVector2Array([from])
	var heading := angle
	for index in strides:
		# Glass runs straight and now and then snaps aside.
		if random.randf() < 0.22:
			heading = angle + random.randf_range(-0.38, 0.38)
		var next := points[-1] + Vector2.from_angle(heading) * STRIDE
		if not _opening.has_point(next):
			points.append(next.clamp(_opening.position, _opening.end))
			break
		points.append(next)
	return points


## `far` is how far from the blow it starts; `gain` 0 keeps that distance along it, as on a ring.
func _draw_line(points: PackedVector2Array, far: float, thick: float, gain := 1.0) -> void:
	for index in points.size() - 1:
		var from := points[index]
		var to := points[index + 1]
		var side := (to - from).orthogonal().normalized()
		var starts := far + index * STRIDE * gain
		var ends := starts + STRIDE * gain
		var a := side * _half(starts, thick)
		var b := side * _half(ends, thick)
		_quad([from - a, from + a, to + b, to - b], [starts, starts, ends, ends], [-1.0, 1.0, 1.0, -1.0], 0.0)


func _half(far: float, thick: float) -> float:
	return _values["width"] * thick * lerpf(1.0, 0.45, minf(far / _reach, 1.0))


func _shard(a: Vector2, b: Vector2, c: Vector2, d: Vector2, far: float, tint: float) -> void:
	_quad([a, b, c, d], [far, far, far, far], [0.0, 0.0, 0.0, 0.0], tint)


func _quad(corners: Array, far: Array, across: Array, tint: float) -> void:
	for index: int in [0, 1, 2, 0, 2, 3]:
		_tool.set_uv(Vector2(far[index] / _reach, across[index]))
		_tool.set_uv2(Vector2(tint, _lag))
		var corner: Vector2 = corners[index]
		_tool.add_vertex(Vector3(corner.x, corner.y, 0.0 if tint > 0.0 else 0.004))
