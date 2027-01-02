class_name ArclightAnimator
extends RefCounted
## Poses of ARCLIGHT. Each state only says where its body, its feet and its hands want to be: springs take
## them there with its weight, its coils trail behind and its limbs are solved to reach.

const Spring := preload("res://src/bosses/shared/animation/spring.gd")
const Limbs := preload("arclight_limbs.gd")
## How low it carries its hips at rest.
const SINK := -0.13
## Yaws its head goes through as it looks about.
const LOOKS: Array[float] = [0.0, 0.5, 0.18, -0.35, 0.0, -0.1]
## How low its hips go as it drives its hands into the floor, and as its knees give way.
const SLAM := -1.3
const KNEEL := -1.4
## Seconds into its death when its current fails, when it is on its knees, when it starts to topple and
## when it hits the floor.
const FAILS := 1.5
const KNEELS := 1.9
const TOPPLES := 1.95
const FALLEN := 2.5

var _hips := Spring.new(230.0, 20.0)
var _turn := Spring.new(210.0, 19.0)
var _torso := Spring.new(210.0, 17.0)
var _head := Spring.new(190.0, 17.0)
var _whip := Spring.new(260.0, 9.0)
var _arms: Array[Spring] = [Spring.new(260.0, 19.0), Spring.new(260.0, 19.0)]
var _feet: Array[Spring] = [Spring.new(320.0, 32.0), Spring.new(320.0, 32.0)]
## Strides walked and how much of the walk shows, 0 to 1.
var _walked := 0.0
var _walk := 0.0
var _started := false
## The attack's clock the last time it was posed, for the jolts of what happened since.
var _before := 0.0

## What the state under way asks for. An arm is (swing, bend, out to the side); a toe, how much it points down.
var _at := Vector3.ZERO
var _way := Vector3.ZERO
var _tilt := Vector3.ZERO
var _look := Vector3.ZERO
var _arm: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _ankle: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
var _toe: Array[float] = [0.0, 0.0]
var _bend := Vector3.ZERO
## How planted its hands are on the floor, 0 to 1, and where.
var _grip := 0.0
var _hands: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]


## Strides walked so far, for its steps to be heard.
func walked() -> float:
	return _walked


## Its weight hits the floor.
func land() -> void:
	_hips.speed += Vector3(0, -7.5, 0)
	_torso.speed += Vector3(4.5, 0, 0)
	_whip.speed += Vector3(8.0, 0, 0)
	for arm in _arms:
		arm.speed += Vector3(-3.0, -5.0, 0)


## The next pose is taken at once, with nothing to chase.
func restart() -> void:
	_started = false


func jolt() -> void:
	_hips.speed += Vector3(0.6, 2.2, 0)
	_torso.speed += Vector3(-5.0, 2.5, 1.5)
	_head.speed += Vector3(-7.0, 4.0, 0)
	_whip.speed += Vector3(9.0, 0, 4.0)


func pose(boss: ArclightVisual, delta: float) -> void:
	_rest(boss.time if boss.state == EnemyVisual.State.IDLE else 0.0)
	var along := Vector3(boss.facing, 0, 0).rotated(Vector3.UP, -boss.rotation.y)
	var walking := boss.state == EnemyVisual.State.MOVE and boss.leap < 0.0
	if delta > 0.0:
		_walk = move_toward(_walk, 1.0 if walking else 0.0, delta * 7.0)
	else:
		# Without a clock, as a hologram, the time it is given is what walks it.
		_walk = 1.0 if walking else 0.0
	_step(boss, delta, along, walking)
	if boss.waking >= 0.0:
		_wake(boss)
	elif boss.leap >= 0.0:
		_leap(boss.leap, along)
	elif boss.state == EnemyVisual.State.ATTACK:
		match boss.attack:
			Arclight.Attack.FLOOR:
				_slam(boss)
			Arclight.Attack.ORBS:
				_throw(boss)
			Arclight.Attack.COILS:
				_call(boss)
	elif boss.state == EnemyVisual.State.DEATH:
		_die(boss)
	_before = boss.time
	_pivot(boss)
	_settle(boss, delta, along)
	boss.palette.set_alert(boss.wind())


