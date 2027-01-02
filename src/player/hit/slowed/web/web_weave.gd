extends RefCounted
## The tangle a burst ball of web leaves on Hope: threads wound askew round her legs and from one to the other,
## down from her waist and out to the floor, loose ends, and torn film where it is thickest. None closes into a
## ring: a ring reads as a shackle. Given as she stands straight, as `WebBones` is.

const SilkSpinner := preload("res://src/shared/rendering/silk/silk_spinner.gd")
const WebBones := preload("web_bones.gd")
const Bone := WebBones.Bone

## In the order `SilkPaint` dresses them.
enum Part { THICK, THIN, FILM }

## Her leg from the boot up: height, half width, half depth and how far forward its middle is.
const LEG: Array[Vector4] = [Vector4(0.06, 0.08, 0.12, 0.03), Vector4(0.16, 0.082, 0.095, 0.0),
	Vector4(0.24, 0.072, 0.085, 0.008), Vector4(0.36, 0.084, 0.092, 0.01), Vector4(0.48, 0.096, 0.1, 0.008),
	Vector4(0.6, 0.09, 0.112, 0.03), Vector4(0.69, 0.102, 0.104, 0.006), Vector4(0.8, 0.108, 0.108, 0.004),
	Vector4(0.9, 0.122, 0.118, 0.006), Vector4(1.02, 0.12, 0.118, 0.004)]
## Half her width and depth at the belt.
const WAIST := Vector2(0.18, 0.16)
## Half the height over which a joint hands the web to the next.
const BEND := 0.05
const SEED := 7
## Everything above this hangs from her hips.
const HIPS := 1.03

var _dice := RandomNumberGenerator.new()
var _surfaces: Array[SilkSpinner.Surface] = []


## Its surfaces are those of `Part`.
static func make() -> ArrayMesh:
	return new()._weave()


func _weave() -> ArrayMesh:
	_dice.seed = SEED
	for part in Part.size():
		_surfaces.append(SilkSpinner.Surface.new())
	for side: float in [-1.0, 1.0]:
		for index in 7:
			_wind(side, lerpf(0.26, 0.9, index / 6.0), _dice.randf_range(0.006, 0.0095), Part.THICK)
		for index in 15:
			_wind(side, lerpf(0.18, 0.95, index / 14.0), _dice.randf_range(0.0028, 0.0045), Part.THIN)
		_patch(side, Vector2(0.24, 0.52), _dice.randf_range(-2.4, -1.2), 4.4)
		_patch(side, Vector2(0.66, 0.92), _dice.randf_range(-1.2, 0.0), 3.8)
	# In front and behind by turns.
	for index in 10:
		_cross(lerpf(0.26, 0.9, index / 9.0), index % 2 == 1, _dice.randf_range(0.006, 0.0095), Part.THICK)
	for index in 20:
		_cross(lerpf(0.2, 0.94, index / 19.0), index % 2 == 0, _dice.randf_range(0.0028, 0.0045), Part.THIN)
	_film()
	for index in 11:
		_drape(TAU * index / 11.0 + _dice.randf_range(-0.3, 0.3), index % 2 == 0)
	for index in 9:
		_loose(index)
	for index in WebBones.threads():
		_root(index)
	return SilkSpinner.commit(_surfaces)


## Round one leg and up or down it, wandering.
func _wind(side: float, height: float, thick: float, part: Part) -> void:
	var start := _dice.randf() * TAU
	var sweep := _dice.randf_range(3.2, 6.6) * (1.0 if _dice.randf() < 0.5 else -1.0)
	var climb := _dice.randf_range(0.1, 0.34) * (1.0 if _dice.randf() < 0.5 else -1.0)
	var wander := _dice.randf_range(0.003, 0.01)
	var phase := _dice.randf() * TAU
	var spots: Array[SilkSpinner.Spot] = []
	var steps := ceili(absf(sweep) / 0.3)
	for step in steps + 1:
		var share := float(step) / steps
		var at := clampf(height + climb * (share - 0.5) + wander * sin(share * 9.0 + phase), 0.12, 0.99)
		var lift := thick + 0.004 * (0.5 + 0.5 * sin(share * 13.0 + phase))
		spots.append(_on_leg(side, start + sweep * share, at, lift))
	_thread(spots, thick, part)


