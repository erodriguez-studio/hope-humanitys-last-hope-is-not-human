## What a fire leaves on a wall or a plate: a soft black stain, flat and facing the camera.

static var _blot: GradientTexture2D


static func stain(kit: DressKit, at: Vector3, size: Vector2, strength: float) -> void:
	if _blot == null:
		var fade := Gradient.new()
		fade.offsets = PackedFloat32Array([0.0, 0.45, 1.0])
		fade.colors = PackedColorArray([Color(1, 1, 1, 1), Color(1, 1, 1, 0.8), Color(1, 1, 1, 0)])
		_blot = GradientTexture2D.new()
		_blot.gradient = fade
		_blot.fill = GradientTexture2D.FILL_RADIAL
		_blot.fill_from = Vector2(0.5, 0.5)
		_blot.fill_to = Vector2(0.5, 0.0)
	var quad := QuadMesh.new()
	quad.size = size
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = Color(0.0, 0.0, 0.0, strength)
	material.albedo_texture = _blot
	material.disable_fog = true
	# Over the paint it lies on, under smoke and glass.
	material.render_priority = -1
	var result := Shapes.add(kit.root, quad, Vector3.ZERO, material)
	result.transform = kit.piece.frame * Transform3D(Basis.IDENTITY, at)
	result.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
