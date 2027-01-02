class_name ArclightHaze
extends MeshInstance3D
## The light a discharge throws on the floor under it, `size` wide and deep.

const SHADER := preload("haze.gdshader")

var _material := ShaderMaterial.new()


func _init(size: Vector2, color: Color) -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	var sheet := PlaneMesh.new()
	sheet.size = size
	mesh = sheet
	_material.shader = SHADER
	_material.set_shader_parameter("color", color)
	_material.set_shader_parameter("size", size)
	material_override = _material


func set_energy(energy: float) -> void:
	visible = energy > 0.01
	_material.set_shader_parameter("energy", energy)
