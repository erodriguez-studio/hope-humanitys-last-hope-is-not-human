class_name ArchivistVisual
extends BossVisual
## ARCHIVIST: a floating black sphere computer. Data runs over its shell, hologram windows hang around
## it and it opens on a column of memory discs.

## The material of its shell, and every material that shows data.
var shell: ShaderMaterial
## In a fight, how far along the arena from it each false copy stands.
var copy_offsets := PackedFloat32Array([-4.0, 4.0])
var screens: Array[ShaderMaterial] = []


func kind() -> String:
	return "archivist"


func attack_names() -> Array[String]:
	return ["Copies", "Sweep", "Teleport"]


## It implodes instead of coming apart.
func blast_at() -> float:
	return 100.0


func portrait_point() -> Vector3:
	return j["core"].global_position


func portrait_framing() -> float:
	return 1.8 * v("size")


func viewer_framing() -> Vector2:
	return Vector2(2.3, 11.0) * v("size")


## A material of one of its data shaders, in its colors.
func screen(shader: Shader) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = shader
	result.set_shader_parameter("text", tone("energy"))
	result.set_shader_parameter("warning", ConfigService.enemy_palette["eye"])
	screens.append(result)
	return result


func _build() -> void:
	scale = Vector3.ONE * v("size")
	ArchivistModel.build(self)


func _animate(_delta: float) -> void:
	ArchivistAnimator.pose(self)
