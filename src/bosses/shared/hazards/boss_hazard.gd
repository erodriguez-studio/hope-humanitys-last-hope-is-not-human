class_name BossHazard
extends Node3D
## Something a boss leaves in the arena: it warns, hurts and goes. Placed in world coordinates.

## Half of Hope's width.
const HOPE_HALF := 0.3

var target: Player
var damage: float
var color: Color
var _age := 0.0


func _init() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Hurts Hope if she overlaps `area`, given in world X and Y.
func strike(area: Rect2) -> void:
	var feet := target.global_position
	if area.intersects(Rect2(feet.x - HOPE_HALF, feet.y, HOPE_HALF * 2.0, target.body_height())):
		target.hurt(damage, area.get_center().x)


## A blinking warning: faster as `share` nears 1.
static func blink(share: float) -> bool:
	return fposmod(share * share * 7.0, 1.0) < 0.65
