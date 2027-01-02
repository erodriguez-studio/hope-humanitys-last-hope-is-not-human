class_name Despair
extends BossFight
## DESPAIR's fight: Hope against herself. It shoots her plain shot and her full charged one with no charge,
## the plain one most, hits hardest with its free fist, thrown standing up close or driven into her as it
## dashes. While she climbs a
## wall it jumps up to her height to shoot.

## How long it takes to fall back from its jump.
const FALL := 0.35
## The key of the damage of each shot level.
const DAMAGE: PackedStringArray = ["shot_damage", "full_damage"]

var _to_x := 0.0
## The fist under way has already landed.
var _landed := false
## Seconds she still counts as climbing since she last touched a wall: a wall jump leaves it briefly.
var _climbing := 0.0
## The shot under way is thrown from a jump up to her, and how high over the floor that has got.
var _countering := false
var _height := 0.0


func _create_visual() -> EnemyVisual:
	return DespairVisual.new()


func _body_size() -> Vector3:
	return Vector3(0.8, 1.75, 1.0) * v("size")


func _physics_process(delta: float) -> void:
	(look() as DespairVisual).airborne = position.y > floor_y + 0.05
	if target.is_on_floor():
		_climbing = 0.0
	elif target.is_on_wall():
		_climbing = v("climb_memory")
	else:
		_climbing -= delta
	super(delta)


func _move(delta: float) -> void:
	_walk(v("walk_speed"), v("keep_distance"), delta)


## The plain shot comes out most; the bigger ones break it up.
func _choose() -> int:
	const A := DespairVisual.Attack
	# Out of the fist's way up a wall: only the cannon gets to her.
	if _climbing > 0.0:
		return _pick([A.BUSTER, A.FULL])
	# The standing punch only with her in its reach.
	if absf(_gap()) <= v("fist_reach"):
		return _pick([A.BUSTER, A.FIST, A.FIST, A.FIST])
	if absf(_gap()) <= v("close_range"):
		return _pick([A.BUSTER, A.BUSTER, A.BUSTER, A.FULL])
	return _pick([A.BUSTER, A.BUSTER, A.BUSTER, A.BUSTER, A.BUSTER, A.FULL, A.FULL, A.FULL, A.DASH_PUNCH, A.DASH_PUNCH])


func _strikes(attack: int) -> int:
	return int(v("buster_count")) if attack == DespairVisual.Attack.BUSTER else 1


func _prepare(attack: int) -> void:
	_face()
	_countering = attack < DespairVisual.Attack.FIST and _climbing > 0.0
	_height = 0.0
	if attack < DespairVisual.Attack.FIST:
		return
	_landed = false
	if attack == DespairVisual.Attack.DASH_PUNCH:
		_to_x = _inside(target.global_position.x + visual.facing * v("dash_past"), 1.0)
		_hold()


## Its body does not hurt as it punches, or the blink from it would save her from the fist.
func _contact_damage() -> float:
	if _attacking and look().attack >= DespairVisual.Attack.FIST:
		return 0.0
	return super()


func _drive(attack: int, delta: float) -> void:
	if _countering:
		_leap_to_her(delta)
		return
	match attack:
		DespairVisual.Attack.FIST:
			_jab()
		DespairVisual.Attack.DASH_PUNCH:
			if _held():
				_lunge(delta)


func _strike_now(attack: int, _index: int) -> void:
	if attack >= DespairVisual.Attack.FIST:
		return
	var despair := look() as DespairVisual
	_hazards.append(DespairShot.fire(self, despair.muzzle_at(), despair.shot(attack), visual.facing, v(DAMAGE[attack])))


## The standing punch: it lands, or misses, as the arm reaches full stretch.
func _jab() -> void:
	var despair := look() as DespairVisual
	if _landed or despair.punched < DespairVisual.PUNCH:
		return
	_landed = true
	if _in_reach():
		target.hurt(v("fist_damage"), global_position.x)
		despair.impact()


## Whether she is where its fist gets to.
func _in_reach() -> bool:
	var to := target.global_position - global_position
	var ahead := to.x * visual.facing
	return ahead > -0.6 and ahead <= v("fist_reach") and to.y < v("fist_height")


## It dashes to `_to_x` behind its outstretched fist, which hits her on the way.
func _lunge(delta: float) -> void:
	var despair := look() as DespairVisual
	if is_equal_approx(position.x, _to_x):
		despair.lunging = false
		_release_hold()
		return
	if not despair.lunging:
		despair.lunging = true
		despair.dash_burst()
		# The arm shoots out as it takes off, and the fist leads the way.
		despair.punch()
	# Crouched into the dash, as she is.
	_rushing = true
	position.x = move_toward(position.x, _to_x, v("charge_speed") * delta)
	if not _landed and despair.fist_out() and _in_reach():
		_landed = true
		target.hurt(v("dash_punch_damage"), global_position.x)
		despair.impact()


## Up to her height before the first shot, following it until the last one, and back down.
func _leap_to_her(delta: float) -> void:
	var since := visual.time - t("windup")
	var last := (look().strikes - 1) * t("interval")
	if since > last:
		position.y = floor_y + _height * (1.0 - pow(minf((since - last) / FALL, 1.0), 2.0))
		return
	var hers := clampf(target.global_position.y - floor_y, 0.0, ceiling - _body_size().y)
	_height = move_toward(_height, hers, v("counter_rise_speed") * delta)
	position.y = floor_y + _height
