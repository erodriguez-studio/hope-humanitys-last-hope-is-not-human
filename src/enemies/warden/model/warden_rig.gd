class_name WardenRig
extends RefCounted
## Joints of the Warden, facing +Z: hips, a torso that turns on them, a weapon on each side and two
## legs with the knees bent backward, solved from where the feet stand. Index 0 is the right side (-X).

const HIPS_HEIGHT := 1.38
const UPPER := 0.75
const LOWER := 0.85
const FEET: Array[Vector3] = [Vector3(-0.58, 0.2, 0.05), Vector3(0.58, 0.2, 0.05)]

var hips: Node3D
var torso: Node3D
## The flamethrower and the machine gun.
var arms: Array[Node3D] = []
## Barrels of the machine gun, turning around Z.
var barrels: Node3D
var uppers: Array[Node3D] = []
var lowers: Array[Node3D] = []
var feet: Array[Node3D] = []


func _init(root: Node3D) -> void:
	hips = _joint(root, Vector3(0, HIPS_HEIGHT, 0))
	torso = _joint(hips, Vector3(0, 0.18, 0))
	for side: float in [-1.0, 1.0]:
		arms.append(_joint(torso, Vector3(side * 0.82, 0.45, 0)))
	barrels = _joint(arms[1], Vector3(0, -0.06, 0.45))
	for index in 2:
		uppers.append(_joint(root, Vector3.ZERO))
		lowers.append(_joint(root, Vector3.ZERO))
		feet.append(_joint(root, FEET[index]))


func stand(index: int, foot: Vector3) -> void:
	var hip := hips.transform * Vector3(-0.4 if index == 0 else 0.4, -0.05, -0.02)
	var knee := LegBones.knee(hip, foot, UPPER, LOWER, Vector3(0, 0, -1))
	uppers[index].transform = LegBones.bone(hip, knee)
	lowers[index].transform = LegBones.bone(knee, foot)
	feet[index].position = foot


func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.position = at
	parent.add_child(joint)
	return joint
