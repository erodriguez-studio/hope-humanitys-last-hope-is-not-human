class_name HopeVisual
extends Node3D
## Hope, following src/player/visual/reference/hope_concept.png. The model is built in model/ on the
## joints of rig/ and moved by animation/. Faces +Z. A replacement model keeps this interface.

enum State { IDLE, RUN, AIR, DASH, WALL }

## A foot touched the ground while running.
signal stepped

## Points the charge effect follows.
var muzzle: Node3D
var core: Node3D
var shoulder: Node3D
var elbow_point: Node3D
var _palette: HopePalette
var _animator: HopeAnimator


func _ready() -> void:
	_palette = HopePalette.new()
	var rig := HopeRig.new(self)
	HopeHead.build(rig, _palette)
	HopeTorso.build(rig, _palette)
	HopeArms.build(rig, _palette)
	HopeLegs.build(rig, _palette)
	HopeCloth.build(rig, _palette)
	muzzle = rig.muzzle
	core = rig.core
	shoulder = rig.shoulders[0]
	elbow_point = rig.elbow_point
	_animator = HopeAnimator.new(self, rig, ConfigService.animation)
	_animator.stepped.connect(stepped.emit)


## Raises the cannon toward `aim` and keeps it there for `time` seconds.
func shoot(aim: float, time: float = 0.3, strength: float = 0.0) -> void:
	_animator.shoot(aim, time, strength)


func aim_direction() -> float:
	return _animator.aim


## 0 holds the cannon steady, 1 is the shake of a full charge.
func set_tremor(amount: float) -> void:
	_animator.tremor = amount


## 0 is the normal brightness of the core and cannon lights.
func set_charge_glow(amount: float) -> void:
	_palette.set_charge_glow(amount)


func animate(state: State, facing: float, delta: float) -> void:
	_animator.animate(state, facing, delta)
