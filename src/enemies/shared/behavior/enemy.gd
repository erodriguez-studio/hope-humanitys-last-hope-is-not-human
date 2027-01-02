class_name Enemy
extends Node3D
## An enemy placed in a stage: health, the body Hope's shots hit, contact damage and death. Each kind
## extends it with how it moves and attacks, driving its `EnemyVisual`.

const HITBOX_LAYER := 1 << 3

var visual: EnemyVisual
var target: Player
var health: float
## The lab's practice target: it neither acts nor harms.
var passive := false
var _body := StaticBody3D.new()
var _collision := CollisionShape3D.new()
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
	_collision.shape = BoxShape3D.new()
	_body.add_child(_collision)
	_fit_hitbox()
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
	if not passive and visual.state != EnemyVisual.State.HURT:
		_think(delta)
	if not passive and _contact_damage() > 0.0 and _touches(global_position + _hitbox_center(), _hitbox_size()):
		if target.hurt(_contact_damage(), global_position.x):
			_touched()


func take_damage(amount: float) -> void:
	if health <= 0.0:
		return
	health -= amount
	visual.blink()
	if health <= 0.0:
		_body.collision_layer = 0
		_signs.report(0.0)
		_die()
		visual.play(EnemyVisual.State.DEATH)
	else:
		if _flinches():
			visual.play(EnemyVisual.State.HURT)
		_signs.report(health / visual.definition.health)
		_follow_damage()


## The middle of the body Hope's attacks hit.
func aim_point() -> Vector3:
	return global_position + _hitbox_center()


## True for one whose armor turns away a shot of this charge level.
func deflects(_level: int) -> bool:
	return false


## False for one that shots fly through as if it were not there.
func stops_shots() -> bool:
	return true


## Shows a shot bouncing off.
func ricochet() -> void:
	pass


## The middle of the body as drawn, and its width and height, for effects that wrap it.
func body_center() -> Vector3:
	if visual is WatcherVisual:
		return (visual as WatcherVisual).body.global_position
	return visual.global_position + _hitbox_center()


func body_size() -> Vector2:
	return Vector2(_hitbox_size().x, _hitbox_size().y)


func _follow_damage() -> void:
	_signs.follow(body_center())


## From this enemy's origin to Hope's waist: for distances and to tell which side she is on. Attacks
## aim with `_hope_chest`.
func _to_target() -> Vector3:
	return target.global_position + Vector3(0, 0.95, 0) - global_position


## Where every aimed attack goes: Hope's upper chest.
func _hope_chest() -> Vector3:
	return target.global_position + Vector3(0, ConfigService.enemy_aim_height, 0)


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


## Whether there is floor `reach` to `side` and nothing solid before it.
func _can_walk(side: float, reach: float) -> bool:
	var space := get_world_3d().direct_space_state
	var waist := global_position + Vector3(0, 0.6, 0)
	var ahead := waist + Vector3(side * reach, 0, 0)
	var wall := PhysicsRayQueryParameters3D.create(waist, ahead, 1, [target.get_rid()])
	var floor_ray := PhysicsRayQueryParameters3D.create(ahead, ahead + Vector3.DOWN * 1.1, 1, [target.get_rid()])
	return space.intersect_ray(wall).is_empty() and not space.intersect_ray(floor_ray).is_empty()


## The angle to Hope's upper chest from `height` above the floor and `ahead` of its middle, no steeper than
## `limit` degrees.
func _aim_at_target(height: float, ahead: float, limit: float) -> void:
	var to := _hope_chest() - global_position
	if to.x != 0.0:
		visual.facing = signf(to.x)
	var reach := maxf(absf(to.x) - ahead, 0.4)
	var angle := clampf(atan2(to.y - height, reach), -deg_to_rad(limit), deg_to_rad(limit))
	visual.aim = Vector2(cos(angle) * visual.facing, sin(angle))


## Applies `_hitbox_size` and `_hitbox_center` again, for one that changes shape.
func _fit_hitbox() -> void:
	(_collision.shape as BoxShape3D).size = _hitbox_size()
	_collision.position = _hitbox_center()


## False for one that carries on with what it was doing when hit.
func _flinches() -> bool:
	return true


func _create_visual() -> EnemyVisual:
	return null


func _hitbox_size() -> Vector3:
	return Vector3.ONE


func _hitbox_center() -> Vector3:
	return Vector3.ZERO


func _contact_damage() -> float:
	return visual.definition.contact_damage


## Hope was hurt by running into it.
func _touched() -> void:
	pass


## True for one that is never removed once destroyed.
func _remains() -> bool:
	return false


func _think(_delta: float) -> void:
	pass


func _on_struck() -> void:
	pass


func _die() -> void:
	pass
