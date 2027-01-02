class_name BeamWind
extends Node3D
## Air rushing into the cannon's mouth while the Hyperbeam fires: curved streaks from all round but
## ahead, where the beam is.

## Pieces each streak is drawn with, and how much of its way it covers.
const PIECES := 6
const TAIL := 0.3

var _mesh := ImmediateMesh.new()
var _material: StandardMaterial3D
var _streaks: Array[Dictionary] = []
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_material = ChipMaterials.energy(Color.WHITE)
	var instance := MeshInstance3D.new()
	instance.mesh = _mesh
	instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(instance)
	for index in int(ConfigService.chip_values["hyperbeam"]["wind_streaks"]):
		var streak := _new_streak()
		# Spread over their way in, so they do not arrive together.
		streak["age"] = _random.randf() * float(streak["time"])
		_streaks.append(streak)


## `mouth` is where the air goes, `aim` the way the beam leaves; it rushes harder with `power`, 0 to 1.
func blow(mouth: Vector3, aim: float, color: Color, power: float, delta: float) -> void:
	var pale := color.lerp(Color.WHITE, 0.65)
	_mesh.clear_surfaces()
	_mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLES, _material)
	for index in _streaks.size():
		var streak := _streaks[index]
		streak["age"] += delta * lerpf(0.75, 1.35, power)
		if streak["age"] >= streak["time"]:
			streak = _new_streak()
			_streaks[index] = streak
		var head := float(streak["age"]) / float(streak["time"])
		var tail := maxf(head - TAIL, 0.0)
		var alpha := sin(PI * head) * float(streak["glow"]) * lerpf(0.5, 1.4, power)
		var before := _along(streak, mouth, aim, tail)
		for piece in range(1, PIECES + 1):
			var share := float(piece) / PIECES
			var at := _along(streak, mouth, aim, lerpf(tail, head, share))
			_piece(before, at, float(streak["width"]) * lerpf(0.8, 1.3, power), (piece - 1.0) / PIECES, share, Color(pale, alpha))
			before = at
	_mesh.surface_end()


func calm() -> void:
	_mesh.clear_surfaces()


func _new_streak() -> Dictionary:
	return {
		# Measured from the way the beam leaves.
		"angle": _random.randf_range(PI * 0.3, PI * 1.7),
		"reach": _random.randf_range(1.0, 2.5),
		"swirl": _random.randf_range(-0.8, 0.8),
		"age": 0.0,
		"time": _random.randf_range(0.2, 0.42),
		"width": _random.randf_range(0.008, 0.022),
		"glow": _random.randf_range(0.25, 0.65),
	}


## Where a streak is after `share` of its way: it speeds up and winds in as it nears the mouth.
func _along(streak: Dictionary, mouth: Vector3, aim: float, share: float) -> Vector3:
	var away := float(streak["reach"]) * (1.0 - share * share)
	var angle := float(streak["angle"]) + float(streak["swirl"]) * share
	return mouth + Vector3(aim * cos(angle) * away, sin(angle) * away, 0.2)


## A stretch of a streak, thin and faint toward its tail.
func _piece(from: Vector3, to: Vector3, width: float, at_from: float, at_to: float, color: Color) -> void:
	var side := Vector3(to.y - from.y, from.x - to.x, 0).normalized() * width
	var ends := [from - side * at_from, from + side * at_from, to - side * at_to, to + side * at_to]
	var glow := [at_from, at_from, at_to, at_to]
	for corner: int in [0, 1, 2, 2, 1, 3]:
		_mesh.surface_set_color(Color(color, color.a * float(glow[corner])))
		_mesh.surface_add_vertex(ends[corner])
