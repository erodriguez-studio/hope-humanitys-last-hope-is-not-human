class_name Landcrusher
extends Boss
## LANDCRUSHER's fight. It walks at Hope and picks between the claw (close), which grabs Hope
## and squeezes her, the charge across the arena, which hurts on contact and stops there, and the
## leap. The stage's encounter sets `active` once it may fight.

## Space it keeps between its middle and the ends of the arena.
const WALL_GAP := 1.2
## What follows is as modeled: `size` scales it.
## Height of Hope's feet above the floor that a landing still reaches.
const SLAM_HEIGHT := 2.2
const SLAM_REACH := 1.5
## From the middle of the claw to the tip of its fingers.
const CLAW_LENGTH := 0.4
## How quickly it takes Hope to the claw.
const GRIP_RATE := 22.0
## From where it holds Hope down to her feet, whatever its size.
const GRIP_HEIGHT := 1.0
## From Hope's middle to where the hammer meets her, and how far above and below its point it still hits.
const CHEST_DEPTH := 0.25
const HAMMER_RADIUS := 0.2
## Space beside its body Hope needs to stand clear of it against a wall.
const STOMP_ROOM := 1.0

var _attacking := false
var _last := -1
var _repeats := 0
## Where a leap starts and ends, or where a charge stops.
var _from_x := 0.0
var _to_x := 0.0
var _rushing := false
## Whether the charge under way has already hit Hope.
var _rammed := false
var _holding := false
## Attacks since it last tried to grab.
var _since_hook := 0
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


func _blow_share() -> float:
	return LandcrusherDeath.BLOW


func _create_visual() -> EnemyVisual:
	var boss := LandcrusherVisual.new()
	boss.lunges = false
	return boss


func _hitbox_size() -> Vector3:
	var size := ConfigService.landcrusher.size
	return Vector3(1.7 * size, 2.6 * size, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 1.3 * ConfigService.landcrusher.size, 0)


func _contact_damage() -> float:
	# Neither what it holds nor what its charge has dealt with is hurt again by touching it, and meeting it
	# in the air is the blow of the leap.
	if _holding or _rushing or (_attacking and _rammed) or position.y > floor_y + 0.01:
		return 0.0
	return visual.definition.contact_damage


func _die() -> void:
	_rushing = false
	_sounds.stop("charge_loop")
	_sounds.stop("charge_windup")
	_sounds.stop("claw_windup")
	(visual as LandcrusherVisual).hold_at = -1.0
	_let_go()


func _think(delta: float) -> void:
	var values := ConfigService.landcrusher
	if _attacking:
		if visual.state == EnemyVisual.State.ATTACK:
			_drive(delta)
			return
		_attacking = false
		_let_go()
		position.y = floor_y
		_cooldown = values.attack_cooldown
	var gap := target.global_position.x - global_position.x
	visual.facing = 1.0 if gap >= 0.0 else -1.0
	# When a grab is due it closes in for it first, but not forever.
	var closing_in := (forced_attack < 0 and _since_hook >= 2 and absf(gap) > values.hook_range * values.size
		and _cooldown > -values.hook_patience)
	if _cooldown <= 0.0 and not closing_in:
		_attack(_choose(absf(gap)))
	elif absf(gap) > values.hook_range * values.size * 0.7:
		_set_state(EnemyVisual.State.MOVE)
		position.x = _inside(position.x + visual.facing * values.walk_speed * delta)
		_tread()
	else:
		_set_state(EnemyVisual.State.IDLE)


## The claw up close, the charge from afar, the leap at either; never the same one three times, and
## never long without trying to grab.
func _choose(gap: float) -> LandcrusherVisual.Attack:
	if forced_attack >= 0:
		return forced_attack as LandcrusherVisual.Attack
	var close := gap <= ConfigService.landcrusher.hook_range * ConfigService.landcrusher.size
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
	_rammed = false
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
			var squeeze := values.hook_windup + values.hook_reach_time + values.hook_squeeze
			if _holding and before < squeeze and boss.time >= squeeze:
				_squeeze()
			if _holding:
				_hold(delta)
		LandcrusherVisual.Attack.CHARGE:
			# The hammer already hits as it is thrust out, before the rush.
			if boss.hold_at >= 0.0 and not _rushing and boss.time >= values.charge_windup:
				_ram(0.0)
			if boss.hold_at >= 0.0 and boss.time >= boss.hold_at - 0.001:
				if not _rushing:
					_rushing = true
					_sounds.play("charge_loop")
				position.x = move_toward(position.x, _to_x, values.charge_speed * delta)
				_ram(values.charge_speed * delta)
				if is_equal_approx(position.x, _to_x):
					_rushing = false
					_sounds.stop("charge_loop")
					if _rammed:
						boss.punch()
					boss.hold_at = -1.0
		LandcrusherVisual.Attack.LEAP:
			if before < values.leap_windup and boss.time >= values.leap_windup:
				_sounds.play("jump")
			var p := clampf((boss.time - values.leap_windup) / values.leap_time, 0.0, 1.0)
			position.x = lerpf(_from_x, _to_x, p)
			position.y = floor_y + values.leap_height * 4.0 * p * (1.0 - p)
			if position.y > floor_y + 0.01 and _touches(global_position + _hitbox_center(), _hitbox_size()):
				_stomp()


