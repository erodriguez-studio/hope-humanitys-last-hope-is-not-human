class_name RelayAnimator
extends RefCounted
## Poses of RELAY. Each state only says where its body wants to be: springs carry it there with its weight,
## its barrel and antennae trail behind, and its legs are solved to feet that stay planted.

const Spring := preload("res://src/bosses/shared/animation/spring.gd")
const RelayLegs := preload("relay_legs.gd")
const RelayMouth := preload("res://src/bosses/relay/model/relay_mouth.gd")
const RelayBay := preload("res://src/bosses/relay/model/relay_bay.gd")
## Extra crouch that keeps its body close to a wall.
const CLING := 0.14
## Height of its core once down.
const SLUMP := 0.56
## How far the mouth kicks back as it spits.
const KICK := 0.1
## How fast a front leg scrapes the floor before a charge, in radians a second.
const PAW := 21.0
## The gallop of the charge: strides a second, and how much longer they are than its walk's.
const GALLOP := 4.6
const BOUND := 1.5
## Seconds into its death when it tries to rise, when it gives out and when it lies still.
const RISING := 0.5
const FALLING := 1.0
const DOWN := 1.3

var _body := Spring.new(260.0, 20.0)
var _lean := Spring.new(240.0, 19.0)
var _tail := Spring.new(150.0, 11.0)
var _whip := Spring.new(420.0, 9.0)
var _dish := 0.0
## Strides walked and how much of the walk shows, 0 to 1.
var _walked := 0.0
var _walk := 0.0
var _started := false

## What the state under way asks for.
var _at := Vector3.ZERO
var _tilt := Vector3.ZERO
var _rear := 0.0
var _spin := 1.2
var _open := 0.0
var _feet: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO, Vector3.ZERO]


## Strides walked so far, for its steps to be heard.
func walked() -> float:
	return _walked


## Its weight hits the surface.
func land() -> void:
	_body.speed += Vector3(0, -5.0, 0)
	_tail.speed += Vector3(-5.0, 0, 0)
	_whip.speed += Vector3(9.0, 0, 0)


func pose(boss: RelayVisual, delta: float) -> void:
	_at = Vector3.ZERO
	_tilt = Vector3.ZERO
	_rear = 0.0
	_spin = 1.2
	_open = 0.0
	for index in 6:
		_feet[index] = RelayLegs.rest(index)
	var look := Vector3.ZERO
	var walking := boss.state == EnemyVisual.State.MOVE and boss.leap < 0.0
	_walk = move_toward(_walk, 1.0 if walking else 0.0, delta * 9.0)
	_stride(boss, delta, walking)
	if boss.leap >= 0.0:
		_jump(boss.leap)
	elif boss.state == EnemyVisual.State.IDLE:
		look = _rest_pose(boss.time)
	elif boss.state == EnemyVisual.State.ATTACK:
		match boss.attack:
			Relay.Attack.WEB:
				_web(boss)
			Relay.Attack.BROOD:
				look = _brood(boss)
			Relay.Attack.SWEEP:
				_sweep(boss)
			Relay.Attack.CHARGE:
				_charge(boss, delta)
	elif boss.state == EnemyVisual.State.DEATH:
		look = _die(boss)
	if boss.surface != Vector3.UP:
		_at.y -= CLING
	_settle(boss, delta)
	_face(boss, look)
	for index in 6:
		RelayLegs.stand(boss, index, _feet[index])
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		boss.j["hatch%d" % index].rotation.z = side * _open * RelayBay.OPEN
	# The pose is made on the floor, then turned onto its surface around the view axis.
	var turn := Basis(Vector3.UP, boss.rotation.y)
	var roll := Basis(Vector3.BACK, Vector3.UP.signed_angle_to(boss.surface, Vector3.BACK))
	boss.body.basis = turn.inverse() * roll * turn
	boss.palette.set_alert(boss.wind())