## Breathing, its weight going from one leg to the other and its eye about the room. Now and then it lifts a
## hand and watches the current jump between its fingers.
func _rest(t: float) -> void:
	var breath := sin(t * 2.1)
	var lean := clampf(sin(t * 0.62) * 2.2, -1.0, 1.0)
	var idle := smoothstep(3.0, 3.6, fposmod(t, 8.0)) * (1.0 - smoothstep(5.0, 5.6, fposmod(t, 8.0)))
	_at = Vector3(lean * 0.075, SINK + breath * 0.02 - absf(lean) * 0.02, 0)
	_way = Vector3(0, lean * 0.06, lean * 0.03)
	_tilt = Vector3(0.07 + breath * 0.022, -lean * 0.07 + idle * 0.12, -lean * 0.045)
	_look = Vector3(0.02 - breath * 0.012, LOOKS[int(t / 1.6) % LOOKS.size()], 0).lerp(Vector3(0.28, 0.42, 0), idle)
	for index in 2:
		var side := Limbs.side(index)
		_arm[index] = Vector3(-0.1 + breath * 0.03, -0.5 - breath * 0.05, side * (0.17 + breath * 0.02))
		_ankle[index] = Limbs.STAND * Vector3(side, 1, 1) + Vector3(0, 0, -side * 0.1)
		_toe[index] = 0.0
	_arm[1] = _arm[1].lerp(Vector3(-0.55, -1.55, 0.12), idle)
	_bend = Vector3.ZERO
	_grip = 0.0


## A heavy walk: hips falling onto each foot, shoulders turning against them and arms swinging.
func _step(boss: ArclightVisual, delta: float, along: Vector3, walking: bool) -> void:
	var pace := Limbs.cadence(boss.v("walk_speed") / boss.v("size"))
	if delta <= 0.0:
		_walked = boss.time * pace
	elif walking:
		_walked += pace * delta
	if _walk <= 0.0:
		return
	var beat := _walked * TAU
	for index in 2:
		var spot := Limbs.stride(_walked + index * 0.5, along)
		_ankle[index] = _ankle[index].lerp(Limbs.STAND * Vector3(Limbs.side(index) * 0.72, 1, 1)
			+ Vector3(spot.x, spot.y, spot.z), _walk)
		_toe[index] = spot.w * _walk
		var swing := cos(beat + index * PI)
		_arm[index] = _arm[index].lerp(Vector3(-0.12 + swing * 0.5, -0.62 + swing * 0.28, Limbs.side(index) * 0.13), _walk)
	_at = _at.lerp(Vector3(-sin(beat) * 0.06, SINK - 0.13 - cos(beat * 2.0) * 0.055, 0.08), _walk)
	_way = _way.lerp(Vector3(0.03, cos(beat) * 0.14, -sin(beat) * 0.045), _walk)
	_tilt = _tilt.lerp(Vector3(0.13 - cos(beat * 2.0) * 0.03, -cos(beat) * 0.3, sin(beat) * 0.07), _walk)
	_look = _look.lerp(Vector3(-0.08, cos(beat) * 0.14, 0), _walk)


