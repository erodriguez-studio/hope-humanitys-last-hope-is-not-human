class_name LandcrusherRig
extends RefCounted
## Joints of LANDCRUSHER. Positions are in model space (feet on y = 0, facing +Z) and no joint is
## rotated at rest, so parts are written where they appear. Index 0 is the claw side (-X), 1 the
## hammer side (+X).

const HIPS := Vector3(0, 1.65, 0)
const CHEST := Vector3(0, 2.02, 0)
const HEAD := Vector3(0, 2.68, 0.16)
const SHOULDERS: Array[Vector3] = [Vector3(-0.95, 2.56, 0), Vector3(1.02, 2.66, -0.02)]
const ELBOWS: Array[Vector3] = [Vector3(-1.34, 2.0, 0.08), Vector3(1.46, 2.2, 0.05)]
const WRIST := Vector3(-1.74, 1.56, 0.3)
## Where the point of the hammer rests.
const HAMMER_TIP := Vector3(2.06, 0.3, 0.42)
const LEG_TOPS: Array[Vector3] = [Vector3(-0.4, 1.6, 0), Vector3(0.4, 1.6, 0)]
const KNEES: Array[Vector3] = [Vector3(-0.68, 1.06, 0.12), Vector3(0.7, 1.06, 0.12)]
const ANKLES: Array[Vector3] = [Vector3(-0.86, 0.4, 0.02), Vector3(0.92, 0.4, 0.02)]

var hips: Node3D
var chest: Node3D
var head: Node3D
var shoulders: Array[Node3D] = []
var elbows: Array[Node3D] = []
## The claw hand.
var wrist: Node3D
## The hooked talon and the pair that closes against it, to grab.
var talon: Node3D
var grip: Node3D
## The point of the hammer, which slides out of its housing.
var ram: Node3D
## Piston the claw shoots out on; its length is its Y scale.
var boom: Node3D
var thighs: Array[Node3D] = []
var knees: Array[Node3D] = []
var ankles: Array[Node3D] = []

var _places := {}
var _rest := {}


func _init(root: Node3D) -> void:
	_places[root] = Vector3.ZERO
	hips = _joint(root, HIPS)
	chest = _joint(hips, CHEST)
	head = _joint(chest, HEAD)
	for index in 2:
		shoulders.append(_joint(chest, SHOULDERS[index]))
		elbows.append(_joint(shoulders[index], ELBOWS[index]))
		thighs.append(_joint(hips, LEG_TOPS[index]))
		knees.append(_joint(thighs[index], KNEES[index]))
		ankles.append(_joint(knees[index], ANKLES[index]))
	wrist = _joint(elbows[0], WRIST)
	talon = _joint(wrist, WRIST + Vector3(-0.18, -0.02, 0))
	grip = _joint(wrist, WRIST + Vector3(0.1, -0.12, 0))
	ram = _joint(elbows[1], ELBOWS[1])
	boom = _joint(elbows[0], WRIST)
	boom.basis = Basis(Quaternion(Vector3.UP, (WRIST - ELBOWS[0]).normalized()))
	boom.visible = false
	for joint: Node3D in _places:
		_rest[joint] = joint.transform


## Puts every joint back where it was built.
func rest() -> void:
	for joint: Node3D in _rest:
		joint.transform = _rest[joint]


## Where a joint sits in model space at rest.
func place_of(joint: Node3D) -> Vector3:
	return _places[joint]


func _joint(parent: Node3D, at: Vector3) -> Node3D:
	var joint := Node3D.new()
	joint.position = at - _places[parent]
	parent.add_child(joint)
	_places[joint] = at
	return joint
