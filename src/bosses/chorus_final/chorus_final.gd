class_name ChorusFinal
extends BossFight
## The fight with CHORUS's final form. It glides to keep its distance and picks by how far Hope is: the
## saber up close, the lunge and the ghost thrust from anywhere, the floor wave, the orbs and the buster
## from afar. Every few attacks it takes the middle and sweeps the room with the cannon on its chest,
## out of harm's reach meanwhile.

const Attack := ChorusFinalVisual.Attack
## Highest and lowest the buster aims, in radians.
const AIM_LIMIT := PI / 3.0

## Attacks thrown since the cannon's last.
var _since_cannon := 0
## Where the rush ends.
var _to_x := 0.0
var _charging := false
var _echo_x := 0.0
## A blow of the blade still out: what it hurts, for how much longer and how hard.
var _blade := Rect2()
var _blade_left := 0.0
var _blade_damage := 0.0
## Rays its orbs have called in the attack under way.
var _rays := 0
## Whether the ghost thrust has already come out behind Hope.
var _behind := false
var _gliding := false
var _sounds := ChorusFinalSound.new()


func _create_visual() -> EnemyVisual:
	return ChorusFinalVisual.new()


func _ready() -> void:
	super()
	add_child(_sounds)
	# It comes down gliding; its swell leads the landing.
	visual.play(EnemyVisual.State.MOVE)
	_sounds.play("appear")


func entry_height() -> float:
	return v("arrival_height")


func arrive() -> void:
	visual.play(EnemyVisual.State.IDLE)


## The cannon on its chest shields all of it.
func deflects(_level: int) -> bool:
	return _guarded()


func take_damage(amount: float) -> void:
	if _guarded() or _unseen():
		return
	super(amount)


func _guarded() -> bool:
	return _attacking and look().attack == Attack.CANNON


## Vanished for its ghost thrust.
func _unseen() -> bool:
	return _attacking and look().gone > 0.5


func _contact_damage() -> float:
	return 0.0 if _unseen() else super()


func _body_size() -> Vector3:
	var size := v("size")
	return Vector3(0.9 * size, 3.0 * size, 1.0)


func _move(delta: float) -> void:
	_face()
	var gap := absf(_gap())
	var way := 0.0
	if gap > v("far_distance"):
		way = visual.facing
	elif gap < v("keep_distance"):
		way = -visual.facing
	var next := _inside(position.x + way * v("walk_speed") * delta)
	var glides := absf(next - position.x) > 0.001
	if _gliding and not glides:
		_sounds.play("step")
	_gliding = glides
	if glides:
		position.x = next
		_set_state(EnemyVisual.State.MOVE)
	else:
		_set_state(EnemyVisual.State.IDLE)


## It sets down lightly: no tremor, only its step.
func _arrive() -> void:
	_sounds.play("step")


func _choose() -> int:
	if _since_cannon >= int(v("cannon_every")):
		return Attack.CANNON
	var gap := absf(_gap())
	if gap <= v("saber_range"):
		return _pick([Attack.SLASH, Attack.SLASH, Attack.GHOST, Attack.LUNGE])
	if gap <= v("far_distance"):
		return _pick([Attack.LUNGE, Attack.WAVE, Attack.ORBS, Attack.BUSTER, Attack.GHOST])
	return _pick([Attack.WAVE, Attack.ORBS, Attack.BUSTER, Attack.LUNGE, Attack.GHOST])


func _stand(attack: int) -> Vector3:
	match attack:
		Attack.WAVE:
			return _far_end(1.6)
		Attack.BUSTER:
			return _far_end(2.0) if absf(_gap()) < v("keep_distance") else Vector3.INF
		Attack.CANNON:
			return Vector3(_spot(0.5), floor_y, 0)
	return Vector3.INF


func _strikes(attack: int) -> int:
	match attack:
		Attack.ORBS:
			return int(v("orb_burst_shots"))
		Attack.BUSTER:
			return int(v("buster_shots"))
	return 1


