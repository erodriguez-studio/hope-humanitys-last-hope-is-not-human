class_name ZoneHazard
extends BossHazard
## A rectangle of the arena that warns for `warn` seconds and then burns for `active`: electrified
## floor, a press coming down, roots, a slash.

var area: Rect2
var warn: float
var active: float
var _hint: MeshInstance3D
var _fill: MeshInstance3D


func _init(of: Rect2, warning: float, lasting: float, amount: float, tint: Color, hope: Player) -> void:
	super()
	area = of
	warn = warning
	active = lasting
	damage = amount
	color = tint
	target = hope


func _ready() -> void:
	_dress()


## What it looks like: a mark along its foot and a light that fills it. One with looks of its own
## replaces this, `_warn` and `_burn`.
func _dress() -> void:
	var middle := Vector3(area.get_center().x, area.get_center().y, 0)
	_hint = Shapes.box(self, Vector3(area.size.x, 0.06, 1.2), Vector3.ZERO, CelMaterials.beam(color, 0.2))
	_hint.global_position = Vector3(middle.x, area.position.y + 0.04, 0)
	_fill = Shapes.box(self, Vector3(area.size.x, area.size.y, 0.3), Vector3.ZERO, CelMaterials.beam(color, 0.3))
	_fill.global_position = middle
	_fill.visible = false


func _physics_process(delta: float) -> void:
	_age += delta
	if _age < warn:
		_warn(_age / warn)
		return
	if _age > warn + active + _lingers():
		queue_free()
		return
	_burn(_age - warn)
	# One with no damage only marks where something else will reach.
	if damage > 0.0 and _age <= warn + active:
		strike(area)


## Every frame of the warning, `share` of the way through.
func _warn(share: float) -> void:
	_hint.visible = BossHazard.blink(share)


## Every frame once it burns, `time` seconds into it.
func _burn(_time: float) -> void:
	_hint.visible = true
	_fill.visible = true
	_fill.scale.z = 1.0 + sin(_age * 40.0) * 0.4


## Seconds its looks take to die down once it no longer hurts.
func _lingers() -> float:
	return 0.0