## Slumped on its knees with its knuckles on the floor; it pushes itself up onto a foot, stands, lifts both
## hands to the roof and tears the current down into the hall.
func _wake(boss: ArclightVisual) -> void:
	var s := boss.waking
	var rises := ArclightWaking.RISES
	var middle := lerpf(rises.x, rises.y, 0.45)
	var push := smoothstep(rises.x, middle, s)
	var stand := smoothstep(lerpf(rises.x, rises.y, 0.3), rises.y, s)
	var surge := ArclightWaking.SURGE
	var up := smoothstep(ArclightWaking.RAISES.x, ArclightWaking.RAISES.y, s) * (1.0 - smoothstep(surge + 0.05, 1.0, s))
	var pull := smoothstep(surge - 0.015, surge + 0.01, s) * (1.0 - smoothstep(surge + 0.05, surge + 0.11, s))
	var load := smoothstep(ArclightWaking.LIGHTS.x, surge, s) * (1.0 - pull) * up
	_at = Vector3(0, KNEEL, 0.36).lerp(_at, stand) + Vector3(0, 0.1 * up - 0.34 * pull, -0.1 * up)
	_way = Vector3(0.1, 0, 0).lerp(_way, stand) + Vector3(-0.06 * up, 0, 0)
	_tilt = Vector3(lerpf(0.78, 0.6, push), 0, 0.07 * (1.0 - push)).lerp(_tilt, stand) + Vector3(-0.34 * up + 0.5 * pull, 0, 0)
	_look = Vector3(lerpf(0.62, -0.3, push), 0, 0.12 * (1.0 - push)).lerp(Vector3(0.02, 0, 0), stand) + Vector3(-0.46 * up + 0.3 * pull, 0, 0)
	_grip = 1.0 - smoothstep(rises.x, middle, s)
	for index in 2:
		var side := Limbs.side(index)
		_hands[index] = Vector3(side * 0.5, 0.05, 1.22)
		var hang := Vector3(-0.5, -0.5, side * 0.12)
		_arm[index] = hang.lerp(_arm[index], stand) + Vector3(-2.7 * up + 1.1 * pull, 0.28 * up - 0.95 * pull, -side * 0.5 * up)
		# The far foot comes forward first; the other one pushes and follows.
		var knelt := Vector3(side * 0.42, 0.34, -0.66)
		var spot := knelt
		if index == 0:
			spot = knelt.lerp(Vector3(side * 0.5, Limbs.STAND.y, 0.5), push) + Vector3(0, sin(push * PI) * 0.16, 0)
		_ankle[index] = spot.lerp(_ankle[index] + Vector3(side * 0.12 * up, 0, 0), stand)
		_toe[index] = 1.3 * (1.0 - (push if index == 0 else stand))
	_shake(boss.time, 0.03 * load)


## Springing off at 0, legs gathered in flight and reaching down to land at 1.
func _leap(share: float, along: Vector3) -> void:
	var tuck := pow(sin(share * PI), 0.8)
	var fall := smoothstep(0.35, 0.95, share)
	_at = Vector3(0, SINK + 0.1, 0)
	_way = Vector3(lerpf(0.2, -0.12, fall), 0, 0)
	_tilt = Vector3(lerpf(0.42, -0.05, fall) + tuck * 0.12, 0, 0)
	_look = Vector3(lerpf(-0.25, 0.3, fall), 0, 0)
	for index in 2:
		var side := Limbs.side(index)
		_ankle[index] = Limbs.STAND * Vector3(side * 0.85, 1, 1) + along * lerpf(-0.45, 0.2, fall) \
			+ Vector3(0, tuck * (0.95 if index == 0 else 0.6), 0)
		_toe[index] = lerpf(0.75, 0.1, fall)
		_arm[index] = Vector3(lerpf(0.75, -0.75, fall), -0.55 - tuck * 0.3, side * (0.25 + fall * 0.5))


