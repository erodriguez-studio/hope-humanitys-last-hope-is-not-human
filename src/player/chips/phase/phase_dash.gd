class_name PhaseDash
extends Node3D
## The Phase chip while Hope dashes: what she runs through is hurt, once a dash, with faint lightning on
## its upper chest. One just hurt is immune to the next dash for a moment.

## Seconds the arcs of a contact crackle.
const ARC_TIME := 0.22
const ARCS := 4
## How far the bolts reach, as a share of the way to the enemy's outline.
const REACH := 0.8
## Height of the upper chest above the enemy's middle, as a share of half its height.
const CHEST := 0.45
const WIDTH := 0.015
const OPACITY := 0.55

var _struck: Array[int] = []
## Seconds each enemy is still immune, by instance id.
var _immune: Dictionary[int, float] = {}
var _bursts: Array[Dictionary] = []
var _random := RandomNumberGenerator.new()


func _ready() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	global_transform = Transform3D.IDENTITY


## A new dash can hurt again what the last one did.
func begin() -> void:
	_struck.clear()


func update(dashing: bool, body: Node3D, delta: float) -> void:
	_crackle(delta)
	for id: int in _immune.keys():
		_immune[id] -= delta
		if _immune[id] <= 0.0:
			_immune.erase(id)
	if not dashing or not ChipLoadout.has("phase"):
		return
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.9, 1.7, 1.0)
	var chest := body.global_position + Vector3(0, 0.85, 0)
	for enemy in EnemyQuery.overlapping(self, shape, chest):
		var id := enemy.get_instance_id()
		if id in _struck or _immune.has(id):
			continue
		_struck.append(id)
		_immune[id] = ConfigService.chip_values["phase"]["immunity"]
		_spark(enemy)
		enemy.take_damage(ConfigService.chip_values["phase"]["contact_damage"])


func _spark(enemy: Enemy) -> void:
	var mesh := MeshInstance3D.new()
	mesh.mesh = ImmediateMesh.new()
	mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	add_child(mesh)
	mesh.position = _chest(enemy)
	var burst := {"mesh": mesh, "left": ARC_TIME, "enemy": weakref(enemy), "half": enemy.body_size() / 2.0}
	_bursts.append(burst)
	_jag(mesh.mesh as ImmediateMesh, burst["half"])


func _chest(enemy: Enemy) -> Vector3:
	return enemy.body_center() + Vector3(0, enemy.body_size().y / 2.0 * CHEST, 0)


func _crackle(delta: float) -> void:
	for burst in _bursts:
		burst["left"] -= delta
		var mesh := burst["mesh"] as MeshInstance3D
		if burst["left"] <= 0.0:
			mesh.queue_free()
			continue
		# It stays on the enemy as that one moves.
		var enemy := (burst["enemy"] as WeakRef).get_ref() as Enemy
		if enemy != null:
			mesh.position = _chest(enemy)
		_jag(mesh.mesh as ImmediateMesh, burst["half"])
	_bursts = _bursts.filter(func(burst: Dictionary) -> bool: return burst["left"] > 0.0)


## New jagged bolts running out from one point.
func _jag(mesh: ImmediateMesh, half: Vector2) -> void:
	var material := ChipMaterials.energy(Color(1, 1, 1, OPACITY))
	# Over the model, however deep it is.
	material.no_depth_test = true
	var color := ChipLoadout.color("phase")
	mesh.clear_surfaces()
	var turn := _random.randf() * TAU
	for arc in ARCS:
		var angle := turn + TAU * arc / ARCS + _random.randf_range(-0.4, 0.4)
		var end := Vector2.from_angle(angle) * half * REACH
		var side := end.orthogonal().normalized()
		var points := PackedVector2Array([Vector2.ZERO])
		for step in range(1, 5):
			points.append(end * (step / 4.0) + side * _random.randf_range(-0.07, 0.07))
		_bolt(mesh, material, points, color)


## A strip through `points`, thinning from white at the first to `color` at the last.
func _bolt(mesh: ImmediateMesh, material: Material, points: PackedVector2Array, color: Color) -> void:
	mesh.surface_begin(Mesh.PRIMITIVE_TRIANGLE_STRIP, material)
	var last := points.size() - 1
	for i in points.size():
		var t := float(i) / last
		var along := points[mini(i + 1, last)] - points[maxi(i - 1, 0)]
		var edge := along.orthogonal().normalized() * WIDTH * (1.0 - t * 0.8)
		for side: float in [-1.0, 1.0]:
			mesh.surface_set_color(Color.WHITE.lerp(color, t))
			mesh.surface_add_vertex(Vector3(points[i].x + edge.x * side, points[i].y + edge.y * side, 0))
	mesh.surface_end()
