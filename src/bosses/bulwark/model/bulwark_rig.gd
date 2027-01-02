class_name BulwarkRig
extends RefCounted
## Joints of BULWARK, facing +Z: hips, a torso, a head, the shield carried in front, the mortar on its
## back and two legs solved from where the feet stand. Index 0 is the right side (-X).

const HIPS_HEIGHT := 1.18
const UPPER := 0.66
const LOWER := 0.68
const FEET: Array[Vector3] = [Vector3(-0.55, 0.18, -0.12), Vector3(0.55, 0.18, 0.22)]
const SHIELD_REST := Vector3(0.22, -0.02, 0.92)

var hips: Node3D
var torso: Node3D
var head: Node3D
var shield: Node3D
var mortar: Node3D
## The fist on the right arm.
var fist: Node3D
var uppers: Array[Node3D] = []
var lowers: Array[Node3D] = []
var feet: Array[Node3D] = []


func _init(root: Node3D) -> void:
	hips = _joint(root, Vector3(0, HIPS_HEIGHT, 0))
	torso = _joint(hips, Vector3(0, 0.16, 0))
	head = _joint(torso, Vector3(0, 0.95, 0.14))
	shield = _joint(torso, SHIELD_REST)
	mortar = _joint(torso, Vector3(-0.2, 0.86, -0.42))
	fist = _joint(torso, Vector3(-0.78, 0.5, 0.05))
	for index in 2:
		uppers.append(_joint(root, Vector3.ZERO))
		lowers.append(_joint(root, Vector3.ZERO))
		feet.append(_joint(root, FEET[index]))


func stand(index: int, foot: Vector3) -> void:
	var hip := hips.transform * Vector3(-0.38 if index == 0 else 0.38, -0.04, 0.0)
	var knee := LegBones.knee(hip, foot, UPPER, LOWER, Vector3(0, 0, 1))
	uppers[index].transform = LegBones.bone(hip, knee)
	lowers[index].transform = LegBones.bone(knee, foot)
	feet[index].position = foot


func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.position = at
	parent.add_child(joint)
	return joint