## Rears up, drives both hands into the floor and stays planted, shaking harder and harder until the whole
## floor goes off under it.
func _slam(boss: ArclightVisual) -> void:
	var t := boss.time
	var hit := boss.windup()
	var burst := hit + boss.v("floor_warn")
	var over := burst + boss.v("floor_active")
	var rear := smoothstep(0.0, hit * 0.6, t) * (1.0 - smoothstep(hit * 0.7, hit * 0.95, t))
	var down := smoothstep(hit * 0.7, hit, t) * (1.0 - smoothstep(over - 0.05, boss.length(), t))
	var kneel := smoothstep(hit * 0.25, hit, t) * (1.0 - smoothstep(over, boss.length(), t))
	var load := smoothstep(hit, burst, t) if t < burst else 1.0 - smoothstep(over - 0.3, over, t)
	_at = Vector3(0, SINK + 0.16 * rear + (SLAM - SINK) * down, -0.28 * rear + 0.12 * down)
	_way = Vector3(-0.12 * rear + 0.2 * down, 0, 0)
	_tilt = Vector3(0.07 - 0.5 * rear + 0.8 * down, 0, 0)
	_look = Vector3(-0.3 * rear - 0.72 * down, 0, 0)
	_grip = down
	for index in 2:
		var side := Limbs.side(index)
		_arm[index] = Vector3(-0.1 - 2.75 * rear, -0.5 - 0.35 * rear, side * lerpf(0.17, -0.18, rear))
		_hands[index] = Vector3(side * 0.62, 0.03, 1.12)
		# Down on one knee: a foot ahead and the other behind, on its toe.
		var spot := Vector3(-0.62, 0, 0.42) if index == 0 else Vector3(0.52, 0, -0.72)
		_ankle[index] = _ankle[index].lerp(spot + Vector3.UP * Limbs.STAND.y, kneel)
		_toe[index] = 0.0 if index == 0 else 0.85 * kneel
	_shake(t, (0.012 + 0.03 * load) * down + 0.012 * rear)
	if _passed(t, hit):
		_torso.speed += Vector3(3.0, 0, 0)
		_whip.speed += Vector3(11.0, 0, 0)
	if _passed(t, burst):
		_hips.speed += Vector3(0, 3.2, -1.5)
		_torso.speed += Vector3(-4.0, 0, 0)
		_whip.speed += Vector3(-9.0, 0, 0)


## Leans back as the balls grow over its coils and whips forward to let them go.
func _throw(boss: ArclightVisual) -> void:
	var t := boss.time
	var out := boss.windup()
	var draw := smoothstep(0.0, out * 0.75, t) * (1.0 - smoothstep(out * 0.82, out, t))
	var thrown := smoothstep(out * 0.82, out + 0.05, t) * (1.0 - smoothstep(out + 0.4, boss.length(), t))
	_at = Vector3(0, SINK - 0.24 * draw - 0.26 * thrown, -0.3 * draw + 0.42 * thrown)
	_way = Vector3(-0.1 * draw + 0.14 * thrown, 0, 0)
	_tilt = Vector3(0.07 - 0.5 * draw + 0.72 * thrown, 0.0, 0)
	_look = Vector3(0.34 * draw - 0.5 * thrown, 0, 0)
	for index in 2:
		var side := Limbs.side(index)
		_arm[index] = Vector3(-0.1 + 0.95 * draw - 1.3 * thrown, -0.5 - 0.35 * draw + 0.2 * thrown,
			side * (0.17 + 0.5 * draw + 0.28 * thrown))
		_ankle[index] += Vector3(0, 0, side * (-0.34 * draw - 0.5 * thrown))
	_bend = Vector3(-0.22 * draw + 0.55 * thrown, 0, 0)
	_shake(t, 0.02 * draw)
	if _passed(t, out):
		_whip.speed += Vector3(7.0, 0, 0)


## Raises both hands to the roof and, each time a coil it lit is ready, tears the lightning down.
func _call(boss: ArclightVisual) -> void:
	var t := boss.time
	var pull := 0.0
	var last := 0.0
	for at in boss.strike_times():
		last = at + boss.v("coils_warn")
		pull = maxf(pull, smoothstep(last - 0.05, last + 0.04, t) * (1.0 - smoothstep(last + 0.12, last + 0.36, t)))
		if _passed(t, last):
			_hips.speed += Vector3(0, -3.0, 0)
			_whip.speed += Vector3(6.0, 0, 0)
	var up := smoothstep(0.0, boss.windup() * 0.8, t) * (1.0 - smoothstep(last + 0.3, boss.length(), t))
	_at = Vector3(0, SINK + 0.07 * up - 0.3 * pull, -0.06 * up)
	_way = Vector3(-0.05 * up, 0, 0)
	_tilt = Vector3(0.07 - 0.3 * up + 0.36 * pull, sin(t * 1.9) * 0.08 * up, 0)
	_look = Vector3(-0.46 * up + 0.22 * pull, 0, 0)
	for index in 2:
		var side := Limbs.side(index)
		_arm[index] = Vector3(-0.1 - 2.7 * up + 0.9 * pull, -0.5 + 0.28 * up - 0.95 * pull, side * lerpf(0.17, -0.34, up))
		_ankle[index] += Vector3(side * 0.12, 0, -side * 0.14) * up
	_bend = Vector3(-0.1 * up + 0.2 * pull, 0, 0)
	_shake(t, 0.014 * up)


