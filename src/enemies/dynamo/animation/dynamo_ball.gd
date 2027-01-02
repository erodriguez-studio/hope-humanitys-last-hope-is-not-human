class_name DynamoBall
extends Node3D
## The thrown ball of electricity: it drifts until it leaves the screen, or fades out against a wall or
## floor. Touching Hope hurts her and spends it.

const FADE := 0.35
const GROW := 1.25

var _velocity: Vector3
var _age := 0.0
## Left of the fade against a wall.
var _fade := FADE
var _orb := DynamoOrb.new()
var _sound := DynamoSound.new()


## Adds a ball to `parent` leaving `from` toward `aim`.
static func throw(parent: Node, from: Vector3, aim: Vector2) -> DynamoBall:
	var ball := DynamoBall.new()
	ball.position = Vector3(from.x, from.y, 0)
	ball._velocity = Vector3(aim.x, aim.y, 0).normalized() * ConfigService.dynamo.orb_speed
	ball.top_level = true
	ball.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	parent.add_child(ball)
	return ball


func _ready() -> void:
	add_child(_orb)
	add_child(_sound)
	_orb.update(GROW, 0.0)


func _physics_process(delta: float) -> void:
	_age += delta
	var values := ConfigService.dynamo
	var next := global_position + _velocity * delta
	if _fade < FADE or EnemyShot.blocked(self, global_position, next + _velocity.normalized() * values.orb_radius):
		_fade -= delta
	else:
		global_position = next
	if _fade <= 0.0 or not ScreenView.shows(self, global_position, values.orb_radius):
		queue_free()
		return
	var left := _fade / FADE
	_orb.update(GROW * left, _age)
	_sound.follow("orb", global_position.x)
	if left > 0.6 and EnemyShot.strikes_hope(self, global_position, global_position, values.orb_radius, values.orb_damage):
		queue_free()
