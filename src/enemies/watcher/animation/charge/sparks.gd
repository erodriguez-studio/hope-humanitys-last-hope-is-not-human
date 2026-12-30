extends MultiMeshInstance3D
## Energy gathering into the watcher's eye: sparks rush inward and small arcs crackle around it. Looks only.

const SPARKS := 46
## Where the sparks are born, from the eye.
const REACH := 0.3
const ARCS := 5
## Pieces of each zigzag arc.
const ARC_STEPS := 4
## How often the arcs jump to a new shape, per second.
const ARC_RATE := 18.0

var _material := StandardMaterial3D.new()


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	# A unit bar along X, stretched per instance.
	var streak := BoxMesh.new()
	streak.size = Vector3.ONE
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.vertex_color_use_as_albedo = true
	streak.material = _material
	multimesh = MultiMesh.new()
	multimesh.transform_format = MultiMesh.TRANSFORM_3D
	multimesh.use_colors = true
	multimesh.mesh = streak
	multimesh.instance_count = SPARKS + ARCS * ARC_STEPS
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## `charge` goes up to 1 just before the shot; `time` runs from the start of the windup.
func animate(charge: float, time: float, color: Color) -> void:
	# Above 1, so they bloom.
	var hot := color.lerp(Color.WHITE, 0.7) * 2.6
	var cool := color * 1.6
	var sparks := int(lerpf(0.4, 1.0, charge) * SPARKS)
	for index in SPARKS:
		if index >= sparks:
			_hide(index)
			continue
		var phase := fposmod(time * (2.0 + _noise(index) * 1.6) + _noise(index + 91), 1.0)
		var away := _direction(index)
		var length := 0.018 + 0.05 * phase
		# Red as they are born, white hot as they reach the eye; they fade in.
		var tone := cool.lerp(hot, phase)
		tone.a = smoothstep(0.0, 0.3, phase)
		multimesh.set_instance_color(index, tone)
		# They speed up as the eye pulls them in.
		_bar(index, away * (REACH * (1.0 - phase * phase) + length * 0.5), away, length, 0.008 * (1.0 - 0.5 * phase))
	var step := int(time * ARC_RATE)
	for arc in ARCS:
		var key := step * ARCS + arc
		var tip := _direction(key + 500) * (0.09 + 0.11 * charge)
		var from := Vector3.ZERO
		for piece in ARC_STEPS:
			var to := tip * (piece + 1.0) / ARC_STEPS
			if piece < ARC_STEPS - 1:
				to += _direction(key * ARC_STEPS + piece) * 0.03
			var index := SPARKS + arc * ARC_STEPS + piece
			multimesh.set_instance_color(index, Color(hot, 1.0))
			# Each arc blinks, more of them lit as the charge fills.
			if _noise(key + 17) > charge:
				_hide(index)
			else:
				_bar(index, (from + to) * 0.5, (to - from).normalized(), from.distance_to(to), 0.006)
			from = to


func _bar(index: int, at: Vector3, along: Vector3, length: float, width: float) -> void:
	var turn := Basis(Quaternion(Vector3.RIGHT, along))
	multimesh.set_instance_transform(index, Transform3D(turn * Basis.from_scale(Vector3(length, width, width)), at))


func _hide(index: int) -> void:
	multimesh.set_instance_transform(index, Transform3D(Basis.from_scale(Vector3.ZERO), Vector3.ZERO))


static func _noise(seed_value: int) -> float:
	return fposmod(sin(seed_value * 12.9898) * 43758.5453, 1.0)


## A spread of directions on the camera's side, so the body does not hide them.
static func _direction(seed_value: int) -> Vector3:
	var angle := _noise(seed_value + 3) * TAU
	var depth := _noise(seed_value + 7) * 0.7
	return Vector3(cos(angle), sin(angle), depth).normalized()
