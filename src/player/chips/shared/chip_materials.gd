class_name ChipMaterials
## The unshaded, additive energy the chip effects are drawn with.


static func energy(color: Color) -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.depth_draw_mode = BaseMaterial3D.DEPTH_DRAW_DISABLED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.albedo_color = color
	return material


## A thin ring facing the camera.
static func ring(parent: Node3D, color: Color, radius: float, width: float, at := Vector3.ZERO) -> MeshInstance3D:
	var mesh := TorusMesh.new()
	mesh.inner_radius = radius - width
	mesh.outer_radius = radius
	var result := Shapes.add(parent, mesh, at, energy(color))
	result.rotation.x = PI / 2.0
	result.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	result.reset_physics_interpolation()
	return result