## It shorts out: fits that throw it about, an arm that goes dead, a coil that melts over, its current
## failing, its knees giving way and the fall.
func _die(boss: ArclightVisual) -> void:
	var t := boss.time
	var fit := (1.0 - smoothstep(FAILS - 0.15, FAILS + 0.1, t)) * (0.55 + 0.45 * _noise(floorf(t / 0.3), 9.0))
	var kick := floorf(t / 0.11)
	var limp := smoothstep(0.6, 0.85, t)
	var dead := smoothstep(FAILS, KNEELS, t)
	var falls := smoothstep(TOPPLES, FALLEN, t)
	_at = Vector3(_noise(kick, 1.0) * 0.12 * fit, lerpf(SINK - 0.18 + _noise(kick, 2.0) * 0.1 * fit, KNEEL, dead),
		lerpf(_noise(kick, 3.0) * 0.12 * fit, 0.86, dead))
	_way = Vector3(-0.12 * fit + 0.05 * dead, _noise(kick, 4.0) * 0.3 * fit, _noise(kick, 5.0) * 0.14 * fit)
	_tilt = Vector3(_noise(kick, 6.0) * 0.42 * fit - 0.1 * fit + 0.3 * dead - 0.2 * falls,
		_noise(kick, 7.0) * 0.5 * fit, _noise(kick, 8.0) * 0.3 * fit)
	_look = Vector3(_noise(kick, 10.0) * 0.55 * fit + 0.55 * dead, _noise(kick, 11.0) * 0.8 * fit, 0.2 * dead)
	for index in 2:
		var side := Limbs.side(index)
		var wild := Vector3(-0.5 + _noise(kick + index * 31.0, 12.0) * 1.2, -0.9 + _noise(kick, 13.0 + index) * 0.8,
			side * (0.4 + _noise(kick, 15.0 + index) * 0.35)) * fit
		var hang := Vector3(-0.1 - 0.5 * falls, -0.12 - 0.3 * falls, side * (0.08 + 0.3 * falls))
		_arm[index] = wild.lerp(hang, limp if index == 0 else dead)
		_ankle[index] = (_ankle[index]).lerp(Vector3(side * 0.5, 0.34, -0.16), dead)
		_toe[index] = 1.3 * dead


## Turning round, it picks its feet up one after the other.
func _pivot(boss: ArclightVisual) -> void:
	if absf(boss.heading) > 0.97 or boss.leap >= 0.0 or boss.state == EnemyVisual.State.DEATH:
		return
	var share := (boss.heading * boss.facing + 1.0) / 2.0
	_ankle[0].y += sin(clampf(share / 0.55, 0.0, 1.0) * PI) * 0.2
	_ankle[1].y += sin(clampf((share - 0.45) / 0.55, 0.0, 1.0) * PI) * 0.2
	_at.y -= 0.06


func _shake(t: float, size: float) -> void:
	_at += Vector3(sin(t * 71.0), sin(t * 83.0 + 1.0) * 0.5, 0) * size
	_tilt += Vector3(sin(t * 77.0 + 2.0), 0, sin(t * 67.0)) * size * 1.3


## Whether the attack's clock went past `at` since the last pose.
func _passed(t: float, at: float) -> bool:
	return _before < at and t >= at


## -1 to 1, always the same for the same pair.
func _noise(step: float, row: float) -> float:
	return fposmod(sin(step * 12.9898 + row * 78.233) * 43758.5453, 1.0) * 2.0 - 1.0


