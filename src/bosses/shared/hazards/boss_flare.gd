class_name BossFlare
extends BossHazard
## A pulsing light where an attack is about to come from. It hurts nothing.

var at: Vector3
var size: float
var time: float


func _init(point: Vector3, radius: float, lasting: float, tint: Color) -> void:
	super()
	at = point
	size = radius
	time = lasting
	color = tint


func _ready() -> void:
	Shapes.sphere(self, size, Vector3.ZERO, CelMaterials.beam(color, 0.35))
	Shapes.sphere(self, size * 0.4, Vector3.ZERO, CelMaterials.glow(color.lerp(Color.WHITE, 0.5), 2.6))
	global_position = at


func _physics_process(delta: float) -> void:
	_age += delta
	visible = BossHazard.blink(_age / time)
	scale = Vector3.ONE * lerpf(0.6, 1.15, _age / time)
	if _age >= time:
		queue_free()