## Body, barrel, antennae and radar, each trailing the one before.
func _settle(boss: RelayVisual, delta: float) -> void:
	if not _started or delta <= 0.0:
		_started = true
		_body.rest(_at)
		_lean.rest(_tilt)
		_tail.rest(Vector3(_rear, 0, 0))
		_whip.rest(Vector3.ZERO)
	var before := _body.speed
	_body.chase(_at, delta)
	_lean.chase(_tilt, delta)
	var jolt := (_body.speed - before) * 0.02
	_tail.chase(Vector3(_rear - _body.speed.y * 0.05, -_lean.speed.y * 0.06, 0), delta)
	_whip.chase(Vector3(-_body.speed.z * 0.14 - jolt.y, 0, -_lean.speed.z * 0.1 - _body.speed.x * 0.12), delta)
	var core := boss.j["core"]
	core.position = Vector3(0, RelayModel.STAND, 0) + _body.value
	# It never sinks through what it stands on.
	core.position.y = maxf(core.position.y, SLUMP - 0.04)
	core.rotation = _lean.value
	boss.j["tail"].rotation = _tail.value
	for index in 2:
		var side := -1.0 if index == 0 else 1.0
		boss.j["antenna%d" % index].rotation = Vector3(
			clampf(_whip.value.x, -0.7, 0.7) + sin(boss.time * 2.7 + index * 2.0) * 0.04, 0,
			clampf(_whip.value.z, -0.6, 0.6) - side * 0.06)
	_dish += _spin * delta


## The gait: three feet swing while the other three hold, and the body rides over them.
func _stride(boss: RelayVisual, delta: float, walking: bool) -> void:
	if walking:
		_walked += RelayLegs.cadence(boss.pace / boss.v("size")) * delta
	if _walk <= 0.0:
		return
	var along := Vector3(boss.facing, 0, 0).rotated(Vector3.UP, -boss.rotation.y)
	for index in 6:
		_feet[index] += RelayLegs.stride(index, _walked, along) * _walk
	var beat := _walked * TAU
	_at += Vector3(sin(beat) * 0.05, -0.07 + cos(beat * 2.0) * 0.05, 0.05) * _walk
	_tilt += Vector3(0.07 + sin(beat * 2.0) * 0.035, cos(beat) * 0.05, sin(beat) * 0.06) * _walk
	_rear += 0.05 * _walk


## Springing off, legs tucked in flight and reaching out to land. `share` runs from 0 to 1.
func _jump(share: float) -> void:
	var tuck := sin(share * PI)
	_at.y = 0.1 * tuck
	_tilt.x = lerpf(-0.45, 0.3, share)
	_rear = lerpf(0.3, -0.2, share)
	for index in 6:
		_feet[index] = _feet[index] * (1.0 - tuck * 0.3) + Vector3(0, tuck * 0.5, -tuck * 0.25)


## Breathing, shifting its weight, tapping a foot now and then, and looking about. Returns where it looks.
func _rest_pose(t: float) -> Vector3:
	_at = Vector3(sin(t * 0.9) * 0.05, sin(t * 2.1) * 0.022, 0)
	_tilt = Vector3(sin(t * 1.3) * 0.015, sin(t * 0.7) * 0.03, sin(t * 0.9 + 0.5) * 0.035)
	_rear = sin(t * 2.1 - 0.7) * 0.035
	_spin = 0.5 + 1.4 * smoothstep(0.0, 0.6, sin(t * 1.1))
	var beat := t / 0.9
	var tapping := (int(beat) * 5 + 4) % 6
	var tap := clampf(fposmod(beat, 1.0) * 3.0, 0.0, 1.0)
	_feet[tapping].y += absf(sin(tap * TAU)) * 0.11
	# It fixes on one spot, then snaps to the next.
	var spot := floorf(t * 0.8)
	var turn := smoothstep(0.0, 0.18, t * 0.8 - spot)
	return Vector3(lerpf(sin(spot * 2.3), sin((spot + 1.0) * 2.3), turn) * 0.12,
		lerpf(sin(spot * 1.7), sin((spot + 1.0) * 1.7), turn) * 0.35, 0)


## It draws back with its front legs up and trembling, then throws itself forward as it spits.
func _web(boss: RelayVisual) -> void:
	var wind := boss.wind()
	var act := boss.act()
	var held := wind * (1.0 - act)
	var shake := sin(boss.time * 60.0) * 0.02 * held
	_at = Vector3(shake, -0.16 * held - 0.02 * act, -0.3 * held + 0.34 * act)
	_tilt = Vector3(-0.3 * held + 0.14 * act, 0, shake)
	_rear = 0.5 * held - 0.25 * act
	_spin = 1.2 + 9.0 * held
	for index: int in [4, 5]:
		_feet[index] += Vector3(RelayLegs.side(index) * 0.1, 0.42, 0.12) * held
	for index: int in [0, 1]:
		_feet[index].z -= 0.12 * wind