func _prepare(attack: int) -> void:
	_face()
	_gliding = false
	_rays = 0
	_behind = false
	_charging = false
	_since_cannon = 0 if attack == Attack.CANNON else _since_cannon + 1
	var warn := t("windup")
	match attack:
		Attack.SLASH:
			_mark(v("saber_reach"), warn)
		Attack.LUNGE:
			_to_x = _inside(target.global_position.x + visual.facing * v("lunge_past"), 1.0)
			_floor_mark(position.x, _to_x, warn)
			_hold()
		Attack.WAVE:
			_floor_mark(position.x, _wall(), warn)
		Attack.BUSTER:
			_aim_buster()
			_sounds.play("buster_charge")
		Attack.CANNON:
			_call_clock()
			_sounds.play("cannon_charge")
		Attack.GHOST:
			_sounds.play("vanish")


func _drive(attack: int, delta: float) -> void:
	_bite(delta)
	_body.collision_layer = 0 if _unseen() else HITBOX_LAYER
	match attack:
		Attack.LUNGE:
			_drive_lunge(delta)
		Attack.ORBS:
			_call_rays()
		Attack.BUSTER:
			# It follows Hope until just before each round leaves.
			var next := t("windup") + _struck * t("interval")
			if _struck < look().strikes and visual.time < next - v("aim_lock"):
				_aim_buster()
		Attack.GHOST:
			if not _behind and visual.time >= t("windup") - v("ghost_appear"):
				_appear_behind()


func _strike_now(attack: int, index: int) -> void:
	var color := look().tone("energy")
	match attack:
		Attack.SLASH:
			_cut(0.2, v("saber_reach"), 0.0, v("saber_height"), v("saber_damage"))
			_sounds.play("slash")
		Attack.WAVE:
			var foot := Vector3(position.x + visual.facing * 1.2 * v("size"), floor_y, 0)
			_hazard(ChorusFinalWave.new(foot, visual.facing, v("wave_speed"), absf(_wall() - foot.x), v("wave_low"),
				v("wave_high"), v("wave_damage"), color, target))
			_sounds.play("wave")
		Attack.ORBS:
			_sounds.play("orb_beam")
		Attack.BUSTER:
			var muzzle := look().j["muzzle"].global_position
			var from := Vector3(muzzle.x, muzzle.y, 0)
			_shoot(from, from + Vector3(visual.aim.x, visual.aim.y, 0), v("shot_speed"), v("shot_radius"),
				v("shot_damage"), color)
			_sounds.play("buster_shot")
		Attack.CANNON:
			if index == 0:
				_sounds.play("cannon_loop")
		Attack.GHOST:
			_cut(0.2, v("thrust_reach"), v("thrust_low"), v("thrust_high"), v("thrust_damage"))
			_sounds.play("thrust")


func _finish(attack: int) -> void:
	super(attack)
	_blade_left = 0.0
	_body.collision_layer = HITBOX_LAYER
	_sounds.stop("cannon_loop")


func _die() -> void:
	super()
	_blade_left = 0.0
	_sounds.stop("cannon_loop")
	_sounds.stop("cannon_charge")
	_sounds.play("death")


## It rushes point first, leaving copies of light behind.
func _drive_lunge(delta: float) -> void:
	if not _held():
		return
	if not _charging:
		_charging = true
		_echo_x = position.x
		_sounds.play("lunge")
	var there := _rush(_to_x, v("charge_speed"), delta, false)
	# The blade reaches further than its body.
	_cut(0.4, v("lunge_reach"), v("lunge_low"), v("lunge_high"), v("charge_damage"))
	if absf(position.x - _echo_x) >= v("echo_every"):
		_echo_x = position.x
		look().echoes.leave(look().j["root"], look().tone("energy"), 0.22)
	if there:
		_blade_left = 0.0
		_release_hold()


