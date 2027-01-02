class_name RipperSwoosh
extends MeshInstance3D
## The smear of light the Ripper's blade leaves as it cuts down, standing in its side view.

const TIME := 0.22
const STEPS := 16
## Angles from forward toward up that the cut sweeps, and how far from the shoulder.
const ARC := Vector2(2.3, -0.75)
const INNER := 0.9
const OUTER := 1.5

var _material := StandardMaterial3D.new()


func _init() -> void:
	var color: Color = ConfigService.enemy_palette["ripper_blade"]
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	for step in STEPS:
		var corners: Array[Vector3] = []
		var tints: Array[Color] = []
		for edge: int in [step, step + 1]:
			var share := float(edge) / STEPS
			var angle := lerpf(ARC.x, ARC.y, share)
			var out := Vector3(0, sin(angle), cos(angle))
			# Thin at the start of the stroke, wide where it lands.
			corners.append(out * lerpf(OUTER - 0.12, INNER, share))
			corners.append(out * OUTER)
			tints.append(Color(color, 0.0))
			tints.append(Color(color.lerp(Color.WHITE, share * 0.6), share))
		for index: int in [0, 1, 3, 0, 3, 2]:
			vertices.append(corners[index])
			colors.append(tints[index])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	var result := ArrayMesh.new()
	result.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	mesh = result
	_material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	_material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	_material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	_material.cull_mode = BaseMaterial3D.CULL_DISABLED
	_material.vertex_color_use_as_albedo = true
	material_override = _material
	position = Vector3(-0.3, 1.15, 0.2)
	visible = false


## `age` seconds since the cut began; outside its short life it is hidden.
func show_at(age: float) -> void:
	visible = age >= 0.0 and age < TIME
	_material.albedo_color.a = 1.0 - clampf(age / TIME, 0.0, 1.0)
