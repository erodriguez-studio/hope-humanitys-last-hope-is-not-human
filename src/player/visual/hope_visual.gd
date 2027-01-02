class_name HopeVisual
extends Node3D
## Hope, following src/player/visual/reference/hope_concept.png. The model is built in model/ on the
## joints of rig/ and moved by animation/. Faces +Z. A replacement model keeps this interface.

enum State { IDLE, RUN, AIR, DASH, WALL, VICTORY, HELD, THROWN }

## A foot touched the ground while running.
signal stepped

## Points the charge effect follows.
var muzzle: Node3D
var core: Node3D
var shoulder: Node3D
var elbow_point: Node3D
## Her ankles, for the flames under the boots.
var feet: Array[Node3D] = []
## Set before it enters the tree to paint her otherwise, as for a copy of her.
var palette: HopePalette
var _palette: HopePalette
var _rig: HopeRig
var _animator: HopeAnimator
var _flash := HitFlash.new()
var _flash_left := 0.0


func _ready() -> void:
	_palette = palette if palette != null else HopePalette.new()
	var rig := HopeRig.new(self)
	_rig = rig
	HopeHead.build(rig, _palette)
	HopeTorso.build(rig, _palette)
	HopeArms.build(rig, _palette)
	HopeLegs.build(rig, _palette)
	HopeCloth.build(rig, _palette)
	muzzle = rig.muzzle
	core = rig.core
	shoulder = rig.shoulders[0]
	elbow_point = rig.elbow_point
	feet = rig.ankles
	_animator = HopeAnimator.new(self, rig, ConfigService.animation)
	_animator.stepped.connect(stepped.emit)


func _process(delta: float) -> void:
	if _flash_left <= 0.0:
		return
	_flash_left -= delta
	if _flash_left <= 0.0:
		_flash.uncover()


## Her joints, for a copy that grows parts of its own on them.
func rig() -> HopeRig:
	return _rig


## Blinks white: a blow has hurt her.
func flash() -> void:
	_flash_left = HitFlash.TIME
	_flash.cover(self)


func flashing() -> bool:
	return _flash_left > 0.0


## Her body as limbs, for effects that wrap it: [joint, offset, joint, offset, radius] each.
func body_segments() -> Array[Array]:
	var segments: Array[Array] = [
		[_rig.hips, Vector3.ZERO, _rig.neck, Vector3.ZERO, 0.25],
		[_rig.neck, Vector3.ZERO, _rig.head, Vector3(0, 0.19, 0.02), 0.2],
		[_rig.shoulders[0], Vector3.ZERO, _rig.shoulders[1], Vector3.ZERO, 0.18],
		[_rig.shoulders[0], Vector3.ZERO, _rig.elbows[0], Vector3.ZERO, 0.14],
		[_rig.elbows[0], Vector3.ZERO, _rig.muzzle, Vector3.ZERO, 0.14],
		[_rig.shoulders[1], Vector3.ZERO, _rig.elbows[1], Vector3.ZERO, 0.13],
		[_rig.elbows[1], Vector3.ZERO, _rig.wrists[1], Vector3(0, -0.09, 0), 0.12],
	]
	for side in 2:
		segments.append([_rig.thighs[side], Vector3.ZERO, _rig.knees[side], Vector3.ZERO, 0.17])
		segments.append([_rig.knees[side], Vector3.ZERO, _rig.ankles[side], Vector3.ZERO, 0.15])
		segments.append([_rig.ankles[side], Vector3(0, 0, -0.03), _rig.ankles[side], Vector3(0, -0.04, 0.13), 0.12])
	return segments


## Raises the cannon toward `aim` and keeps it there for `time` seconds.
func shoot(aim: float, time: float = 0.3, strength: float = 0.0) -> void:
	_animator.shoot(aim, time, strength)


## Lets go of whatever was layered over the pose: aim, recoil, shake and glow.
func calm() -> void:
	_animator.calm()
	set_charge_glow(0.0)


func aim_direction() -> float:
	return _animator.aim


## 0 holds the cannon steady, 1 is the shake of a full charge.
func set_tremor(amount: float) -> void:
	_animator.tremor = amount


## Lights her body from `at`, for something bright close to her; `amount` 0 turns it off.
func set_cast_light(color: Color, at: Vector3, amount: float) -> void:
	_palette.set_cast_light(color, at, amount)


## Both hands on the cannon, thrown back and trembling, as the Hyperbeam fires; `force` scales the tremble.
func set_brace(on: bool, force := 1.0) -> void:
	_animator.bracing = on
	_animator.brace_force = force


## Extra lean into a dash, in radians; 0 for the usual one.
func set_hunch(amount: float) -> void:
	_animator.hunch = amount


## Share of her usual cadence her legs run at, for when something slows her.
func set_pace(share: float) -> void:
	_animator.pace = share


## Whether she is off the floor.
func set_airborne(on: bool) -> void:
	_animator.airborne = on


## Seconds since she landed from a throw, for THROWN; 0 while she is still in the air.
func set_down(seconds: float) -> void:
	_animator.down = seconds


## 0 is the normal brightness of the core and cannon lights.
func set_charge_glow(amount: float) -> void:
	_palette.set_charge_glow(amount)


func animate(state: State, facing: float, delta: float) -> void:
	_animator.animate(state, facing, delta)
