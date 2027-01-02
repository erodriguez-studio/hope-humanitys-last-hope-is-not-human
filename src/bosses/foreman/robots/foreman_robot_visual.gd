class_name ForemanRobotVisual
extends EnemyVisual
## One of FOREMAN's small robots running, the same it drops in the model viewer.

## Height of its body's middle over the floor at this size, and how much larger than the model's it is.
const SIZE := 1.4
const RIDE := 0.48 * SIZE

var scrap: EnemyPalette
var durability := 1.0
var _body := Node3D.new()


func _ready() -> void:
	definition = EnemyDefinition.new()
	definition.health = durability
	definition.hurt_time = 0.1
	definition.death_time = 0.2
	definition.smoke_time = 0.9
	definition.detection_range = 0.0
	add_child(_body)
	var b := MeshBuilder.new()
	ForemanDrone.shape(b, scrap)
	b.build(_body)
	_body.scale = Vector3.ONE * SIZE
	_pose(0.0)


func _pose(_delta: float) -> void:
	# Its nose the way it runs, hopping as its legs pump.
	_body.rotation = Vector3(0.18, facing * 1.25, 0)
	_body.position = Vector3(0, RIDE + absf(sin(time * 24.0)) * 0.08, 0)


func _start_death() -> void:
	_body.visible = false
	effect.explode(Vector3(0, 0.45, 0), 0.9, scrap.accent)
	effect.boom()


func _end_death() -> void:
	_body.visible = true
