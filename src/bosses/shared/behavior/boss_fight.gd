class_name BossFight
extends Boss
## The rhythm of a boss's fight: it moves, waits its cooldown, picks an attack (never the same one
## three times), goes to where it throws it from and drives it.
## Hazards it leaves in the arena go with it.

## Box shots hit of a boss that does not say.
const BODY := Vector3(1.6, 3.0, 1.0)
## A blow from the ground: how far over the floor Hope's feet can be and still take it.
const GROUNDED := 0.3
## How far past the front of its box a rush already meets Hope.
const RUSH_REACH := 0.45
const RICOCHET := preload("res://src/enemies/warden/audio/ricochet.wav")

var _attacking := false
var _last := -1
var _repeats := 0
var _rushing := false
var _hazards: Array[Node] = []
## Times the attack under way has struck.
var _struck := 0
## On its way somewhere, and the attack it plays on arrival; -1 plays none.
var _travelling := false
var _travel := 0.0
var _travel_from := Vector3.ZERO
var _travel_to := Vector3.ZERO
var _then := -1
var _clang := AudioStreamPlayer.new()


func _ready() -> void:
	super()
	look().fighting = true
	_cooldown = v("attack_cooldown")
	_clang.stream = RICOCHET
	_clang.volume_db = ConfigService.enemy_sound_db["warden"]["ricochet"]
	add_child(_clang)


## A shot turned away by what it guards with.
func ricochet() -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		_clang.play()


func v(key: String) -> float:
	return look().v(key)


## The attack's own value for `what`, or the common one.
func t(what: String) -> float:
	return look().timing(what)


func look() -> BossVisual:
	return visual as BossVisual


func _create_visual() -> EnemyVisual:
	return null


func _blow_share() -> float:
	return look().blast_at() / visual.definition.death_time


## The box shots hit and that hurts on contact, standing.
func _body_size() -> Vector3:
	return BODY


## Lower while it rushes, so it can be jumped over.
func _hitbox_size() -> Vector3:
	var size := _body_size()
	if _rushing:
		return Vector3(size.x * 0.8, minf(size.y, v("charge_height")), size.z)
	return size


func _hitbox_center() -> Vector3:
	return Vector3(0, _hitbox_size().y / 2.0, 0)


func _contact_damage() -> float:
	if _travelling:
		return 0.0
	return v("charge_damage") if _rushing else visual.definition.contact_damage


func _think(delta: float) -> void:
	if _travelling:
		_travel_on(delta)
		return
	if _attacking:
		if visual.state == EnemyVisual.State.ATTACK:
			_drive(look().attack, delta)
			return
		_attacking = false
		_rushing = false
		_cooldown = v("attack_cooldown")
		_finish(look().attack)
		if _travelling:
			return
	if _cooldown <= 0.0:
		var attack := forced_attack if forced_attack >= 0 else _choose()
		var stand := _stand(attack)
		if stand != Vector3.INF and stand.distance_to(position) > 0.6:
			_go(stand, attack)
		else:
			_begin(attack)
	else:
		_move(delta)


func _begin(attack: int) -> void:
	_attacking = true
	_struck = 0
	_repeats = _repeats + 1 if attack == _last else 1
	_last = attack
	look().attack = attack
	look().hold_at = -1.0
	look().strikes = _strikes(attack)
	_prepare(attack)
	visual.play(EnemyVisual.State.ATTACK)


func _choose() -> int:
	return _pick(range(look().attack_names().size()))


## One of `options`, never the same one three times running.
func _pick(options: Array) -> int:
	if options.size() > 1 and _repeats >= 2:
		options = options.filter(func(attack: int) -> bool: return attack != _last)
	return options.pick_random()


## Where it throws `attack` from; INF for where it stands.
func _stand(_attack: int) -> Vector3:
	return Vector3.INF


## Times `attack` strikes, `interval` apart.
func _strikes(_attack: int) -> int:
	return 1


## Leaps to `to`, harmless on the way, and then plays `then`.
func _go(to: Vector3, then: int = -1) -> void:
	_travelling = true
	_travel = 0.0
	_travel_from = position
	_travel_to = to
	_then = then
	if absf(to.x - position.x) > 0.1:
		visual.facing = signf(to.x - position.x)
	_set_state(EnemyVisual.State.MOVE)


func _travel_on(delta: float) -> void:
	_travel += delta
	var share := minf(_travel / v("travel_time"), 1.0)
	position = _travel_from.lerp(_travel_to, share)
	position.y += v("hop_height") * 4.0 * share * (1.0 - share)
	if share < 1.0:
		return
	_travelling = false
	position = _travel_to
	_arrive()
	_face()
	if _then >= 0:
		_begin(_then)
	else:
		_set_state(EnemyVisual.State.IDLE)


## It reaches where it was going.
func _arrive() -> void:
	if v("hop_height") > 0.0 and is_equal_approx(position.y, floor_y):
		crashed.emit()


## Between attacks.
func _move(_delta: float) -> void:
	_face()
	_set_state(EnemyVisual.State.IDLE)


## Before an attack plays.
func _prepare(_attack: int) -> void:
	pass


## Every frame of an attack.
func _drive(_attack: int, _delta: float) -> void:
	pass