## From the outside of one leg, over the gap and round the outside of the other, higher or lower.
func _cross(height: float, back: bool, thick: float, part: Part) -> void:
	var from := -1.0 if _dice.randf() < 0.5 else 1.0
	var climb := _dice.randf_range(0.1, 0.26) * (1.0 if _dice.randf() < 0.5 else -1.0)
	var front := PI if back else 0.0
	# Angles from the front toward +X; it goes round the near leg, leaves it, and round the far one.
	var way := -1.0 if back else 1.0
	var spots: Array[SilkSpinner.Spot] = []
	var hug := _dice.randf_range(1.5, 2.6)
	for step in 7:
		var share := step / 6.0
		var at := clampf(height - climb * (0.5 - share * 0.3), 0.14, 0.98)
		spots.append(_on_leg(from, front + from * way * lerpf(hug, -0.35, share), at, thick * 0.7 + 0.004))
	var far: Array[SilkSpinner.Spot] = []
	for step in 7:
		var share := step / 6.0
		var at := clampf(height + climb * (0.2 + share * 0.3), 0.14, 0.98)
		far.append(_on_leg(-from, front + from * way * lerpf(0.35, -hug, share), at, thick * 0.7 + 0.004))
	spots.append_array(_strung(spots[-1], far[0], from, 6, 0.7))
	spots.append_array(far)
	_thread(spots, thick, part)


## The points of the gap between a spot of the leg `from` and one of the other, without either.
func _strung(near: SilkSpinner.Spot, far: SilkSpinner.Spot, from: float, steps: int, hang: float) -> Array[SilkSpinner.Spot]:
	var spots: Array[SilkSpinner.Spot] = []
	for step in range(1, steps):
		var share := float(step) / steps
		var left := share if from < 0.0 else 1.0 - share
		var spot := _spot(near.at.lerp(far.at, share), left)
		spot.hang = 4.0 * share * (1.0 - share) * hang
		spots.append(spot)
	return spots


## The torn film strung between her legs, from her boots to her thighs.
func _film() -> void:
	var columns := 9
	var rows := 12
	var spots: Array[SilkSpinner.Spot] = []
	for row in rows:
		var height := lerpf(0.9, 0.24, float(row) / (rows - 1))
		var lean := 0.05 * sin(row * 0.9)
		var near := _spot(Vector3(-WebBones.LEG + 0.03, height, lean), 0.0)
		var far := _spot(Vector3(WebBones.LEG - 0.03, height + 0.03 * sin(row * 1.7), -lean), 1.0)
		spots.append(near)
		spots.append_array(_strung(near, far, -1.0, columns - 1, 1.0))
		spots.append(far)
	# As wide as when she strides, so its cells are not drawn out.
	SilkSpinner.film(_surfaces[Part.FILM], spots, columns, Vector2(0.34, 0.66), 0.37, true)


## Film stuck to one leg between two heights, part of the way round.
func _patch(side: float, heights: Vector2, start: float, sweep: float) -> void:
	var columns := 15
	var rows := 7
	var spots: Array[SilkSpinner.Spot] = []
	for row in rows:
		for column in columns:
			var height := lerpf(heights.y, heights.x, float(row) / (rows - 1))
			spots.append(_on_leg(side, start + sweep * column / (columns - 1), height, 0.006))
	SilkSpinner.film(_surfaces[Part.FILM], spots, columns, Vector2(sweep * 0.1, heights.y - heights.x), _dice.randf(), false)


## From her belt down askew to a thigh.
func _drape(turn: float, thick: bool) -> void:
	var side := 1.0 if sin(turn) > 0.0 else -1.0
	var drift := _dice.randf_range(0.5, 1.1) * (1.0 if _dice.randf() < 0.5 else -1.0)
	var top := Vector3(sin(turn) * WAIST.x, _dice.randf_range(1.08, 1.16), cos(turn) * WAIST.y)
	var foot := _on_leg(side, turn + drift, _dice.randf_range(0.76, 0.9), 0.008)
	var spots: Array[SilkSpinner.Spot] = []
	# It starts along the belt, as if stuck to it.
	for step in 3:
		var along := turn - drift * 0.5 * (1.0 - step / 3.0)
		spots.append(_spot(Vector3(sin(along) * WAIST.x, top.y + 0.02 * (3 - step), cos(along) * WAIST.y), 0.5))
	for step in 8:
		var share := step / 7.0
		var at := top.lerp(foot.at, share)
		# Over her hip, not through it.
		var out := Vector3(at.x, 0, at.z).normalized() * 0.03 * sin(share * PI)
		spots.append(_spot(at + out, clampf(0.5 + side * (0.5 if share > 0.2 else share * 2.5), 0.0, 1.0)))
	for step in range(1, 5):
		spots.append(_on_leg(side, turn + drift * (1.0 + step * 0.3), foot.at.y - step * 0.025, 0.008))
	_thread(spots, _dice.randf_range(0.006, 0.009) if thick else 0.0038, Part.THICK if thick else Part.THIN)


## An end that came free and waves.
func _loose(index: int) -> void:
	var side := -1.0 if index % 2 == 0 else 1.0
	var turn := _dice.randf() * TAU
	var tied := _on_leg(side, turn, lerpf(0.4, 0.95, index / 8.0), 0.004)
	var out := Vector3(sin(turn), 0, cos(turn))
	var long := _dice.randf_range(0.12, 0.24)
	var spots: Array[SilkSpinner.Spot] = []
	for step in 8:
		var share := step / 7.0
		var spot := _spot(tied.at + out * 0.09 * sin(share * PI * 0.6) + Vector3.DOWN * long * share * share, (side + 1.0) / 2.0)
		spot.bones = tied.bones
		spot.weights = tied.weights
		spot.loose = share
		spots.append(spot)
	_thread(spots, 0.004, Part.THIN)


