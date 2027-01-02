class_name Lightning
extends MeshInstance3D
## Threads of lightning that jump to a new shape many times a second, flat toward the camera. Points are
## in world coordinates. Whoever owns it draws them again each time `due` says so.

const SHADER := preload("lightning.gdshader")
const RATE := 20.0
## Length of the straight pieces of a thread.
const PIECE := 0.1
const MOST_HALVINGS := 6

var _wait := 0.0
var _vertices := PackedVector3Array()
var _across := PackedVector2Array()
var _strengths := PackedColorArray()
var _shapes := ArrayMesh.new()
var _material := ShaderMaterial.new()


func _init(color: Color, energy: float = 1.0) -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_material.shader = SHADER
	_material.set_shader_parameter("color", color)
	_material.set_shader_parameter("energy", energy)
	mesh = _shapes


func set_energy(energy: float) -> void:
	_material.set_shader_parameter("energy", energy)


## Whether it is time for a new shape.
func due(delta: float) -> bool:
	_wait -= delta
	if _wait > 0.0:
		return false
	_wait = randf_range(0.7, 1.3) / RATE
	return true


## A thread between two points, straying up to `stray` to each side, with `forks` that die in the air.
func thread(from: Vector3, to: Vector3, width: float, stray: float, forks: int = 0, strength: float = 1.0) -> void:
	var path := _path(from, to, stray)
	_ribbon(path, width, strength, 1.0)
	for fork in forks:
		var index := randi_range(1, maxi(1, path.size() * 2 / 3))
		var root := path[index]
		var way := (to - from).rotated(Vector3.BACK, randf_range(0.35, 0.9) * (1.0 if randf() < 0.5 else -1.0))
		_ribbon(_path(root, root + way * randf_range(0.15, 0.4), stray * 0.6), width * 0.6, strength * 0.8, 0.1)


## Shows the threads added since the last time; with none, it goes out.
func flash() -> void:
	_shapes.clear_surfaces()
	if not _vertices.is_empty():
		var arrays := []
		arrays.resize(Mesh.ARRAY_MAX)
		arrays[Mesh.ARRAY_VERTEX] = _vertices
		arrays[Mesh.ARRAY_TEX_UV] = _across
		arrays[Mesh.ARRAY_COLOR] = _strengths
		_shapes.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
		_shapes.surface_set_material(0, _material)
	_vertices.clear()
	_across.clear()
	_strengths.clear()


## Out at once.
func douse() -> void:
	if _shapes.get_surface_count() > 0:
		_shapes.clear_surfaces()
	_wait = 0.0


## Halves the way again and again, each new point straying less.
func _path(from: Vector3, to: Vector3, stray: float) -> PackedVector3Array:
	var path := PackedVector3Array([from, to])
	var halvings := clampi(ceili(log(from.distance_to(to) / PIECE) / log(2.0)), 1, MOST_HALVINGS)
	var off := stray
	for halving in halvings:
		var finer := PackedVector3Array()
		for index in path.size() - 1:
			finer.append(path[index])
			var along := path[index + 1] - path[index]
			finer.append(path[index] + along * 0.5
				+ Vector3(-along.y, along.x, 0).normalized() * randf_range(-off, off))
		finer.append(path[-1])
		path = finer
		off *= 0.56
	return path


## `tail` is how much of its width and strength is left at its end.
func _ribbon(path: PackedVector3Array, width: float, strength: float, tail: float) -> void:
	var left := Vector3.ZERO
	var light := 0.0
	for index in path.size():
		var along := path[mini(index + 1, path.size() - 1)] - path[maxi(index - 1, 0)]
		var fade := lerpf(1.0, tail, float(index) / (path.size() - 1))
		var side := Vector3(-along.y, along.x, 0).normalized() * width * fade
		if index > 0:
			var from := path[index - 1]
			var to := path[index]
			for corner: Vector3 in [from - left, to - side, to + side, from - left, to + side, from + left]:
				_vertices.append(corner)
			for across: float in [-1.0, -1.0, 1.0, -1.0, 1.0, 1.0]:
				_across.append(Vector2(across, 0))
			for far: bool in [false, true, true, false, true, false]:
				_strengths.append(Color(1, 1, 1, strength * fade if far else light))
		left = side
		light = strength * fade
