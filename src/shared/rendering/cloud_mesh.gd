class_name CloudMesh
## A camera-facing square with a ragged, soft-edged noise blot, for particle puffs.


static func create() -> QuadMesh:
	var noise := FastNoiseLite.new()
	noise.seed = 7
	noise.frequency = 0.06
	var image := Image.create_empty(64, 64, false, Image.FORMAT_RGBA8)
	for y in 64:
		for x in 64:
			var edge := clampf(1.0 - Vector2(x - 31.5, y - 31.5).length() / 31.5, 0.0, 1.0)
			var grain := clampf(0.65 + noise.get_noise_2d(x, y), 0.0, 1.0)
			image.set_pixel(x, y, Color(1, 1, 1, clampf(edge * grain * 1.6, 0.0, 1.0)))
	var material := StandardMaterial3D.new()
	material.albedo_texture = ImageTexture.create_from_image(image)
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.billboard_keep_scale = true
	material.vertex_color_use_as_albedo = true
	material.proximity_fade_enabled = true
	material.proximity_fade_distance = 0.2
	var mesh := QuadMesh.new()
	mesh.material = material
	return mesh
