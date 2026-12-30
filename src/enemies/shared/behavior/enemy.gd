class_name Enemy
extends Node3D
## An enemy placed in a stage: health, the body Hope's shots hit, contact damage and death. Each kind
## extends it with how it moves and attacks, driving its `EnemyVisual`.

const HITBOX_LAYER := 1 << 3

var visual: EnemyVisual
var target: Player
var health: float
var _body := StaticBody3D.new()
var _cooldown := 0.0
var _signs: DamageSigns


func _ready() -> void:
	visual = _create_visual()
	visual.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	add_child(visual)
	health = visual.definition.health
	visual.struck.connect(_on_struck)
	# On its own layer: shots hit it and Hope walks through it.
	_body.collision_layer = HITBOX_LAYER
	_body.collision_mask = 0
	_body.set_meta(&"enemy", self)
	var collision := CollisionShape3D.new()
	var shape := BoxShape3D.new()
	shape.size = _hitbox_size()
	collision.shape = shape
	collision.position = _hitbox_center()
	_body.add_child(collision)
	add_child(_body)
	_signs = DamageSigns.new(_hitbox_size())
	add_child(_signs)


func _physics_process(delta: float) -> void:
	visual.advance(delta)
	_follow_damage()
	if health <= 0.0:
		if not _remains() and visual.time > visual.definition.death_time + visual.definition.smoke_time:
			queue_free()
		return
	_cooldown -= delta
	if visual.state != EnemyVisual.State.HURT:
		_think(delta)
	if _contact_damage() > 0.0 and _touches(global_position + _hitbox_center(), _hitbox_size()):
		target.hurt(_contact_damage(), global_position.x)


func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health -= amount
	if health <= 0.0:
		_body.collision_layer = 0
		_signs.report(0.0)
		_die()
		visual.play(EnemyVisual.State.DEATH)
	else:
		visual.play(EnemyVisual.State.HURT)
		_signs.report(health / visual.definition.health)
		_follow_damage()


func _follow_damage() -> void:
	var center := visual.global_position + _hitbox_center()
	if visual is WatcherVisual:
		center = (visual as WatcherVisual).body.global_position
	_signs.follow(center)


## From this enemy's origin to Hope's chest.
func _to_target() -> Vector3:
	return target.global_position + Vector3(0, 0.95, 0) - global_position


func _detects() -> bool:
	return _to_target().length() <= visual.definition.detection_range and _on_screen()


func _on_screen() -> bool:
	return ScreenView.shows(self, global_position + _hitbox_center(), _hitbox_size().x / 2.0)


func _set_state(state: EnemyVisual.State) -> void:
	if visual.state != state:
		visual.play(state)


func _touches(center: Vector3, size: Vector3) -> bool:
	var hope := target.global_position + Vector3(0, 0.85, 0)
	return absf(hope.x - center.x) < size.x / 2.0 + 0.3 and absf(hope.y - center.y) < size.y / 2.0 + 0.8


func _create_visual() -> EnemyVisual:
	return null


func _hitbox_size() -> Vector3:
	return Vector3.ONE


func _hitbox_center() -> Vector3:
	return Vector3.ZERO


func _contact_damage() -> float:
	return visual.definition.contact_damage


## True for one that is never removed once destroyed.
func _remains() -> bool:
	return false


func _think(_delta: float) -> void:
	pass


func _on_struck() -> void:
	pass


func _die() -> void:
	pass
