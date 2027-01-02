class_name Bulwark
extends Boss
## BULWARK's fight. It advances behind its shield, which turns away shots from the front short of a full
## charge, and picks between the bash (close), the shield charge to the far wall and the mortar. It
## leaves itself open while firing, after a bash and stunned against the wall.

## Space it keeps between its middle and the ends of the arena.
const WALL_GAP := 1.5
## How far ahead of its middle, and how high above the floor, the rush still shoves Hope.
const PUSH_REACH := 1.5
const PUSH_HEIGHT := 2.3
const RICOCHET := preload("res://src/enemies/warden/audio/ricochet.wav")

var _attacking := false
var _last := -1
var _repeats := 0
var _to_x := 0.0
var _rushing := false
## How long Hope has been at its back.
var _behind := 0.0
var _clang := AudioStreamPlayer.new()


func _ready() -> void:
	super()
	_cooldown = ConfigService.bulwark.attack_cooldown
	_clang.stream = RICOCHET
	_clang.volume_db = ConfigService.enemy_sound_db["warden"]["ricochet"]
	add_child(_clang)


func deflects(level: int) -> bool:
	if not active or level >= int(ConfigService.bulwark.break_level):
		return false
	var front := (target.global_position.x - global_position.x) * visual.facing > 0.0
	return front and (visual as BulwarkVisual).guarding()


func ricochet() -> void:
	# Headless runs have no audio output and would leak the playback on exit.
	if AudioServer.get_driver_name() != "Dummy":
		_clang.play()


func _create_visual() -> EnemyVisual:
	return BulwarkVisual.new()


func _hitbox_size() -> Vector3:
	var size := ConfigService.bulwark.size
	return Vector3(1.6 * size, 2.4 * size, 1.0)


func _hitbox_center() -> Vector3:
	return Vector3(0, 1.2 * ConfigService.bulwark.size, 0)


func _contact_damage() -> float:
	return ConfigService.bulwark.charge_damage if _rushing else visual.definition.contact_damage


func _blow_share() -> float:
	return BulwarkVisual.BLAST_AT / visual.definition.death_time


func _die() -> void:
	_rushing = false
	(visual as BulwarkVisual).hold_at = -1.0
	# No shell lands after it is gone.
	for child in get_children():
		if child is BulwarkShell:
			child.queue_free()


func _think(delta: float) -> void:
	var values := ConfigService.bulwark
	if _attacking:
		if visual.state == EnemyVisual.State.ATTACK:
			_drive(delta)
			return
		_attacking = false
		_cooldown = values.attack_cooldown
	var gap := target.global_position.x - global_position.x
	# It is slow to turn: getting behind it opens its back.
	_behind = _behind + delta if gap * visual.facing < 0.0 else 0.0
	if _behind >= values.turn_time:
		visual.facing = -visual.facing
		_behind = 0.0
	if _cooldown <= 0.0 and _behind <= 0.0:
		_attack(_choose(absf(gap)))
	elif absf(gap) > values.bash_range * values.size * 0.8 and gap * visual.facing > 0.0:
		_set_state(EnemyVisual.State.MOVE)
		position.x = _inside(position.x + visual.facing * values.walk_speed * delta)
	else:
		_set_state(EnemyVisual.State.IDLE)


## The bash up close, the charge or the mortar from afar; never the same one three times.
func _choose(gap: float) -> BulwarkVisual.Attack:
	if forced_attack >= 0:
		return forced_attack as BulwarkVisual.Attack
	var close := gap <= ConfigService.bulwark.bash_range * ConfigService.bulwark.size
	var usual := BulwarkVisual.Attack.BASH if close else BulwarkVisual.Attack.CHARGE
	var pick := usual if randf() < 0.55 else BulwarkVisual.Attack.MORTAR
	if pick == _last and _repeats >= 2:
		pick = BulwarkVisual.Attack.MORTAR if pick == usual else usual
	_repeats = _repeats + 1 if pick == _last else 1
	_last = pick
	return pick


func _attack(attack: BulwarkVisual.Attack) -> void:
	var values := ConfigService.bulwark
	var boss := visual as BulwarkVisual
	boss.attack = attack
	boss.hold_at = -1.0
	boss.shells = int(values.mortar_shells)
	_attacking = true
	if attack == BulwarkVisual.Attack.CHARGE:
		_aim_charge()
	visual.play(EnemyVisual.State.ATTACK)


## Toward the wall it faces, holding the rush pose until it gets there.
func _aim_charge() -> void:
	var values := ConfigService.bulwark
	_to_x = arena_right - WALL_GAP if visual.facing > 0.0 else arena_left + WALL_GAP
	(visual as BulwarkVisual).hold_at = values.charge_windup + values.charge_time * 0.5


func _drive(delta: float) -> void:
	var values := ConfigService.bulwark
	var boss := visual as BulwarkVisual
	if boss.attack != BulwarkVisual.Attack.CHARGE or boss.hold_at < 0.0 or boss.time < boss.hold_at - 0.001:
		return
	_rushing = true
	position.x = move_toward(position.x, _to_x, values.charge_speed * delta)
	_push(values.charge_speed)
	if not is_equal_approx(position.x, _to_x):
		return
	_rushing = false
	boss.hold_at = -1.0


func _on_struck() -> void:
	var values := ConfigService.bulwark
	var boss := visual as BulwarkVisual
	match boss.attack:
		BulwarkVisual.Attack.BASH:
			var to := target.global_position - global_position
			var ahead := to.x * visual.facing
			if ahead > -0.2 and ahead < values.bash_range * values.size and to.y < values.bash_height * values.size:
				target.hurt(values.bash_damage, global_position.x)
				target.shove(visual.facing * values.bash_push)
			crashed.emit()
		BulwarkVisual.Attack.CHARGE:
			crashed.emit()
		BulwarkVisual.Attack.MORTAR:
			var spot := Vector3(clampf(target.global_position.x, arena_left + 0.6, arena_right - 0.6), floor_y, 0)
			BulwarkShell.lob(self, boss.mortar_mouth(), spot, target, visual.palette.frame)


## Carries Hope along in front of the rush.
func _push(speed: float) -> void:
	var to := target.global_position - global_position
	var ahead := to.x * visual.facing
	var size := ConfigService.bulwark.size
	if ahead < -0.2 or ahead > PUSH_REACH * size or to.y > PUSH_HEIGHT * size:
		return
	target.shove(visual.facing * speed)


func _inside(x: float) -> float:
	return clampf(x, arena_left + WALL_GAP, arena_right - WALL_GAP)
