class_name HopeRig
extends RefCounted
## Joint hierarchy of Hope, facing +Z. In every pair, index 0 is the right side (-X, the cannon).

const HIPS_HEIGHT := 1.1
const THIGH := 0.47
const SHIN := 0.45

var hips: Node3D
var spine: Node3D
var chest: Node3D
var neck: Node3D
var head: Node3D
var shoulders: Array[Node3D] = []
var elbows: Array[Node3D] = []
var wrists: Array[Node3D] = []
var thighs: Array[Node3D] = []
var knees: Array[Node3D] = []
var ankles: Array[Node3D] = []
var cloth: Array[Node3D] = []
var shoulder_rest: Array[Vector3] = []
## Points the weapon effects follow.
var muzzle: Node3D
var core: Node3D
var elbow_point: Node3D


func _init(root: Node3D) -> void:
	hips = _joint(root, Vector3(0, HIPS_HEIGHT, 0))
	spine = _joint(hips, Vector3(0, 0.1, 0))
	chest = _joint(spine, Vector3(0, 0.14, 0))
	neck = _joint(chest, Vector3(0, 0.28, 0))
	head = _joint(neck, Vector3(0, 0.06, 0))
	core = _joint(chest, Vector3(0, 0.161, 0.197))
	for side: float in [-1.0, 1.0]:
		var shoulder := _joint(chest, Vector3(side * 0.219, 0.203, 0))
		shoulders.append(shoulder)
		shoulder_rest.append(shoulder.position)
		var elbow := _joint(shoulder, Vector3(side * 0.02, -0.26, 0))
		elbows.append(elbow)
		wrists.append(_joint(elbow, Vector3(0, -0.27, 0)))
		var thigh := _joint(hips, Vector3(side * 0.1, -0.02, 0))
		thighs.append(thigh)
		var knee := _joint(thigh, Vector3(0, -THIGH, 0))
		knees.append(knee)
		ankles.append(_joint(knee, Vector3(0, -SHIN, 0)))
	muzzle = _joint(elbows[0], Vector3(0, -0.45, 0))
	elbow_point = _joint(elbows[0], Vector3.ZERO)
	var parent := hips
	var offset := Vector3(-0.085, 0.08, 0.139)
	for index in 4:
		var joint := _joint(parent, offset)
		joint.rotation.z = -0.72 if index == 0 else 0.045
		cloth.append(joint)
		parent = joint
		offset = Vector3(0, -0.14, 0)


func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.position = at
	parent.add_child(joint)
	return joint
