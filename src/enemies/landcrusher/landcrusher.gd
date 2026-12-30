class_name Landcrusher
extends Enemy
## LANDCRUSHER's fight. It walks at Hope and picks between the claw hook (close), the charge across
## the arena, which carries Hope along, and the leap. Below `enrage_share` of its health everything
## runs faster. The stage's encounter sets `active` once it may fight.

## Gone for good: the encounter is won.
signal defeated
## Its weight hit the floor.
signal crashed

## Space it keeps between its middle and the ends of the arena.
const WALL_GAP := 1.2
## Height of Hope's feet above the floor that a landing still reaches.
const SLAM_HEIGHT := 2.2
const SLAM_REACH := 1.5
const FALL_SPEED := 14.0
## How far ahead of its middle, and how high above the floor, the rush still shoves Hope.
const PUSH_REACH := 1.3
const PUSH_HEIGHT := 2.5
## From the claw to the fingers, and from where it holds Hope down to her feet.
const CLAW_LENGTH := 0.5
const GRIP_HEIGHT := 0.9

var active := false
var floor_y := 0.0
## The X of the gate and of the far wall.
var arena_left := 0.0
var arena_right := 0.0

var _attacking := false
var _last := -1
var _repeats := 0
## Where a leap starts and ends, or where a charge stops.
var _from_x := 0.0
var _to_x := 0.0
var _rushing := false
var _holding := false
## Attacks since it last tried to grab.
var _since_hook := 0
var _blown := false
var _won := false
var _sounds := LandcrusherSound.new()
## How far into the attack it was last frame, to sound what starts in between.
var _heard := 0.0
var _strides := 0


func _ready() -> void:
	super()
	# Gives Hope a moment once control is back.
	_cooldown = ConfigService.landcrusher.attack_cooldown
	add_child(_sounds)


## Its drop into the arena ends.
func arrive() -> void:
	_sounds.play("land")


func _physics_process(delta: float) -> void:
	if not active:
		visual.advance(delta)
		return
	if health <= 0.0:
		_fall_apart(delta)
	elif _enraged():
		delta *= ConfigService.landcrusher.enrage_speed
	super(delta)


func take_damage(amount: float) -> void:
	if not active or health <= 0.0:
		return
	health -= amount
	_signs.report(maxf(health, 0.0) / visual.definition.health)
	_follow_damage()
	if health > 0.0:
		# It never flinches: an attack under way goes on.
		visual.blink()
		return
	health = 0.0
	_body.collision_layer = 0
	_die()
	visual.play(EnemyVisual.State.DEATH)


func _create_visual() -> EnemyVisual:
	var boss := LandcrusherVisual.new()
	boss.lunges = false
	return boss


func _hitbox_size() -> Vector3:
	return Vector3(1.7, 2.6, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 1.3, 0)


func _contact_damage() -> float:
	# What it holds is not hurt again by touching it.
	if _holding:
		return 0.0
	return ConfigService.landcrusher.charge_damage if _rushing else visual.definition.contact_damage


func _remains() -> bool:
	return true


func _die() -> void:
	_rushing = false
	_sounds.stop("charge_loop")
	_sounds.stop("charge_windup")
	_sounds.stop("claw_windup")
	(visual as LandcrusherVisual).hold_at = -1.0
	_let_go(Vector3.ZERO)


func _fall_apart(delta: float) -> void:
	# Killed in the air, it drops before it blows up.
	position.y = move_toward(position.y, floor_y, FALL_SPEED * delta)
	if visual.state != EnemyVisual.State.DEATH or visual.effect == null:
		return
	if not _blown and visual.time >= visual.definition.death_time * LandcrusherDeath.BLOW:
		_blown = true
		visual.effect.boom()
	if not _won and visual.time >= visual.definition.death_time:
		_won = true
		defeated.emit()


func _think(delta: float) -> void:
	var values := ConfigService.landcrusher
	if _attacking:
		if visual.state == EnemyVisual.State.ATTACK:
			_drive(delta)
			return
		_attacking = false
		_let_go(Vector3.ZERO)
		position.y = floor_y
		_cooldown = values.attack_cooldown
	var gap := target.global_position.x - global_position.x
	visual.facing = 1.0 if gap >= 0.0 else -1.0
	# When a grab is due it closes in for it first, but not forever.
	var closing_in := _since_hook >= 2 and absf(gap) > values.hook_range and _cooldown > -values.hook_patience
	if _cooldown <= 0.0 and not closing_in:
		_attack(_choose(absf(gap)))
	elif absf(gap) > values.hook_range * 0.7:
		_set_state(EnemyVisual.State.MOVE)
		position.x = _inside(position.x + visual.facing * values.walk_speed * delta)
		_tread()
	else:
		_set_state(EnemyVisual.State.IDLE)


## The claw up close, the charge from afar, the leap at either; never the same one three times, and
## never long without trying to grab.
func _choose(gap: float) -> LandcrusherVisual.Attack:
	var close := gap <= ConfigService.landcrusher.hook_range
	if close and _since_hook >= 2:
		_last = LandcrusherVisual.Attack.HOOK
		_repeats = 1
		return LandcrusherVisual.Attack.HOOK
	var usual := LandcrusherVisual.Attack.HOOK if close else LandcrusherVisual.Attack.CHARGE
	var pick := usual if randf() < 0.65 else LandcrusherVisual.Attack.LEAP
	if pick == _last and _repeats >= 2:
		pick = LandcrusherVisual.Attack.LEAP if pick == usual else usual
	_repeats = _repeats + 1 if pick == _last else 1
	_last = pick
	return pick


