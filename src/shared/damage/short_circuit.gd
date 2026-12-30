class_name ShortCircuit
extends Node3D
## One ribbon mesh per discharge. The shader carries the light along each branch
## and bends its return stroke without detaching either end from the casing.

var reach := Vector2(0.3, 0.3)
var _arcs := 0
var _interval := 1.0
var _wait := 0.0
var _left := 0.0
var _duration: float
var _width: float
var _material := ShaderMaterial.new()
var _flash: MeshInstance3D
var _rng := RandomNumberGenerator.new()


func _ready() -> void:
	var values := preload("settings.gd").read()
	_duration = values["arc_duration"]
	_width = values["arc_width"]
	_material.shader = preload("arc.gdshader")
	_material.set_shader_parameter("tint", Color.html(values["arc_color"]))
	_material.set_shader_parameter("opacity", values["arc_opacity"])
	_material.render_priority = 1
	set_process(false)


## Preserve the stage's arc count and average discharge interval.
func configure(arcs: int, interval: float) -> void:
	_arcs = arcs
	_interval = interval
	_wait = 0.0
	set_process(arcs > 0)
	if arcs <= 0:
		_clear()


func _process(delta: float) -> void:
	if _flash != null:
		_left -= delta
		if _left <= 0.0:
			_clear()
		else:
			_material.set_shader_parameter("phase", 1.0 - _left / _duration)
	_wait -= delta
	if _wait > 0.0:
		return
	_wait = _interval * _rng.randf_range(0.5, 1.5)
	_clear()
	_left = _duration
	_material.set_shader_parameter("phase", 0.0)
	var mesh := ImmediateMesh.new()
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _material)
	var start := _rng.randf() * TAU
	for index in _arcs:
		_arc(mesh, start + TAU * index / _arcs)
	mesh.surface_end()
	_flash = MeshInstance3D.new()
	_flash.mesh = mesh
	_flash.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(_flash)


func _arc(mesh: ImmediateMesh, angle: float) -> void:
	# Distribute the contacts around the body, leaving the central eye readable.
	var span := _rng.randf_range(1.2, 2.0)
	var points := PackedVector2Array()
	var bends := PackedVector2Array()
	for index in 8:
		var t := index / 7.0
		var normal := Vector2.from_angle(angle + t * span)
		var offset := 0.0 if index == 0 or index == 7 else _rng.randf_range(-0.22, 0.28)
		points.append(normal * reach * (0.82 + offset))
		bends.append(normal * reach * -offset * 1.3)
	_ribbon(mesh, points, bends, 1.0)
	# A short, tapered fork shares its root and motion with the main stroke.
	var joint := _rng.randi_range(2, 5)
	var root := points[joint]
	var tip := root + root.normalized().rotated(_rng.randf_range(-0.8, 0.8)) * reach.length() * 0.32
	var elbow := root.lerp(tip, 0.48) + (tip - root).orthogonal() * 0.24
	_ribbon(mesh, PackedVector2Array([root, elbow, tip]),
		PackedVector2Array([bends[joint], (tip - root).orthogonal() * -0.3, Vector2.ZERO]), 0.56)


func _ribbon(mesh: ImmediateMesh, points: PackedVector2Array, bends: PackedVector2Array, strength: float) -> void:
	# Share edge positions at corners. UV.y is signed distance from the core.
	var previous := Vector2.ZERO
	for i in points.size():
		var tangent := points[mini(i + 1, points.size() - 1)] - points[maxi(i - 1, 0)]
		var t := float(i) / (points.size() - 1)
		var taper := lerpf(1.0, 0.38, t) if strength < 1.0 else 0.75 + 0.25 * sin(t * PI)
		var edge := tangent.normalized().orthogonal() * _width * 4.0 * taper * strength
		if i > 0:
			for corner in [0, 1, 2, 2, 1, 3]:
				var last: bool = corner < 2
				var index := i - 1 if last else i
				var side := -1.0 if corner % 2 == 0 else 1.0
				var point := points[index] + (previous if last else edge) * side
				mesh.surface_set_color(Color(1, 1, 1, strength))
				mesh.surface_set_uv(Vector2(float(index) / (points.size() - 1), side))
				mesh.surface_set_uv2(bends[index])
				mesh.surface_add_vertex(Vector3(point.x, point.y, 0))
		previous = edge


func _clear() -> void:
	if _flash != null:
		_flash.queue_free()
		_flash = null
