class_name DynamoVisual
extends EnemyVisual
## The Dynamo: a floating sphere that throws a slow ball of electricity to close off the stage.
## Faces +Z.

## Into DEATH, when it has dropped and blows apart.
const BLAST_AT := 0.6

## Holds the sphere, at the height it hovers.
var body: Node3D
var parts: DynamoModel.Parts
var orb: DynamoOrb
## Lightning around the core; not a part, so it goes out instead of falling.
var arcs: DynamoArcs
var _wreck: EnemyWreck
var _sound := DynamoSound.new()
var _heard := State.IDLE


func _ready() -> void:
	definition = ConfigService.dynamo
	palette = EnemyPalette.new("dynamo")
	body = Node3D.new()
	add_child(body)
	parts = DynamoModel.build(body, palette)
	orb = DynamoOrb.new()
	add_child(orb)
	arcs = DynamoArcs.new()
	add_child(arcs)
	add_child(_sound)
	_pose(0.0)


func strike_times() -> PackedFloat32Array:
	return PackedFloat32Array([ConfigService.dynamo.charge_windup])


func attack_time() -> float:
	return ConfigService.dynamo.charge_windup + ConfigService.dynamo.attack_recover


## The ball leaves the sphere and goes its own way.
func _strike() -> void:
	_sound.stop("charge")
	_sound.play("throw")
	DynamoBall.throw(get_parent(), orb.global_position, aim)


func _start_death() -> void:
	_sound.stop("hum")
	_sound.stop("charge")
	_sound.play("death")


func _end_death() -> void:
	arcs.visible = true
	if _wreck != null:
		_wreck.restore()
		_wreck = null


func _pose(_delta: float) -> void:
	_listen()
	if state == State.DEATH:
		orb.update(0.0, time)
		arcs.visible = time < BLAST_AT
		arcs.position = body.position
		arcs.crackle(1.0, time)
		if time >= BLAST_AT and _wreck == null:
			_wreck = EnemyWreck.new(self, body, true)
			effect.explode(body.position, 1.3, palette.armor)
			effect.boom()
	if _wreck == null:
		DynamoAnimator.pose(self)
	else:
		_wreck.pose(time - BLAST_AT, definition.death_time + definition.smoke_time - BLAST_AT)
		palette.set_alert(0.0)
		palette.set_power(0.0)


## The hum while it floats and the charge before a throw.
func _listen() -> void:
	if state != _heard:
		if state == State.ATTACK:
			_sound.play("charge")
		elif _heard == State.ATTACK:
			_sound.stop("charge")
		_heard = state
	if state != State.DEATH and is_inside_tree():
		_sound.follow("hum", global_position.x)
