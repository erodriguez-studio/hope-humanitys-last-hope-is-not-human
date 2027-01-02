class_name BeamHazard
extends BossHazard
## A line of light from `from`: aimed at `start` while it warns, then burning as its far end sweeps to
## `finish`.

var from: Vector3
var start: Vector3
var finish: Vector3
var warn: float
var active: float
var width: float
## Only what is under this height burns: set, a high sweep can be jumped at its foot.
var burns_below := INF
var _tube := MeshInstance3D.new()
## The burning foot of a beam that only burns low, and the glow where it meets the floor.
var _hot: MeshInstance3D
var _spark: MeshInstance3D


func _init(origin: Vector3, a: Vector3, b: Vector3, warning: float, lasting: float, thick: float,
		amount: float, tint: Color, hope: Player) -> void:
	super()
	from = origin
	start = a
	finish = b
	warn = warning
	active = lasting
	width = thick
	damage = amount
	color = tint
	target = hope


func _ready() -> void:
	_build()
	_warn(0.0)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age < warn:
		_warn(_age / warn)
		return
	if _age > warn + active:
		_fade(delta)
		return
	var end := foot()
	var bites := from
	if from.y > burns_below:
		bites = end.lerp(from, clampf((burns_below - end.y) / maxf(from.y - end.y, 0.01), 0.0, 1.0))
	_burn(bites, end)
	var closest := Geometry3D.get_closest_points_between_segments(bites, end,
		target.global_position + Vector3(0, 0.3, 0), target.global_position + Vector3(0, target.body_height() - 0.2, 0))
	if closest[0].distance_to(closest[1]) < 0.25 + width:
		target.hurt(damage, from.x)


## Where its far end is now.
func foot() -> Vector3:
	return start.lerp(finish, clampf((_age - warn) / active, 0.0, 1.0))


## Its looks, which a boss with a beam of its own replaces.
func _build() -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = 1.0
	_tube.mesh = mesh
	_tube.material_override = CelMaterials.beam(color, 0.3)
	add_child(_tube)
	if is_finite(burns_below):
		_hot = MeshInstance3D.new()
		_hot.mesh = mesh
		_hot.material_override = CelMaterials.beam(color.lerp(Color.WHITE, 0.5), 0.6)
		_hot.visible = false
		add_child(_hot)
		_spark = Shapes.sphere(self, width * 3.0, Vector3.ZERO, CelMaterials.glow(color.lerp(Color.WHITE, 0.4), 2.4))
		_spark.visible = false


## The line that warns of it, `share` of the way to burning.
func _warn(share: float) -> void:
	_place(start, width * 0.2)
	_tube.visible = BossHazard.blink(share)


## Burning down to `end`; it only hurts from `bites` on.
func _burn(bites: Vector3, end: Vector3) -> void:
	_tube.visible = true
	_place(end, width)
	if _hot != null:
		_place(end, width * 0.45)
		_span(_hot, bites, end, width * 1.4)
		_hot.visible = true
		_spark.visible = true
		_spark.global_position = end


## Every frame once it no longer burns, until it is gone.
func _fade(_delta: float) -> void:
	queue_free()


func _place(end: Vector3, radius: float) -> void:
	_span(_tube, from, end, radius)


func _span(tube: MeshInstance3D, a: Vector3, b: Vector3, radius: float) -> void:
	var along := b - a
	var basis := Basis(Quaternion(Vector3.UP, along.normalized())) * Basis.from_scale(Vector3(radius, along.length(), radius))
	tube.global_transform = Transform3D(basis, a + along / 2.0)
