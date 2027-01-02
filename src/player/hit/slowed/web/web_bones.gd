extends Skeleton3D
## The bones the web on Hope hangs from: her hips, the joints of her legs, and the points of the floor its
## threads are stuck to. Everything is given as she stands straight, facing +Z, her feet on Y = 0.

enum Bone { HIPS, THIGH_RIGHT, KNEE_RIGHT, ANKLE_RIGHT, THIGH_LEFT, KNEE_LEFT, ANKLE_LEFT, FLOOR }

## From the middle of her to each leg.
const LEG := 0.1
const KNEE := HopeRig.HIPS_HEIGHT - 0.02 - HopeRig.THIGH
const ANKLE := KNEE - HopeRig.SHIN
## Each thread to the floor: where it leaves the boot, from the ankle, and where it sticks, from under it.
## +X is out of the leg.
const TIES: Array[Vector3] = [Vector3(0.075, 0.03, 0.04), Vector3(0.07, 0.01, -0.06), Vector3(0.02, 0.05, 0.09),
	Vector3(-0.01, 0.03, -0.09), Vector3(0.05, -0.07, 0.12), Vector3(0.03, -0.05, -0.1)]
const STICKS: Array[Vector3] = [Vector3(0.2, 0, 0.14), Vector3(0.17, 0, -0.16), Vector3(0.05, 0, 0.34), Vector3(-0.03, 0, -0.31),
	Vector3(0.13, 0, 0.27), Vector3(0.09, 0, -0.24)]

var _joints: Array[Node3D] = []


func _init(rig: HopeRig) -> void:
	_joints = [rig.hips, rig.thighs[0], rig.knees[0], rig.ankles[0], rig.thighs[1], rig.knees[1], rig.ankles[1]]
	_bone("hips", Vector3(0, HopeRig.HIPS_HEIGHT, 0))
	for side: float in [-1.0, 1.0]:
		for height: float in [HopeRig.HIPS_HEIGHT - 0.02, KNEE, ANKLE]:
			_bone("leg_%d_%d" % [side, roundi(height * 100.0)], Vector3(side * LEG, height, 0))
	for index in threads():
		_bone("floor_%d" % index, stick(index))


static func threads() -> int:
	return TIES.size() * 2


## Which ankle thread `index` leaves from: 0 is her right one, -X.
static func side_of(index: int) -> int:
	return index / TIES.size()


static func tie(index: int) -> Vector3:
	return Vector3(0, ANKLE, 0) + _beside(index, TIES[index % TIES.size()])


static func stick(index: int) -> Vector3:
	return _beside(index, STICKS[index % STICKS.size()])


## Where she is drawn now; `floor_points` are the places its threads are stuck to, in the world.
func follow(floor_points: Array[Transform3D]) -> void:
	var into := get_global_transform_interpolated().affine_inverse()
	for index in _joints.size():
		set_bone_global_pose(index, into * _joints[index].get_global_transform_interpolated())
	for index in floor_points.size():
		set_bone_global_pose(Bone.FLOOR + index, into * floor_points[index])


static func _beside(index: int, from: Vector3) -> Vector3:
	var side := -1.0 if side_of(index) == 0 else 1.0
	return Vector3(side * (LEG + from.x), from.y, from.z)


func _bone(title: String, at: Vector3) -> void:
	var index := add_bone(title)
	set_bone_rest(index, Transform3D(Basis.IDENTITY, at))
	reset_bone_pose(index)
