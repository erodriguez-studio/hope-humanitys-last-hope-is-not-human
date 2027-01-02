extends RefCounted
## The threads that stick Hope's boots to the floor: they come out when a foot is down, pull taut as it leaves
## and snap, to stick again at its next step. Looks only.

const WebBones := preload("web_bones.gd")
## Seconds a thread takes to stick, and to draw back once it snaps.
const STICKING := 0.07
const SNAPPING := 0.16
## Metres each of them gives before it snaps, by its place on the boot: not all at once.
const REACH: Array[float] = [0.4, 0.45, 0.55, 0.52, 0.42, 0.47]
## How far over the floor an ankle is when its boot is down.
const DOWN := WebBones.ANKLE + 0.05
const HANG := 0.12

## Where each is stuck, in the world.
var points: Array[Transform3D] = []
## Each one's row of `footing`, for the shader.
var rows := PackedVector4Array()
var _rig: HopeRig


func _init(rig: HopeRig) -> void:
	_rig = rig
	points.resize(WebBones.threads())
	rows.resize(WebBones.threads())


func clear() -> void:
	rows.fill(Vector4.ZERO)


## Once she is posed. `root` stands on the floor when she does; `sticky` is whether new ones come out.
func update(root: Node3D, grounded: bool, sticky: bool, delta: float) -> void:
	var into := root.global_transform.affine_inverse()
	for index in rows.size():
		var ankle := _rig.ankles[WebBones.side_of(index)].global_transform
		var row := rows[index]
		if row.y > 0.0:
			row.y += delta / SNAPPING
			if row.y >= 1.0:
				row = Vector4.ZERO
		elif row.x > 0.0:
			row.x = minf(row.x + delta / STICKING, 1.0)
			var tie := ankle * (WebBones.tie(index) - _ankle(index))
			var reach := REACH[index % REACH.size()]
			var long := tie.distance_to(points[index].origin)
			row.z = maxf(reach - long, 0.0) * HANG
			if long > reach or not grounded or not sticky:
				row.y = 0.001
		elif grounded and sticky and (into * ankle.origin).y < DOWN:
			var at := into * ankle.origin
			at.y = 0.0
			var stuck := root.global_transform * Transform3D(Basis.IDENTITY, at + WebBones.stick(index) * Vector3(1, 0, 1)
				- _ankle(index) * Vector3(1, 0, 1))
			points[index] = stuck
			row = Vector4(0.01, 0, 0, 0)
		rows[index] = row


static func _ankle(index: int) -> Vector3:
	return Vector3(-WebBones.LEG if WebBones.side_of(index) == 0 else WebBones.LEG, WebBones.ANKLE, 0)