func _on_struck() -> void:
	var values := ConfigService.landcrusher
	match (visual as LandcrusherVisual).attack:
		LandcrusherVisual.Attack.HOOK:
			_sounds.play("claw_grab")
			_hook()
		LandcrusherVisual.Attack.CHARGE:
			_sounds.play("impact")
			_crash_down(global_position.x + visual.facing * 1.6 * values.size)
		LandcrusherVisual.Attack.LEAP:
			position = Vector3(_to_x, floor_y, 0)
			_sounds.play("land")
			_crash_down(global_position.x)
			var to := target.global_position - global_position
			var slammed := absf(to.x) < SLAM_REACH * values.size and to.y < SLAM_HEIGHT * values.size
			if slammed or _touches(global_position + _hitbox_center(), _hitbox_size()):
				_stomp()


## The leap meets Hope: it hurts her and pushes her clear of where it lands, past it if a wall leaves no
## room on her side, so she is not left touching it.
func _stomp() -> void:
	var values := ConfigService.landcrusher
	var side := 1.0 if target.global_position.x >= _to_x else -1.0
	var room := arena_right - _to_x if side > 0.0 else _to_x - arena_left
	if room < _hitbox_size().x / 2.0 + STOMP_ROOM:
		side = -side
	if target.hurt(values.leap_damage, _to_x):
		target.throw_back(target.global_position.x - side, values.leap_push, values.leap_lift)


## The rush ends on Hope if the hammer or the body meets her, hurting her once and throwing her far. `step`
## is what it moved this tick, taken back as far as the hammer went into her.
func _ram(step: float) -> void:
	if _rammed:
		return
	var point := (visual as LandcrusherVisual).hammer_point()
	var ahead := (target.global_position.x - global_position.x) * visual.facing
	var depth := (point.x - global_position.x) * visual.facing + CHEST_DEPTH - ahead
	var feet := target.global_position.y
	var level := feet < point.y + HAMMER_RADIUS and feet + target.body_height() > point.y - HAMMER_RADIUS
	var hammered := ahead > 0.0 and depth >= 0.0 and level
	if hammered or _touches(global_position + _hitbox_center(), _hitbox_size()):
		_rammed = true
		if hammered:
			position.x -= visual.facing * minf(depth, step)
		_to_x = position.x
		var values := ConfigService.landcrusher
		if target.hurt(values.charge_damage, global_position.x):
			target.throw_back(global_position.x, values.charge_push, values.charge_lift)


## Catches Hope if she is right ahead, within reach of the claw.
func _hook() -> void:
	var values := ConfigService.landcrusher
	var to := target.global_position - global_position
	var ahead := to.x * visual.facing
	var reach := ((visual as LandcrusherVisual).claw_point().x - global_position.x) * visual.facing + CLAW_LENGTH * values.size
	if ahead < -0.3 or ahead > reach or to.y > values.hook_height * values.size:
		return
	_holding = true
	target.seize()


## The claw tightens on her: this is what hurts.
func _squeeze() -> void:
	_sounds.play("claw_grab")
	target.hurt(ConfigService.landcrusher.hook_damage, global_position.x)
	if target.health <= 0:
		_let_go()


## Holds Hope up in the claw, then lets her drop.
func _hold(delta: float) -> void:
	var values := ConfigService.landcrusher
	if visual.time >= values.hook_windup + values.hook_reach_time + values.hook_hold:
		_let_go()
		return
	var claw := (visual as LandcrusherVisual).claw_point()
	var x := clampf(claw.x, arena_left + 0.6, arena_right - 0.4)
	var at := Vector3(x, maxf(claw.y - GRIP_HEIGHT, floor_y), 0.0)
	target.carry(target.global_position.lerp(at, 1.0 - exp(-GRIP_RATE * delta)), delta)


func _let_go() -> void:
	if _holding:
		_holding = false
		target.release(Vector3.ZERO)


## Taken out of the arena with her in its claw, it must not leave her held.
func _exit_tree() -> void:
	if is_instance_valid(target):
		_let_go()


func _crash_down(x: float) -> void:
	var dust := LandcrusherDust.new()
	dust.top_level = true
	dust.position = Vector3(x, floor_y, 0)
	add_child(dust)
	crashed.emit()


func _inside(x: float) -> float:
	return clampf(x, arena_left + WALL_GAP, arena_right - WALL_GAP)
