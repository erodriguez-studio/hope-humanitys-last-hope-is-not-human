class_name DespairShot
extends Node3D
## One of Hope's shots in DESPAIR's fuchsia: drawn as hers are, it flies level and breaks on her or on a
## wall. One that does no damage is only for show.

const Pulse := preload("res://src/player/weapon/effects/pulse.gd")
const Bolt := preload("res://src/player/weapon/effects/bolt/bolt.gd")
const Impact := preload("res://src/player/weapon/effects/impact/impact.gd")

var definition: ShotDefinition
var direction := 1.0
var damage := 0.0


## Adds one to `parent`, leaving `from` toward `toward` (1 right, -1 left).
static func fire(parent: Node3D, from: Vector3, shot: ShotDefinition, toward: float, amount: float) -> DespairShot:
	var node := DespairShot.new()
	node.definition = shot
	node.direction = toward
	node.damage = amount
	node.top_level = true
	parent.add_child(node)
	node.global_position = from
	node.reset_physics_interpolation()
	Bolt.build(node, shot, toward)
	Pulse.burst(parent, from, shot, toward, false)
	return node


func _physics_process(delta: float) -> void:
	var from := global_position
	var to := from + Vector3(direction * definition.speed * delta, 0, 0)
	if damage > 0.0 and EnemyShot.strikes_hope(self, from, to, definition.radius, damage):
		queue_free()
	elif EnemyShot.blocked(self, from, to):
		_break(to)
	elif not ScreenView.shows(self, to, definition.radius * Shot.TRAIL):
		queue_free()
	else:
		global_position = to


## Against a wall, spraying back off it.
func _break(at: Vector3) -> void:
	# Left in the world, so it does not travel with whoever fired.
	Impact.spawn(get_parent().get_parent() as Node3D, at + Vector3.BACK * 0.5, definition, -direction)
	queue_free()
