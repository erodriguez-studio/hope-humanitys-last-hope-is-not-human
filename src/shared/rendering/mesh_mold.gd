extends MeshBuilder
## Builds a model the first time and keeps its meshes in `_kept`; from then on the same model, built by the
## same calls, takes them from there with its own materials, at almost no cost. For models that appear in
## the middle of a fight.

var _kept: Array[Mesh]
var _casting: bool
var _next := 0


## `kept` is empty the first time, and the same array every time.
func _init(kept: Array[Mesh]) -> void:
	_kept = kept
	_casting = kept.is_empty()


func loft(material: Material, sections: Array, sides: int = 8, at := Transform3D.IDENTITY, smooth := false) -> void:
	if _casting:
		super(material, sections, sides, at, smooth)
	else:
		_surfaces[material] = true


func shell(material: Material, inner: float, outer: float, yaw: Vector2, lat: Vector2, at := Transform3D.IDENTITY,
		yaw_steps: int = 4, lat_steps: int = 3) -> void:
	if _casting:
		super(material, inner, outer, yaw, lat, at, yaw_steps, lat_steps)
	else:
		_surfaces[material] = true


func bowl(material: Material, radius: float, depth: float, at: Transform3D, sides: int = 20, steps: int = 4, thick: float = 0.04) -> void:
	if _casting:
		super(material, radius, depth, at, sides, steps, thick)
	else:
		_surfaces[material] = true


func plate(material: Material, points: PackedVector2Array, depth: float, at: Transform3D, bevel: float = 0.006, peak: float = 0.0) -> void:
	if _casting:
		super(material, points, depth, at, bevel, peak)
	else:
		_surfaces[material] = true


func build(parent: Node3D) -> MeshInstance3D:
	if _casting:
		var made := super(parent)
		_kept.append(made.mesh)
		return made
	var instance := MeshInstance3D.new()
	instance.mesh = _kept[_next]
	_next += 1
	# In the order they were first used, which is the one of the surfaces.
	for index in _surfaces.size():
		instance.set_surface_override_material(index, _surfaces.keys()[index])
	_surfaces.clear()
	parent.add_child(instance)
	return instance
