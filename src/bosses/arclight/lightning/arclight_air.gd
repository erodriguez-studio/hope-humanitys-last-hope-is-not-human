class_name ArclightAir
extends MeshInstance3D
## A volume of lit air, seen through from any side: light rising off the floor, or the cone between a coil
## and the floor.

const SHADER := preload("air.gdshader")

var _material := ShaderMaterial.new()


## `rising` fades upward from its foot; without it the whole height is lit.
func _init(size: Vector3, color: Color, rising: bool) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var box := BoxMesh.new()
	box.size = size
	mesh = box
	_material.shader = SHADER
	_material.set_shader_parameter("color", color)
	_material.set_shader_parameter("size", size)
	_material.set_shader_parameter("rising", 1.0 if rising else 0.0)
	material_override = _material


func set_energy(energy: float) -> void:
	visible = energy > 0.01
	_material.set_shader_parameter("energy", energy)
