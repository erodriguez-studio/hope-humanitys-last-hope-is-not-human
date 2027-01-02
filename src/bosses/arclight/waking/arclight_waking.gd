class_name ArclightWaking
extends RefCounted
## How ARCLIGHT comes to life in its stage: unplugged on its knees in the dark, it stirs, gets to its feet,
## lifts its hands and lights the coils of the roof one after another. They all go off at once, and the hall has
## current again. Times are shares of `arrival_time`.

const STIRS: Array[float] = [0.03, 0.08]
const RISES := Vector2(0.12, 0.42)
const RAISES := Vector2(0.4, 0.5)
## From the first coil to the last.
const LIGHTS := Vector2(0.5, 0.76)
const SURGE := 0.86
## Its feet coming down as it gets up.
const STEPS: Array[float] = [0.21, 0.38]
## What the coils give the room before they go off, and how far over its light the flash takes it.
const TRICKLE := 0.3
const FLASH := 0.55
## How long the flash lasts.
const FADES := 0.1

var _boss: ArclightVisual
var _roof: ArclightRoof
var _share := 0.0
var _seconds: float


func _init(boss: ArclightVisual, roof: ArclightRoof) -> void:
	_boss = boss
	_roof = roof
	_seconds = boss.v("arrival_time")


## Takes it to `share` of its waking. Returns whether the coils went off on the way.
func advance(share: float) -> bool:
	var before := _share
	_share = share
	_boss.waking = share
	_boss.dim(_glow(share))
	var passed := func(at: float) -> bool: return before < at and share >= at
	for at in STIRS:
		if passed.call(at):
			_boss.stir()
	for at in STEPS:
		if passed.call(at):
			_boss.sound("step")
	if passed.call(SURGE - ArclightVisual.ArclightSound.seconds("floor_charge") / _seconds):
		_boss.sound("floor_charge")
	for index in _roof.spots.size():
		var at := lit_at(index)
		if passed.call(at):
			# All of them are due at the same moment.
			_roof.light(_order(index), (SURGE - share) * _seconds)
			if index % 2 == 0:
				_boss.sound("coil_charge")
	if not passed.call(SURGE):
		return false
	_boss.sound("coil_strike")
	_boss.sound("floor_burn")
	return true


## How much current the hall has: what the lit coils leak, the flash as they go off and, from then on, all.
func power() -> float:
	if _share < SURGE:
		var lit := 0.0
		for index in _roof.spots.size():
			lit += smoothstep(lit_at(index), lit_at(index) + 0.03, _share)
		return TRICKLE * lit / _roof.spots.size()
	return 1.0 + FLASH * (1.0 - smoothstep(SURGE, SURGE + FADES, _share))


func lit_at(index: int) -> float:
	return lerpf(LIGHTS.x, LIGHTS.y, float(index) / maxf(_roof.spots.size() - 1, 1))


## The one over it first and from there to the far end.
func _order(index: int) -> int:
	var by_distance := range(_roof.spots.size())
	var x := _boss.global_position.x
	by_distance.sort_custom(func(a: int, b: int) -> bool: return absf(_roof.spots[a] - x) < absf(_roof.spots[b] - x))
	return by_distance[index]


## Its own lights: out, two sparks of life, and then they catch as it gets up.
func _glow(share: float) -> float:
	for at in STIRS:
		if share >= at and share < at + 0.02:
			return 0.9
	if share < RISES.x:
		return 0.03
	var on := smoothstep(RISES.x, RISES.y, share)
	return on if on > 0.7 or sin(share * 290.0) * sin(share * 177.0) < 0.35 else on * 0.25