## A thread from the floor to her boot, thick where it sticks at either end, and the splat it sticks with.
func _root(index: int) -> void:
	var from := WebBones.stick(index)
	var to := WebBones.tie(index)
	var ankle := Bone.ANKLE_RIGHT if WebBones.side_of(index) == 0 else Bone.ANKLE_LEFT
	var spots: Array[SilkSpinner.Spot] = []
	var radii := PackedFloat32Array()
	for step in 11:
		var share := step / 10.0
		var spot := _held(from.lerp(to, share) + Vector3(0, 0.004, 0), Bone.FLOOR + index, ankle, share)
		spot.hang = 4.0 * share * (1.0 - share)
		spots.append(spot)
		radii.append(lerpf(0.0035, 0.013, pow(absf(share * 2.0 - 1.0), 2.2)))
	SilkSpinner.thread(_surfaces[Part.THICK], spots, radii, _dice.randf(), index + 1)
	var turn := _dice.randf() * TAU
	for arm in 5:
		turn += TAU / 5.0 + _dice.randf_range(-0.3, 0.3)
		var long := _dice.randf_range(0.05, 0.11)
		spots = []
		radii = PackedFloat32Array()
		for step in 4:
			var share := step / 3.0
			var bent := turn + 0.35 * share
			spots.append(_held(from + Vector3(sin(bent) * long * share, 0.005, cos(bent) * long * share),
				Bone.FLOOR + index, ankle, 0.0))
			radii.append(lerpf(0.009, 0.002, share))
		# It counts as the foot of the thread: the last to go.
		SilkSpinner.thread(_surfaces[Part.THICK], spots, radii, 0.0, index + 1, Vector2(0.12, 0.02))


func _thread(spots: Array[SilkSpinner.Spot], thick: float, part: Part) -> void:
	var number := _dice.randf()
	var radii := PackedFloat32Array()
	var last := spots.size() - 1
	for index in spots.size():
		var share := float(index) / last
		# Thin at its ends and uneven, as spun.
		var body := minf(minf(share, 1.0 - share) * 6.0, 1.0)
		radii.append(thick * lerpf(0.2, 1.0, body) * (0.9 + 0.2 * sin(share * 17.0 + number * 30.0)))
	SilkSpinner.thread(_surfaces[part], spots, radii, number)


## On one leg, `turn` from its front toward +X, `lift` off it.
func _on_leg(side: float, turn: float, height: float, lift: float) -> SilkSpinner.Spot:
	var ring := LEG[0]
	for index in LEG.size() - 1:
		if height >= LEG[index].x:
			var share := clampf((height - LEG[index].x) / (LEG[index + 1].x - LEG[index].x), 0.0, 1.0)
			ring = LEG[index].lerp(LEG[index + 1], share)
	var at := Vector3(side * WebBones.LEG + sin(turn) * (ring.y + lift), height, cos(turn) * (ring.z + lift) + ring.w)
	return _spot(at, (side + 1.0) / 2.0)


## Held by the bones of both legs at its height, by the left one as much as `left` says.
func _spot(at: Vector3, left: float) -> SilkSpinner.Spot:
	var spot := SilkSpinner.Spot.new()
	spot.at = at
	spot.height = clampf((at.y - 0.2) / 0.7, 0.0, 1.0)
	var upper := 0
	var lower := 0
	var share := 0.0
	# Counted from the hips down; each joint hands over to the next around its own height.
	for joint: Vector2 in [Vector2(HIPS, 1), Vector2(WebBones.KNEE, 2), Vector2(WebBones.ANKLE, 3)]:
		if at.y < joint.x + BEND:
			upper = lower
			lower = int(joint.y)
			share = clampf((joint.x + BEND - at.y) / (2.0 * BEND), 0.0, 1.0)
	spot.bones = [_bone(upper, false), _bone(lower, false), _bone(upper, true), _bone(lower, true)]
	spot.weights = [(1.0 - share) * (1.0 - left), share * (1.0 - left), (1.0 - share) * left, share * left]
	return spot


func _held(at: Vector3, near: int, far: int, share: float) -> SilkSpinner.Spot:
	var spot := SilkSpinner.Spot.new()
	spot.at = at
	spot.bones = [near, far, 0, 0]
	spot.weights = [1.0 - share, share, 0.0, 0.0]
	return spot


func _bone(joint: int, left: bool) -> int:
	return Bone.HIPS if joint == 0 else joint + (3 if left else 0)
