extends Node
## What the ball of web leaves on Hope: a tangle of sticky silk from her waist to her boots, strung between her
## legs and stuck to the floor. It winds shut on her, and its threads snap one by one until it lets her go.
## Looks only.

const WebBones := preload("web_bones.gd")
const WebFooting := preload("web_footing.gd")
const WebWeave := preload("web_weave.gd")
const SilkPaint := preload("res://src/shared/rendering/silk/silk_paint.gd")
## Seconds it takes to close.
const CLOSING := 0.2
## Seconds before the end when its first thread snaps; the last does at the end.
const FAILING := 0.45
## Seconds the last ones take to fall off.
const FALLING := 0.3
## From leg to leg, a web this long is taut; the rest hangs, by this share of it.
const TAUT := 0.55
const HANG := 0.3

## Kept from one Hope to the next.
static var _mesh: ArrayMesh

var _visual: HopeVisual
var _rig: HopeRig
var _bones: WebBones
var _web := MeshInstance3D.new()
var _footing: WebFooting
var _paint: SilkPaint
## Seconds since it closed on her and since its first thread snapped; below 0 it has not.
var _age := -1.0
var _torn := -1.0


func _init(visual: HopeVisual) -> void:
	_visual = visual
	_rig = visual.rig()
	_footing = WebFooting.new(_rig)
	if _mesh == null:
		_mesh = WebWeave.make()
	_bones = WebBones.new(_rig)
	_bones.add_child(_web)
	_web.mesh = _mesh
	_web.skin = _bones.create_skin_from_rest_transforms()
	_web.skeleton = NodePath("..")
	# The floor holds some of it a step behind her.
	_web.custom_aabb = AABB(Vector3(-1.2, -0.5, -1.2), Vector3(2.4, 2.2, 2.4))
	_paint = SilkPaint.new(_web)
	_paint.tell("spread", FAILING)
	visual.add_child(_bones)
	vanish()


## Closes on her; caught again while it holds, it stays shut and whole.
func close() -> void:
	if _age < 0.0 or _torn >= 0.0:
		_age = 0.0
	_torn = -1.0
	_bones.visible = true


func vanish() -> void:
	_age = -1.0
	_torn = -1.0
	_footing.clear()
	_bones.visible = false


## Once she is posed; `left` is how many seconds it still holds.
func pose(left: float, grounded: bool, delta: float) -> void:
	if _age < 0.0:
		return
	_age += delta
	if _torn >= 0.0:
		_torn += delta
		if _torn >= FAILING + FALLING:
			vanish()
			return
	elif left < FAILING:
		_torn = 0.0
	_footing.update(_visual, grounded, _torn < 0.0, delta)
	_paint.tell("reveal", clampf(_age / CLOSING, 0.0, 1.0))
	_paint.tell("tear", _torn)
	_paint.tell("footing", _footing.rows)
	_paint.tell("slack", Vector2(_hang(_rig.ankles), _hang(_rig.knees)))
	# A blow whitens every mesh of hers; over this one it would fill the gaps of the web.
	_web.material_overlay = null


## Every drawn frame, where her legs are drawn.
func _process(_delta: float) -> void:
	if _age >= 0.0:
		_bones.follow(_footing.points)


static func _hang(pair: Array[Node3D]) -> float:
	return maxf(TAUT - pair[0].global_position.distance_to(pair[1].global_position), 0.0) * HANG
