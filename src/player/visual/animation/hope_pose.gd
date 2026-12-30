class_name HopePose
extends RefCounted
## One frame of the body. Index 0 of each pair is the right side. Arms are joint rotations; feet are
## ankle targets in model space, which the animator reaches by bending the knees.

var hips := Vector3(0, 1.08, 0)
var hips_turn := Vector3.ZERO
var spine := Vector3.ZERO
var chest := Vector3.ZERO
var head := Vector3.ZERO
var arms: Array[Vector3] = [Vector3.ZERO, Vector3.ZERO]
## Bend of each elbow; positive brings the forearm forward.
var elbows := Vector2.ZERO
var wrist: float
var feet: Array[Vector3] = [Vector3(-0.15, 0.17, 0), Vector3(0.15, 0.17, 0)]
## Pitch of each foot; positive points the toe down.
var soles := Vector2.ZERO
## Yaw of each foot, outward.
var turnout: float


func blend(to: HopePose, weight: float) -> HopePose:
	var result := HopePose.new()
	result.hips = hips.lerp(to.hips, weight)
	result.hips_turn = hips_turn.lerp(to.hips_turn, weight)
	result.spine = spine.lerp(to.spine, weight)
	result.chest = chest.lerp(to.chest, weight)
	result.head = head.lerp(to.head, weight)
	for index in 2:
		result.arms[index] = arms[index].lerp(to.arms[index], weight)
		result.feet[index] = feet[index].lerp(to.feet[index], weight)
	result.elbows = elbows.lerp(to.elbows, weight)
	result.wrist = lerpf(wrist, to.wrist, weight)
	result.soles = soles.lerp(to.soles, weight)
	result.turnout = lerpf(turnout, to.turnout, weight)
	return result