## Each orb calls its ray where Hope is at that moment; it burns `ray_warn` later, as its orb flares.
func _call_rays() -> void:
	while _rays < look().strikes and visual.time >= t("windup") + _rays * t("interval") - v("ray_warn"):
		var orb := look().j["orb%d" % (_rays % ChorusFinalOrbs.COUNT)].global_position
		var from := Vector3(orb.x, orb.y, 0)
		var chest := _hope_chest()
		var end := ChorusFinalClock.edge(from, (chest - from).normalized(), _room())
		_hazard(BeamHazard.new(from, end, end, v("ray_warn"), v("ray_active"), v("ray_thick"),
			v("ray_damage"), look().tone("energy"), target))
		_sounds.play("orb_charge")
		_rays += 1


func _aim_buster() -> void:
	_face()
	var to := _hope_chest() - look().j["muzzle"].global_position
	var angle := clampf(atan2(to.y, maxf(absf(to.x), 0.5)), -AIM_LIMIT, AIM_LIMIT)
	visual.aim = Vector2(cos(angle) * visual.facing, sin(angle))


## The clock of light, from the gem on its chest. It first turns away from Hope, so it reaches her side
## last.
func _call_clock() -> void:
	var from := Vector3(position.x, floor_y + ChorusFinalModel.CORE.y * v("size") + v("clock_rise"), 0)
	var side := 1.0 if _gap() >= 0.0 else -1.0
	_hazard(ChorusFinalClock.new(from, _room(), side, t("windup"), t("interval"), v("clock_thick"),
		v("clock_bite"), v("cannon_damage"), look().tone("energy"), target))


## Out of nowhere at Hope's back, or at her front if a wall is there.
func _appear_behind() -> void:
	_behind = true
	var back := -signf(target.facing) * v("ghost_behind")
	var x := target.global_position.x + back
	if x < arena_left + 0.8 or x > arena_right - 0.8:
		x = target.global_position.x - back
	position = Vector3(x, floor_y, 0)
	reset_physics_interpolation()
	_face()
	var warn := maxf(t("windup") - visual.time, 0.1)
	_mark(v("thrust_reach"), warn)
	_flare(position + Vector3(visual.facing * 0.5, 1.2, 0.3) * v("size"), 0.4, warn, look().tone("energy"))


## A blow ahead of it, from `near` to `far` and from `bottom` to `top`, out for `cut_time`. The reach and
## heights of its blade shrink with its model.
func _cut(near: float, far: float, bottom: float, top: float, damage: float) -> void:
	var size := v("size")
	var a := position.x + visual.facing * near
	var b := position.x + visual.facing * far * size
	_blade = Rect2(minf(a, b), floor_y + bottom * size, absf(b - a), (top - bottom) * size)
	_blade_damage = damage
	_blade_left = v("cut_time")
	_bite(0.0)


func _bite(delta: float) -> void:
	if _blade_left <= 0.0:
		return
	_blade_left -= delta
	var feet := target.global_position
	if _blade.intersects(Rect2(feet.x - BossHazard.HOPE_HALF, feet.y, BossHazard.HOPE_HALF * 2.0, target.body_height())):
		target.hurt(_blade_damage, position.x)


## A blink on the floor as far as a blow ahead of it will reach.
func _mark(reach: float, warn: float) -> void:
	_floor_mark(position.x + visual.facing * 0.2, position.x + visual.facing * reach * v("size"), warn)


func _floor_mark(from_x: float, to_x: float, warn: float) -> void:
	_zone((from_x + to_x) / 2.0, maxf(absf(to_x - from_x), 0.5), 0.06, warn, 0.0, 0.0, look().tone("energy"))


## The far wall the way it faces.
func _wall() -> float:
	return arena_right if visual.facing > 0.0 else arena_left


func _room() -> Rect2:
	return Rect2(arena_left, floor_y, arena_right - arena_left, ceiling)
