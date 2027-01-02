extends Node3D
## What a ball of web that misses Hope leaves where it lands: a lump of silk held off the wall or the floor by
## taut threads, standing out of it because walls are seen edge on. It stays a while, its threads snap one by
## one and it is gone. Harmless, looks only.

const SilkSpinner := preload("res://src/shared/rendering/silk/silk_spinner.gd")
const SilkPaint := preload("res://src/shared/rendering/silk/silk_paint.gd")
const SEED := 11
## Seconds it takes to splash open, its threads to snap and the last ones to draw back.
const OPENING := 0.14
const SNAPPING := 0.7
const FALLING := 0.3
## Metres from its middle to its farthest thread, and how far it stands out.
const REACH := 1.0
const HEIGHT := 0.42
const ARMS := 13
## How far its threads drop as they snap, in the shader's measure; off a wall only, down which they slide.
const DROP := 5.0

## Kept from one to the next.
static var _mesh: ArrayMesh

var _web := MeshInstance3D.new()
var _paint: SilkPaint
var _stay: float
var _dice := RandomNumberGenerator.new()
var _surfaces: Array[SilkSpinner.Surface] = []


## Stuck where the surface faces `normal`, for `stay` seconds before it starts to give.
func _init(normal: Vector3, stay: float) -> void:
	_stay = stay
	if _mesh == null:
		_mesh = _weave()
	_web.mesh = _mesh
	_web.custom_aabb = AABB(Vector3(-1.3, -1.8, -0.2), Vector3(2.6, 3.1, 1.0))
	_paint = SilkPaint.new(_web)
	_paint.tell("spread", SNAPPING)
	var level := absf(normal.y) > 0.5
	_paint.tell("drop", 0.0 if level else DROP)
	# +Z out of the surface.
	basis = Basis.looking_at(-normal, Vector3.BACK if level else Vector3.UP) * Basis(Vector3.BACK, randf_range(-0.5, 0.5))
	add_child(_web)
	pose(0.0)


## `age` seconds after it landed. False once nothing is left.
func pose(age: float) -> bool:
	var open := clampf(age / OPENING, 0.0, 1.0)
	_paint.tell("reveal", lerpf(0.35, 1.0, open))
	_paint.tell("tear", age - _stay if age > _stay else -1.0)
	# Flattened as it lands, then it springs out.
	var spring := sin(open * PI)
	_web.scale = Vector3(lerpf(0.45, 1.0, open) + 0.15 * spring, lerpf(0.45, 1.0, open) + 0.15 * spring, lerpf(0.3, 1.0, open * open))
	return age < _stay + SNAPPING + FALLING


func _weave() -> ArrayMesh:
	_dice.seed = SEED
	for part in 3:
		_surfaces.append(SilkSpinner.Surface.new())
	var turns := PackedFloat32Array()
	var reaches := PackedFloat32Array()
	for arm in ARMS:
		turns.append(TAU * (arm + _dice.randf_range(-0.32, 0.32)) / ARMS)
		reaches.append(REACH * _dice.randf_range(0.55, 1.0))
		_arm(turns[arm], reaches[arm])
	# The web between each arm and the next, in broken turns that sag toward the middle.
	for arm in ARMS:
		var next := (arm + 1) % ARMS
		var far := turns[next] + (TAU if next == 0 else 0.0)
		for ring in 4:
			if _dice.randf() < 0.18:
				continue
			var share := 0.25 + ring * 0.19 + _dice.randf_range(-0.05, 0.05)
			var spots: Array[SilkSpinner.Spot] = []
			for step in 7:
				var across := step / 6.0
				var out := lerpf(reaches[arm], reaches[next], across) * share * (1.0 - 0.2 * sin(across * PI))
				spots.append(_over(lerpf(turns[arm], far, across), out, lerpf(reaches[arm], reaches[next], across)))
			_thread(spots, _dice.randf_range(0.004, 0.007), 1)
	_lump()
	_film()
	return SilkSpinner.commit(_surfaces, false)