## Each of its strike times, `index` counting from 0.
func _strike_now(_attack: int, _index: int) -> void:
	pass


func _finish(_attack: int) -> void:
	position.y = floor_y


func _on_struck() -> void:
	# The model viewer's clock also runs here; only a fight's own attack strikes.
	if not _attacking:
		return
	_strike_now(look().attack, _struck)
	_struck += 1


func _die() -> void:
	_rushing = false
	_travelling = false
	look().hold_at = -1.0
	for node: Variant in _hazards:
		if is_instance_valid(node):
			(node as Node).queue_free()
	_hazards.clear()


## From here to Hope along the arena.
func _gap() -> float:
	return target.global_position.x - global_position.x


func _face() -> void:
	visual.facing = 1.0 if _gap() >= 0.0 else -1.0


## `x` kept inside the arena, `room` away from its ends.
func _inside(x: float, room: float = 1.2) -> float:
	return clampf(x, arena_left + room, arena_right - room)


## The X at `share` of the arena, 0 at the gate.
func _spot(share: float) -> float:
	return lerpf(arena_left + 1.2, arena_right - 1.2, share)


## The end of the arena away from Hope, `room` off its wall: what it sends across starts there.
func _far_end(room: float) -> Vector3:
	var left := target.global_position.x > (arena_left + arena_right) / 2.0
	return Vector3(arena_left + room if left else arena_right - room, floor_y, 0)


func _hope_spot() -> Vector3:
	return Vector3(_inside(target.global_position.x, 0.6), floor_y, 0)


## Whether Hope's feet are on the floor or barely off it.
func _hope_grounded() -> bool:
	return target.global_position.y - floor_y < GROUNDED


## Walks at Hope, stopping `keep` away.
func _walk(speed: float, keep: float, delta: float) -> void:
	_face()
	if absf(_gap()) <= keep:
		_set_state(EnemyVisual.State.IDLE)
		return
	_set_state(EnemyVisual.State.MOVE)
	position.x = _inside(position.x + visual.facing * speed * delta)


## Rushes toward `x`, hurting Hope if it meets her and carrying her along if `carries`. True once there.
func _rush(x: float, speed: float, delta: float, carries: bool = true) -> bool:
	_rushing = true
	position.x = move_toward(position.x, x, speed * delta)
	var to := target.global_position - global_position
	var ahead := to.x * visual.facing
	if ahead > -0.2 and ahead < _hitbox_size().x / 2.0 + RUSH_REACH and to.y < v("charge_height"):
		# Carried ahead of it she would never reach its box, so meeting her is what hurts.
		target.hurt(v("charge_damage"), global_position.x)
		if carries:
			target.shove(visual.facing * speed)
	return is_equal_approx(position.x, x)


## Holds the attack's pose at its blow until the rush it drives is over.
func _hold() -> void:
	look().hold_at = look().windup() + 0.05


## Whether the held pose has been reached.
func _held() -> bool:
	return look().hold_at >= 0.0 and visual.time >= look().hold_at - 0.001


func _release_hold() -> void:
	_rushing = false
	look().hold_at = -1.0


## Adds a hazard to the arena, gone when the boss is.
func _hazard(node: Node) -> Node:
	_hazards = _hazards.filter(func(other: Variant) -> bool: return is_instance_valid(other))
	_hazards.append(node)
	add_child(node)
	return node


## A rectangle of the arena, `width` wide and `height` tall with its foot at (`x`, floor + `foot`).
func _zone(x: float, width: float, height: float, warn: float, active: float, damage: float, color: Color,
		foot: float = 0.0) -> ZoneHazard:
	var area := Rect2(x - width / 2.0, floor_y + foot, width, height)
	return _hazard(ZoneHazard.new(area, warn, active, damage, color, target)) as ZoneHazard


## A diagonal of light from `from` whose end runs the floor from `start_x` to `finish_x`; only its foot
## burns, so it can be jumped.
func _sweep(from: Vector3, start_x: float, finish_x: float, warn: float, active: float, thick: float,
		damage: float, color: Color) -> BeamHazard:
	var beam := BeamHazard.new(from, Vector3(start_x, floor_y, 0), Vector3(finish_x, floor_y, 0), warn, active,
		thick, damage, color, target)
	beam.burns_below = floor_y + v("sweep_bite")
	_hazard(beam)
	return beam


## A pulsing light that warns of what is about to leave from `at`.
func _flare(at: Vector3, size: float, time: float, color: Color) -> void:
	_hazard(BossFlare.new(at, size, time, color))


## A straight round from `from` toward `to`.
func _shoot(from: Vector3, to: Vector3, speed: float, radius: float, damage: float, color: Color) -> void:
	var aim := to - from
	var shot := EnemyShot.fire(self, from, Vector2(aim.x, aim.y), speed, radius, damage, color, 0.7)
	_hazards.append(shot)


## A worker let loose in the arena, unless `most` are already up.
func _release_worker(at: Vector3, most: int) -> void:
	var up := 0
	for node: Variant in _hazards:
		if is_instance_valid(node) and node is Worker and (node as Worker).health > 0.0:
			up += 1
	if up >= most:
		return
	var worker := Worker.new()
	worker.target = target
	worker.top_level = true
	worker.position = at
	_hazard(worker)