## Everything on its joints, each part trailing the one that carries it.
func _settle(boss: ArclightVisual, delta: float, along: Vector3) -> void:
	if not _started or delta <= 0.0:
		_started = true
		_hips.rest(_at)
		_turn.rest(_way)
		_torso.rest(_tilt)
		_head.rest(_look)
		_whip.rest(Vector3.ZERO)
		for index in 2:
			_arms[index].rest(_arm[index])
			_feet[index].rest(_ankle[index])
	var hips := boss.j["hips"]
	hips.position = Vector3(0, ArclightModel.HIPS, 0) + _hips.chase(_at, delta)
	hips.rotation = _turn.chase(_way, delta)
	boss.j["torso"].rotation = _torso.chase(_tilt, delta)
	boss.j["head"].rotation = _head.chase(_look - Vector3(_torso.speed.x * 0.025, 0, 0), delta)
	_bend_coils(boss, delta)
	var yaw := atan2(along.x, along.z) * 0.5 * _walk
	for index in 2:
		_plant(boss, index, delta, yaw)
		var arm := _arms[index].chase(_arm[index], delta)
		if _grip > 0.0:
			arm = arm.lerp(Limbs.hand(boss, index, _hands[index]), _grip)
		boss.j["arm%d" % index].basis = Limbs.turn(arm)
		boss.j["elbow%d" % index].basis = Basis(Vector3.RIGHT, arm.y)
	if boss.state == EnemyVisual.State.DEATH:
		_topple(boss, along)


## A foot goes straight to where the walk puts it; to any other place, it is picked up and set down.
func _plant(boss: ArclightVisual, index: int, delta: float, yaw: float) -> void:
	var foot := _feet[index]
	var spot := foot.chase(_ankle[index], delta).lerp(_ankle[index], _walk)
	if _walk <= 0.0 and boss.leap < 0.0 and boss.state != EnemyVisual.State.DEATH:
		spot.y += minf(Vector2(foot.speed.x, foot.speed.z).length() * 0.05, 0.14)
	var toe := _toe[index]
	# The sole turns on its toe or its heel, not through the floor.
	var raised := sin(toe) * Limbs.TOE if toe > 0.0 else -sin(toe) * Limbs.HEEL
	if boss.state != EnemyVisual.State.DEATH:
		spot.y += raised
	Limbs.stand(boss, index, spot, toe, yaw)


## Its coils sway after its back, swell as they charge and, in its death, one melts over.
func _bend_coils(boss: ArclightVisual, delta: float) -> void:
	_whip.chase(_bend - Vector3(_torso.speed.x * 0.05 + _hips.speed.z * 0.04, 0, _torso.speed.z * 0.05 - _hips.speed.x * 0.05), delta)
	var melt := boss.dying(0.5, 1.45)
	var swell := 1.0 + 0.1 * maxf(boss.charge(), 0.0) + 0.03 * boss.wind() * sin(boss.time * 47.0)
	for index in 2:
		var side := Limbs.side(index)
		var coil := boss.j["coil%d" % index]
		coil.rotation = Vector3(ArclightCoil.LEAN.x, 0, -side * ArclightCoil.LEAN.z) + _whip.value
		coil.scale = Vector3.ONE * ArclightCoil.SIZE * swell
		if melt > 0.0 and index == 0:
			coil.rotation += Vector3(-0.35, 0, -side * 0.95) * melt
			coil.scale *= Vector3(1.0 + 0.16 * melt, 1.0 - 0.3 * melt, 1.0 + 0.16 * melt)


## Down it goes, turning on its knees toward `topple`, faster and faster.
func _topple(boss: ArclightVisual, along: Vector3) -> void:
	var share := clampf((boss.time - TOPPLES) / (FALLEN - TOPPLES), 0.0, 1.0)
	var ahead := boss.topple * boss.facing
	# Onto its front it turns on its knees; onto its back, on its toes.
	var pivot := along * (0.95 if ahead > 0.0 else -0.5)
	var around := Basis(Vector3.UP, boss.rotation.y)
	var roll := around.inverse() * Basis(Vector3.BACK, -boss.topple * 1.4 * pow(share, 2.1)) * around
	boss.body.transform = Transform3D(roll, pivot - roll * pivot)
