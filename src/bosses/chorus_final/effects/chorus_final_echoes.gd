class_name ChorusFinalEchoes
extends Node3D
## Copies of light it leaves where it was, as it rushes or vanishes. They stay in the world and fade.

var _echoes: Array[Dictionary] = []


func _init() -> void:
	top_level = true
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF


## Leaves a copy of `source` as it stands, moved by `shift`, gone after `life` seconds.
func leave(source: Node3D, color: Color, life: float = 0.35, shift := Vector3.ZERO) -> void:
	var copy := source.duplicate() as Node3D
	add_child(copy)
	copy.global_transform = source.global_transform
	copy.global_position += shift
	var light := CelMaterials.hologram(color, 0.7)
	for mesh: MeshInstance3D in copy.find_children("*", "MeshInstance3D", true, false):
		mesh.material_override = light
		mesh.material_overlay = null
		mesh.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_echoes.append({"node": copy, "light": light, "age": 0.0, "life": life})


func fade(delta: float) -> void:
	for index in range(_echoes.size() - 1, -1, -1):
		var echo := _echoes[index]
		echo["age"] += delta
		var share: float = echo["age"] / echo["life"]
		if share >= 1.0:
			(echo["node"] as Node).queue_free()
			_echoes.remove_at(index)
			continue
		(echo["light"] as ShaderMaterial).set_shader_parameter("strength", 0.7 * (1.0 - share))