func _attack(attack: LandcrusherVisual.Attack) -> void:
	var values := ConfigService.landcrusher
	var boss := visual as LandcrusherVisual
	boss.attack = attack
	boss.hold_at = -1.0
	_attacking = true
	_since_hook = 0 if attack == LandcrusherVisual.Attack.HOOK else _since_hook + 1
	_from_x = position.x
	match attack:
		LandcrusherVisual.Attack.CHARGE:
			_to_x = arena_right - WALL_GAP if visual.facing > 0.0 else arena_left + WALL_GAP
			# The dash pose is held for as long as the rush lasts.
			boss.hold_at = values.charge_windup + values.charge_time * 0.5
		LandcrusherVisual.Attack.LEAP:
			_to_x = _inside(target.global_position.x)
	visual.play(EnemyVisual.State.ATTACK)
	_heard = 0.0
	match attack:
		LandcrusherVisual.Attack.HOOK:
			_sounds.play("claw_windup")
		LandcrusherVisual.Attack.CHARGE:
			_sounds.play("charge_windup")


## A step each time a foot comes down in the walk.
func _tread() -> void:
	var strides := floori(visual.time * LandcrusherAnimator.GAIT / PI)
	if strides > 0 and strides != _strides:
		_sounds.play("step")
	_strides = strides


## Moves the body while an attack plays.
func _drive(delta: float) -> void:
	var values := ConfigService.landcrusher
	var boss := visual as LandcrusherVisual
	var before := _heard
	_heard = boss.time
	match boss.attack:
		LandcrusherVisual.Attack.HOOK:
			if before < values.hook_windup and boss.time >= values.hook_windup:
				_sounds.play("claw_shoot")
			if _holding:
				_drag()
		LandcrusherVisual.Attack.CHARGE:
			if boss.hold_at >= 0.0 and boss.time >= boss.hold_at - 0.001:
				if not _rushing:
					_rushing = true
					_sounds.play("charge_loop")
				position.x = move_toward(position.x, _to_x, values.charge_speed * delta)
				_push()
				if is_equal_approx(position.x, _to_x):
					_rushing = false
					_sounds.stop("charge_loop")
					boss.hold_at = -1.0
		LandcrusherVisual.Attack.LEAP:
			if before < values.leap_windup and boss.time >= values.leap_windup:
				_sounds.play("jump")
			var p := clampf((boss.time - values.leap_windup) / values.leap_time, 0.0, 1.0)
			position.x = lerpf(_from_x, _to_x, p)
			position.y = floor_y + values.leap_height * 4.0 * p * (1.0 - p)


func _on_struck() -> void:
	var values := ConfigService.landcrusher
	match (visual as LandcrusherVisual).attack:
		LandcrusherVisual.Attack.HOOK:
			_sounds.play("claw_grab")
			_hook()
		LandcrusherVisual.Attack.CHARGE:
			_sounds.play("impact")
			_crash_down(global_position.x + visual.facing * 1.6)
		LandcrusherVisual.Attack.LEAP:
			position = Vector3(_to_x, floor_y, 0)
			_sounds.play("land")
			_crash_down(global_position.x)
			var to := target.global_position - global_position
			if absf(to.x) < SLAM_REACH and to.y < SLAM_HEIGHT:
				target.hurt(values.leap_damage, global_position.x)


## Carries Hope along in front of the rush.
func _push() -> void:
	var values := ConfigService.landcrusher
	var to := target.global_position - global_position
	var ahead := to.x * visual.facing
	if ahead < -0.2 or ahead > PUSH_REACH or to.y > PUSH_HEIGHT:
		return
	var speed := values.charge_speed * (values.enrage_speed if _enraged() else 1.0)
	target.shove(visual.facing * speed)


## Catches Hope anywhere the claw has passed over.
func _hook() -> void:
	var values := ConfigService.landcrusher
	var to := target.global_position - global_position
	var ahead := to.x * visual.facing
	var reach := ((visual as LandcrusherVisual).claw_point().x - global_position.x) * visual.facing + CLAW_LENGTH
	if ahead < -0.3 or ahead > reach or to.y > values.hook_height:
		return
	target.hurt(values.hook_damage, global_position.x)
	if target.health > 0:
		_holding = true
		target.seize()


## Holds Hope in the claw as it drags back, then throws her.
func _drag() -> void:
	var values := ConfigService.landcrusher
	if visual.time >= values.hook_windup + values.hook_reach_time + values.hook_hold + values.hook_recover * 0.55:
		_let_go(Vector3(visual.facing * values.hook_throw, 6.0, 0.0))
		return
	var claw := (visual as LandcrusherVisual).claw_point()
	var x := clampf(claw.x, arena_left + 0.6, arena_right - 0.4)
	target.carry(Vector3(x, maxf(claw.y - GRIP_HEIGHT, floor_y), 0.0), get_physics_process_delta_time())


func _let_go(throw: Vector3) -> void:
	if _holding:
		_holding = false
		target.release(throw)


func _crash_down(x: float) -> void:
	var dust := LandcrusherDust.new()
	dust.top_level = true
	dust.position = Vector3(x, floor_y, 0)
	add_child(dust)
	crashed.emit()


func _inside(x: float) -> float:
	return clampf(x, arena_left + WALL_GAP, arena_right - WALL_GAP)


func _enraged() -> bool:
	return health <= visual.definition.health * ConfigService.landcrusher.enrage_share
