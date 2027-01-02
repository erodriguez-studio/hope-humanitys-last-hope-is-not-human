class_name MortarRig
extends RefCounted
## Joints of the Mortar, facing +Z: a thin torso with the launcher and the core hatches on its back,
## and eight legs solved from where their feet stand. Legs go front to rear, each pair right then left.

const TORSO_HEIGHT := 1.08
## Height of the core rod on the torso, hidden in the abdomen and fully raised.
const CORE_SUNK := 0.0
const CORE_RAISED := 0.45
## How far back the middle of the abdomen is, with its core and hatches.
const ABDOMEN := -0.58
## Where the launcher hangs on the torso.
const MOUNT := Vector3(0, 0.27, 0.12)
const UPPER := 0.95
const LOWER := 1.3
const LEGS := 8
const HIPS: Array[Vector3] = [
	Vector3(-0.16, -0.03, 0.54), Vector3(0.16, -0.03, 0.54), Vector3(-0.2, -0.04, 0.39), Vector3(0.2, -0.04, 0.39),
	Vector3(-0.2, -0.04, 0.24), Vector3(0.2, -0.04, 0.24), Vector3(-0.15, -0.03, 0.09), Vector3(0.15, -0.03, 0.09)]
## Where each foot's joint rests, above its sole.
const FEET: Array[Vector3] = [
	Vector3(-0.75, 0.1, 1.7), Vector3(0.75, 0.1, 1.7), Vector3(-1.4, 0.1, 0.95), Vector3(1.4, 0.1, 0.95),
	Vector3(-1.4, 0.1, -0.2), Vector3(1.4, 0.1, -0.2), Vector3(-0.9, 0.1, -1.3), Vector3(0.9, 0.1, -1.3)]

var torso: Node3D
var tube: Node3D
var hatches: Array[Node3D] = []
## The rod under the hatches, raised out of the back while they are open.
var core: Node3D
## The pincers of its mouth, right then left.
var jaws: Array[Node3D] = []
var uppers: Array[Node3D] = []
var lowers: Array[Node3D] = []
var feet: Array[Node3D] = []


func _init(root: Node3D) -> void:
	torso = _joint(root, Vector3(0, TORSO_HEIGHT, 0))
	tube = _joint(torso, MOUNT)
	core = _joint(torso, Vector3(0, CORE_SUNK, ABDOMEN))
	for side: float in [-1.0, 1.0]:
		hatches.append(_joint(torso, Vector3(side * 0.13, 0.355, ABDOMEN)))
		jaws.append(_joint(torso, Vector3(side * 0.085, -0.085, 0.82)))
	for index in LEGS:
		uppers.append(_joint(root, Vector3.ZERO))
		lowers.append(_joint(root, Vector3.ZERO))
		feet.append(_joint(root, FEET[index]))


## Bends leg `index` so it reaches from the torso to `foot`, the knee out and up.
func stand(index: int, foot: Vector3) -> void:
	var hip := torso.transform * HIPS[index]
	# Knees high above the body, like a spider's.
	var knee := LegBones.knee(hip, foot, UPPER, LOWER, Vector3(signf(HIPS[index].x) * 0.35, 1.0, 0))
	uppers[index].transform = LegBones.bone(hip, knee)
	lowers[index].transform = LegBones.bone(knee, foot)
	feet[index].position = foot


func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.position = at
	parent.add_child(joint)
	return joint