## From the lump down to the surface, thick where it sticks, with a splayed foot.
func _arm(turn: float, reach: float) -> void:
	var bend := _dice.randf_range(-0.15, 0.15)
	var spots: Array[SilkSpinner.Spot] = []
	var radii := PackedFloat32Array()
	for step in 12:
		var share := step / 11.0
		spots.append(_over(turn + bend * share * share, lerpf(0.04, reach, share), reach))
		radii.append(lerpf(0.009, 0.024, pow(absf(share * 2.0 - 1.0), 2.0)) * (0.35 if step == 11 else 1.0))
	SilkSpinner.thread(_surfaces[0], spots, radii, _dice.randf())
	for toe: float in [-1.0, 1.0]:
		spots = []
		radii = PackedFloat32Array()
		var long := _dice.randf_range(0.08, 0.17)
		var way := turn + bend + toe * _dice.randf_range(0.5, 1.0)
		var from := Vector3(cos(turn + bend), sin(turn + bend), 0) * reach * 0.93
		for step in 4:
			var share := step / 3.0
			spots.append(_spot(from + Vector3(cos(way), sin(way), 0) * long * share + Vector3(0, 0, 0.012)))
			radii.append(lerpf(0.015, 0.003, share))
		SilkSpinner.thread(_surfaces[0], spots, radii, _dice.randf())


## The silk of the ball itself, wound on itself every way.
func _lump() -> void:
	var middle := Vector3(0, 0, HEIGHT * 0.55)
	for index in 16:
		var axis := Vector3(_dice.randf_range(-1, 1), _dice.randf_range(-1, 1), _dice.randf_range(-1, 1)).normalized()
		var side := axis.cross(Vector3.UP if absf(axis.y) < 0.9 else Vector3.RIGHT).normalized()
		var other := axis.cross(side)
		var start := _dice.randf() * TAU
		var sweep := _dice.randf_range(2.4, 4.4)
		var wide := _dice.randf_range(0.1, 0.19)
		var spots: Array[SilkSpinner.Spot] = []
		for step in 14:
			var turn := start + sweep * step / 13.0
			var at := (side * cos(turn) + other * sin(turn) + axis * 0.5 * sin(turn * 0.7 + index)) * wide
			at = middle + at * Vector3(1.15, 1.15, 0.95)
			at.z = maxf(at.z, 0.015)
			spots.append(_spot(at))
		_thread(spots, _dice.randf_range(0.011, 0.02) if index % 3 > 0 else 0.007, 0 if index % 3 > 0 else 1)


## Torn film over it all, thinning out to its edge.
func _film() -> void:
	var columns := 13
	var size := REACH * 1.5
	var spots: Array[SilkSpinner.Spot] = []
	for row in columns:
		for column in columns:
			var at := Vector2(column, row) / (columns - 1.0) - Vector2(0.5, 0.5)
			spots.append(_over(at.angle(), at.length() * size, REACH * 0.85))
	SilkSpinner.film(_surfaces[2], spots, columns, Vector2(size, size), 0.2, false)


## On the tent its threads draw, `out` from its middle toward `turn`, where it meets the surface at `reach`.
func _over(turn: float, out: float, reach: float) -> SilkSpinner.Spot:
	var fall := pow(maxf(1.0 - out / reach, 0.0), 2.0)
	return _spot(Vector3(cos(turn) * out, sin(turn) * out, 0.012 + HEIGHT * 0.9 * fall))


func _spot(at: Vector3) -> SilkSpinner.Spot:
	var spot := SilkSpinner.Spot.new()
	spot.at = at
	return spot


func _thread(spots: Array[SilkSpinner.Spot], thick: float, part: int) -> void:
	var radii := PackedFloat32Array()
	for index in spots.size():
		var share := float(index) / (spots.size() - 1)
		radii.append(thick * lerpf(0.3, 1.0, minf(minf(share, 1.0 - share) * 6.0, 1.0)))
	SilkSpinner.thread(_surfaces[part], spots, radii, _dice.randf())