## It stands tall, throws its hatches open and shakes each one out, glancing back at it.
func _brood(boss: RelayVisual) -> Vector3:
	var wind := boss.wind()
	_at.y = 0.24 * wind
	_tilt.x = -0.1 * wind
	_rear = 0.14 * wind
	_open = wind
	var side := -signf(boss.facing)
	for index in 6:
		_feet[index] += RelayLegs.rest(index, 1.1) - RelayLegs.rest(index)
	for at in boss.strike_times():
		var since := boss.time - at + 0.1
		if since < 0.0 or since > 0.6:
			continue
		# A heave just before it drops out, and the recoil.
		var heave := sin(since / 0.6 * TAU) * (1.0 - since / 0.6) * wind
		_at.y -= 0.22 * heave
		_tilt.z += side * 0.16 * heave
		_rear -= 0.3 * heave
		_open += 0.18 * heave
	return Vector3(0.1, side * 0.5, 0) * wind


## Braced wide against the surface, its front lifting toward the beam, which shoves it back.
func _sweep(boss: RelayVisual) -> void:
	var wind := boss.wind()
	var act := boss.act()
	var shake := sin(boss.time * 70.0) * (0.008 + 0.012 * act) * wind
	_at = Vector3(shake, -0.1 * wind, (-0.16 * act - 0.1) * wind)
	_tilt = Vector3(-maxf(boss.pitch, 0.0) * 0.3 * wind if boss.fighting else 0.0,
		boss.heading * (PI / 2.0 - BossVisual.TURN) * 0.6 * wind, shake)
	_rear = (0.3 - 0.15 * act) * wind
	_spin = 1.2 + 16.0 * wind
	for index in 6:
		_feet[index] += (RelayLegs.rest(index, 1.14) - RelayLegs.rest(index)) * wind


## It sinks back on its hind legs scraping the floor with a front one, then gallops with its head low and its
## barrel streaming behind, and digs in with its front legs to stop.
func _charge(boss: RelayVisual, delta: float) -> void:
	var wind := boss.wind()
	var dug := boss.braking()
	var run := 1.0 - dug if boss.charging() else 0.0
	var coiled := wind if boss.time < boss.windup() else 0.0
	# Straight along the play plane.
	_tilt.y = boss.heading * (PI / 2.0 - BossVisual.TURN) * 0.8 * wind
	if coiled > 0.0:
		var shake := sin(boss.time * 64.0) * 0.016 * coiled
		_at += Vector3(shake, -0.3 * coiled, -0.34 * coiled)
		_tilt += Vector3(0.15 * coiled, 0, shake)
		_rear = 0.42 * coiled
		_spin = 1.2 + 14.0 * coiled
		# The front leg nearest the view paws.
		var paw := 4 if boss.facing > 0.0 else 5
		var beat := boss.time * PAW
		_feet[paw] += Vector3(0, maxf(sin(beat), 0.0) * 0.42, 0.1 + cos(beat) * 0.36) * coiled
	if run > 0.0:
		_walked += GALLOP * delta
		var along := Vector3(boss.facing, 0, 0).rotated(Vector3.UP, -boss.rotation.y)
		for index in 6:
			_feet[index] += RelayLegs.stride(index, _walked, along) * BOUND * run
		var beat := _walked * TAU * 2.0
		_at += Vector3(0, -0.24 + 0.09 * sin(beat), 0.2) * run
		_tilt += Vector3(0.17 + 0.07 * cos(beat), 0, sin(beat * 0.5) * 0.05) * run
		_rear = (0.16 + 0.1 * sin(beat)) * run
		_spin = 18.0
	if dug > 0.0:
		_at += Vector3(0, -0.2, -0.26) * dug
		_tilt.x -= 0.24 * dug
		_rear -= 0.3 * dug
		for index: int in [4, 5]:
			_feet[index] += Vector3(RelayLegs.side(index) * 0.12, 0, 0.34) * dug
		for index: int in [0, 1]:
			_feet[index].z += 0.16 * dug


