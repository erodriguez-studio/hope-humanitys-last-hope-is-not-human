class_name BlastHazard
extends BossHazard
## A marked spot of the floor something lands on: lobbed from `from` on an arc `arc` high, or falling
## on it when `from` is straight above. It bursts `delay` seconds later.

signal burst(at: Vector3)

## Time the burst stays before the node is gone.
const AFTERMATH := 1.4
const HEIGHT := 1.3

var from: Vector3
var spot: Vector3
var radius: float
var delay: float
var arc: float
## What flies in place of the ball of light, built by the caller. With `noses`, its +Y leads the way.
var drawing: Node3D
var noses := false
var _burst := false
var _ball := Node3D.new()
var _mark: MeshInstance3D


func _init(start: Vector3, at: Vector3, size: float, after: float, height: float, amount: float, tint: Color,
		hope: Player) -> void:
	super()
	from = start
	spot = at
	radius = size
	delay = after
	arc = height
	damage = amount
	color = tint
	target = hope


func _ready() -> void:
	add_child(_ball)
	if drawing != null:
		_ball.add_child(drawing)
	else:
		Shapes.sphere(_ball, 0.2, Vector3.ZERO, CelMaterials.glow(color, 1.8))
		Shapes.sphere(_ball, 0.32, Vector3.ZERO, CelMaterials.beam(color, 0.2))
	_ball.global_position = from
	_mark = Shapes.sphere(self, radius, Vector3.ZERO, CelMaterials.beam(color, 0.2))
	_mark.global_position = spot
	_mark.scale = Vector3(1.0, 0.08, 0.6)


func _physics_process(delta: float) -> void:
	_age += delta
	if _burst:
		if _age > AFTERMATH:
			queue_free()
		return
	var share := minf(_age / delay, 1.0)
	var fall := share * share if arc <= 0.0 else share
	var at := from.lerp(spot, fall) + Vector3(0, arc * 4.0 * share * (1.0 - share), 0)
	var way := at - _ball.global_position
	if noses and way.length() > 0.01:
		_ball.rotation.z = Vector2(way.x, way.y).angle() - PI / 2.0
	_ball.global_position = at
	_mark.visible = BossHazard.blink(share)
	if share < 1.0:
		return
	_burst = true
	_age = 0.0
	_ball.queue_free()
	_mark.queue_free()
	var effect := DeathEffect.new()
	add_child(effect)
	effect.global_position = spot
	effect.explode(Vector3(0, 0.3, 0), radius, CelMaterials.glow(color, 1.0))
	effect.boom()
	strike(Rect2(spot.x - radius, spot.y - 1.0, radius * 2.0, 1.0 + HEIGHT))
	burst.emit(spot)
