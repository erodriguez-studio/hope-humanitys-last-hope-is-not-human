class_name ChorusFinalClock
extends BossHazard
## The beam of its chest cannon going round the room like the hand of a clock: a thin line straight up
## while it warns, then once round. Only its end burns, where it
## meets floor, wall or roof, so it is jumped.

## In front of the play plane, so the body it comes out of never hides it.
const FRONT := Vector3(0, 0, 0.5)

var center: Vector3
## The arena in world X and Y.
var room: Rect2
## Which way it turns: -1 or 1.
var side: float
var warn: float
## Seconds of one turn.
var turn: float
var width: float
## Length of the end that burns.
var bite: float
var _tube: MeshInstance3D
var _hot: MeshInstance3D
var _spark: MeshInstance3D


func _init(of: Vector3, walls: Rect2, way: float, warning: float, per_turn: float, thick: float,
		burning: float, amount: float, tint: Color, hope: Player) -> void:
	super()
	center = of
	room = walls
	side = way
	warn = warning
	turn = per_turn
	width = thick
	bite = burning
	damage = amount
	color = tint
	target = hope


func _ready() -> void:
	_tube = ChorusFinalShapes.tube(self, color, 0.3)
	_hot = ChorusFinalShapes.tube(self, color.lerp(Color.WHITE, 0.5), 0.6)
	_spark = Shapes.sphere(self, width * 2.2, Vector3.ZERO, CelMaterials.glow(color.lerp(Color.WHITE, 0.4), 2.4))
	_draw(PI / 2.0, false)


func _physics_process(delta: float) -> void:
	_age += delta
	if _age < warn:
		_draw(PI / 2.0, false)
		_tube.visible = BossHazard.blink(_age / warn)
		return
	var share := (_age - warn) / turn
	if share >= 1.0:
		queue_free()
		return
	_draw(PI / 2.0 + side * TAU * share, true)


## Where a line from `from` along `way` meets the room's floor, walls or roof.
static func edge(from: Vector3, way: Vector3, walls: Rect2) -> Vector3:
	var far := INF
	if absf(way.x) > 0.001:
		far = minf(far, ((walls.end.x if way.x > 0.0 else walls.position.x) - from.x) / way.x)
	if absf(way.y) > 0.001:
		far = minf(far, ((walls.end.y if way.y > 0.0 else walls.position.y) - from.y) / way.y)
	return from + way * maxf(far, 0.0)


func _draw(angle: float, burning: bool) -> void:
	var way := Vector3(cos(angle), sin(angle), 0)
	var end := edge(center, way, room)
	ChorusFinalShapes.lay(_tube, center + FRONT, end + FRONT, width if burning else width * 0.15)
	_tube.visible = true
	_hot.visible = burning
	_spark.visible = burning
	if not burning:
		return
	var root := end - way * minf(bite, center.distance_to(end))
	ChorusFinalShapes.lay(_hot, root + FRONT, end + FRONT, width * 1.6)
	_spark.position = end + FRONT
	var feet := target.global_position
	var closest := Geometry3D.get_closest_points_between_segments(root, end,
		feet + Vector3(0, 0.3, 0), feet + Vector3(0, target.body_height() - 0.2, 0))
	if closest[0].distance_to(closest[1]) < 0.25 + width:
		target.hurt(damage, center.x)