## Its legs go one side first, it fights to stand again, and then they all give out. Returns where it looks.
func _die(boss: RelayVisual) -> Vector3:
	var t := boss.time
	var struck := smoothstep(0.0, 0.18, t) * (1.0 - smoothstep(RISING, RISING + 0.3, t))
	var rising := smoothstep(RISING, RISING + 0.3, t) * (1.0 - smoothstep(FALLING - 0.1, FALLING, t))
	var fall := smoothstep(FALLING - 0.1, DOWN - 0.1, t)
	var spasm := (1.0 - fall) * (struck + rising * 0.6)
	_at = Vector3(0.2 * struck, -0.3 * struck + 0.1 * rising + (SLUMP - RelayModel.STAND) * fall, -0.1 * struck)
	_tilt = Vector3(0.1 * struck - 0.28 * rising + 0.06 * fall, 0.1 * struck, -0.26 * struck + 0.1 * rising + 0.13 * fall)
	_tilt += Vector3(sin(t * 47.0), 0, sin(t * 39.0)) * 0.05 * spasm
	_rear = 0.25 * rising - 0.16 * fall
	_open = clampf(rising * 0.3 * absf(sin(t * 21.0)) + fall * 0.55, 0.0, 1.0)
	_spin = lerpf(15.0, 0.0, smoothstep(0.2, DOWN, t))
	for index in 6:
		_feet[index] = RelayLegs.rest(index, 1.0 + fall * 0.24)
		_feet[index] += Vector3(RelayLegs.side(index) * 0.1, absf(sin(t * 19.0 + index * 1.9)) * 0.16, 0) * spasm
	for cue in 4:
		if boss.once(cue, [0.05, 0.45, FALLING, DOWN][cue]):
			boss.pop([Vector3(0.4, 1.1, 0.5), Vector3(-0.3, 1.3, -0.3), Vector3(0.3, 0.8, 0.9), Vector3(0, 0.5, 0)][cue], 0.7)
			if cue == 3:
				land()
	# Its lights fail as it goes down.
	boss.palette.set_power(lerpf(absf(sin(t * 34.0)), 0.25, fall))
	return Vector3(-0.5 * rising - 0.25 * fall, 0.3 * struck, 0)


## The head, which stays on its mark whatever its body does, its mouth and the light in it.
func _face(boss: RelayVisual, look: Vector3) -> void:
	var head := boss.j["head"]
	var mouth := boss.j["mouth"]
	var charge := boss.j["charge"]
	var dish := boss.j["dish"]
	var wind := boss.wind()
	var act := boss.act()
	head.rotation = look
	if boss.state != EnemyVisual.State.DEATH:
		head.rotation -= Vector3(_lean.value.x, _lean.value.y, 0) * 0.8
		boss.palette.set_power(1.0)
	mouth.position.z = RelayMouth.AT.z
	charge.visible = false
	dish.rotation = Vector3(0, _dish, 0)
	if boss.state == EnemyVisual.State.DEATH:
		dish.rotation.x = smoothstep(FALLING, DOWN, boss.time) * 0.45
	if boss.state != EnemyVisual.State.ATTACK or boss.attack in [Relay.Attack.BROOD, Relay.Attack.CHARGE]:
		return
	var sweeping := boss.attack == Relay.Attack.SWEEP
	var pitch := boss.pitch
	if not boss.fighting:
		var share := (boss.time - boss.windup() - boss.v("sweep_warn")) / boss.v("sweep_time") if sweeping else 0.0
		pitch = lerpf(-0.3, -0.62, clampf(share, 0.0, 1.0)) if sweeping else 0.0
	# Turned into the play plane, its mouth on what it spits at or its eye on what it burns.
	var aimed := Vector3(-pitch, boss.heading * (PI / 2.0 - BossVisual.TURN), 0) - Vector3(_lean.value.x, _lean.value.y, 0)
	head.rotation = head.rotation.lerp(aimed, wind)
	if sweeping:
		return
	# Light gathers in it until it spits.
	var lit := wind * (1.0 - act)
	mouth.position.z -= KICK * act
	charge.visible = lit > 0.05
	charge.scale = Vector3.ONE * maxf(lit * (0.95 + sin(boss.time * 30.0) * 0.15), 0.05)
