class_name Arclight
extends BossFight
## ARCLIGHT's fight: it owns the room. It electrifies the whole floor, so only the walls are safe; fires the
## coils of the roof down at Hope, one after another; and lets go three slow balls at once, each at its own height and speed.

enum Attack { FLOOR, ORBS, COILS }

## How near the middle Hope can be before it lands off to the other side of her.
const CLEAR := 2.0
## How far off the middle it lands then.
const ASIDE := 2.5
## How near a wall it has to be to fall as it dies to the other side.
const WALLED := 2.6

var _roof: ArclightRoof
var _waking: ArclightWaking
## Attacks in a row without its balls.
var _without_orbs := 0


func _ready() -> void:
	super()
	_roof = ArclightRoof.new(_look(), arena_left, arena_right, floor_y + ceiling, int(v("coils_count")))
	add_child(_roof)


## It was there all along, unplugged: it wakes up and gives the hall its current back.
func enter(share: float) -> void:
	position.y = floor_y
	if _waking == null:
		_waking = ArclightWaking.new(_look(), _roof)
		_look().sleep()
	if _waking.advance(share):
		crashed.emit()


func arrive() -> void:
	_look().wake()


func power() -> float:
	return _waking.power() if _waking != null else 1.0


func _create_visual() -> EnemyVisual:
	return ArclightVisual.new()


func _look() -> ArclightVisual:
	return visual as ArclightVisual


func _body_size() -> Vector3:
	var size := v("size")
	return Vector3(1.7 * size, 3.9 * size, 1.0)


func _think(delta: float) -> void:
	# Nothing new until its balls are gone: they are slow, and would close off the way out of the next one.
	if not _attacking and not _travelling and _orbs_out():
		_cooldown = maxf(_cooldown, v("orbs_rest"))
	_look().balls_out = _orbs_out()
	super(delta)


func _move(delta: float) -> void:
	_walk(v("walk_speed"), v("keep_distance"), delta)


## By the weight each has (`<attack>_weight`): never the same one three times running,
## and never more than `orbs_gap` attacks without them.
func _choose() -> int:
	var attack := Attack.ORBS as int
	if _without_orbs < int(v("orbs_gap")):
		attack = _weighed()
	_without_orbs = 0 if attack == Attack.ORBS else _without_orbs + 1
	return attack


func _weighed() -> int:
	var weights := {}
	var total := 0.0
	for attack: int in Attack.values():
		if attack == _last and _repeats >= 2:
			continue
		weights[attack] = v("%s_weight" % (Attack.keys()[attack] as String).to_lower())
		total += weights[attack]
	var at := randf() * total
	for attack: int in weights:
		at -= weights[attack]
		if at <= 0.0:
			return attack
	return Attack.ORBS if _last != Attack.ORBS else Attack.COILS


func _stand(attack: int) -> Vector3:
	match attack:
		Attack.FLOOR:
			return _middle()
		Attack.ORBS:
			return _far_end(1.6)
	return Vector3.INF


func _strikes(attack: int) -> int:
	return int(v("coils_strikes")) if attack == Attack.COILS else 1


func _prepare(_attack: int) -> void:
	_face()


func _go(to: Vector3, then: int = -1) -> void:
	_look().take_off()
	super(to, then)


func _travel_on(delta: float) -> void:
	_look().leap = minf((_travel + delta) / v("travel_time"), 1.0)
	super(delta)


func _arrive() -> void:
	super()
	_look().land()


## The current goes through whoever touches it.
func _touched() -> void:
	_look().shock(target)


func _die() -> void:
	super()
	_roof.douse()
	var look_at := _look()
	look_at.leap = -1.0
	look_at.topple = look_at.facing
	if position.x - arena_left < WALLED:
		look_at.topple = 1.0
	elif arena_right - position.x < WALLED:
		look_at.topple = -1.0


## It has already burnt out: it only hits the floor.
func _blow_up() -> void:
	crashed.emit()


func _strike_now(attack: int, _index: int) -> void:
	match attack:
		Attack.FLOOR:
			_electrify()
		Attack.ORBS:
			_let_go()
		Attack.COILS:
			_discharge()


## All of the floor, wall to wall.
func _electrify() -> void:
	var area := Rect2(arena_left, floor_y, arena_right - arena_left, 0.5)
	_hazard(ArclightFloor.new(area, v("floor_warn"), v("floor_active"), v("floor_damage"), look().tone("energy"), target,
		global_position.x))


## One ball to each height, the speeds dealt among them anew every time.
func _let_go() -> void:
	var paces := [0, 1, 2]
	paces.shuffle()
	var lanes: Array[String] = ["orbs_low", "orbs_mid", "orbs_high"]
	var end := arena_right if visual.facing > 0.0 else arena_left
	for index in lanes.size():
		_hazard(ArclightOrb.new(_ball_at(index), end, floor_y + v(lanes[index]), v("orbs_settle"),
			v("orbs_speed") + v("orbs_speed_step") * paces[index], v("orbs_radius"), v("orbs_damage"), look().tone("energy")))


## The coil over Hope and `coils_extra` more, none next to it so there is always a way out.
func _discharge() -> void:
	var aimed := _roof.over(target.global_position.x)
	var others := range(_roof.spots.size()).filter(func(index: int) -> bool: return absi(index - aimed) > 1)
	others.shuffle()
	for index: int in [aimed] + others.slice(0, int(v("coils_extra"))):
		var tip := _roof.tip(index)
		# The stretches all but touch: no spot between two coils is safe from both.
		var width := _roof.span - 0.2
		var area := Rect2(tip.x - width / 2.0, floor_y, width, tip.y - floor_y)
		_hazard(CoilDischarge.new(area, v("coils_warn"), v("coils_active"), v("coils_damage"), look().tone("energy"), target))
		_roof.light(index, v("coils_warn"))


func _orbs_out() -> bool:
	return _hazards.any(func(node: Variant) -> bool: return is_instance_valid(node) and node is ArclightOrb)


## The middle of the arena, or off to the far side of Hope if she is there.
func _middle() -> Vector3:
	var x := (arena_left + arena_right) / 2.0
	var hope := target.global_position.x
	if absf(hope - x) < CLEAR:
		x -= ASIDE if hope >= x else -ASIDE
	return Vector3(x, floor_y, 0)


func _ball_at(index: int) -> Vector3:
	var at := _look().ball_at(index)
	return Vector3(at.x, at.y, 0)
