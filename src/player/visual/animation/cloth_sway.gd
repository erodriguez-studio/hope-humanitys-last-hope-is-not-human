class_name ClothSway
extends RefCounted
## Springs that let the cloth trail behind the run, lift in a fall and settle again.

var _joints: Array[Node3D]
var _angles: Array[float] = []
var _speeds: Array[float] = []
var _time: float


func _init(joints: Array[Node3D]) -> void:
	_joints = joints
	for joint in joints:
		_angles.append(0.0)
		_speeds.append(0.0)


func update(forward_speed: float, fall_speed: float, delta: float) -> void:
	_time += delta
	var wind := clampf(forward_speed * 0.09, -0.3, 0.7)
	var lift := clampf(fall_speed * 0.07, 0.0, 0.8)
	for index in _joints.size():
		var share := 0.8 if index == 0 else 0.2
		var flutter := sin(_time * (2.4 + absf(wind) * 9.0) - index * 1.2) * (0.035 + absf(wind) * 0.12)
		var target := (wind + lift * 0.6) * share + flutter
		# Small steps keep the spring stable at low frame rates.
		var step := minf(delta, 1.0 / 30.0)
		_speeds[index] += ((target - _angles[index]) * 90.0 - _speeds[index] * 9.0) * step
		_angles[index] += _speeds[index] * step
		_joints[index].rotation.x = _angles[index]
