class_name ChorusFinalShapes
## The light its attacks are made of, shared by its fight and by the model viewer.


## A crescent in the XY plane round the origin, from angle `from` to `to`, widest in the middle and
## burning brightest on its outer edge.
static func crescent(color: Color, radius: float, width: float, from: float, to: float) -> MeshInstance3D:
	var vertices := PackedVector3Array()
	var colors := PackedColorArray()
	var steps := 24
	var pale := color.lerp(Color.WHITE, 0.6)
	for step in steps:
		var corners: Array[Vector3] = []
		var shades: Array[Color] = []
		for end in 2:
			var share := float(step + end) / steps
			var angle := lerpf(from, to, share)
			var way := Vector3(cos(angle), sin(angle), 0)
			var swell := sin(PI * share)
			for edge in 3:
				corners.append(way * (radius - width * swell * edge / 2.0))
				var shade := pale if edge == 0 else color
				shades.append(Color(shade, swell * (1.0 if edge == 0 else 0.5 if edge == 1 else 0.0)))
		for edge in 2:
			for index: int in [edge, 3 + edge, 4 + edge, edge, 4 + edge, 1 + edge]:
				vertices.append(corners[index])
				colors.append(shades[index])
	var arrays := []
	arrays.resize(Mesh.ARRAY_MAX)
	arrays[Mesh.ARRAY_VERTEX] = vertices
	arrays[Mesh.ARRAY_COLOR] = colors
	var mesh := ArrayMesh.new()
	mesh.add_surface_from_arrays(Mesh.PRIMITIVE_TRIANGLES, arrays)
	var result := MeshInstance3D.new()
	result.mesh = mesh
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.vertex_color_use_as_albedo = true
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	result.material_override = material
	result.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return result


## The wave its saber sends along the floor, facing +X, its origin at the middle of its foot and one
## metre tall before it is scaled.
static func wave(color: Color) -> Node3D:
	var root := Node3D.new()
	var blade := crescent(color, 0.62, 0.34, -1.15, 1.5)
	blade.position = Vector3(-0.28, 0.4, 0)
	root.add_child(blade)
	var inner := crescent(color.lerp(Color.WHITE, 0.5), 0.5, 0.16, -0.95, 1.3)
	inner.position = Vector3(-0.22, 0.42, 0.03)
	root.add_child(inner)
	Shapes.sphere(root, 0.22, Vector3(0.05, 0.1, 0), CelMaterials.beam(color, 0.25))
	for tail in 4:
		Shapes.sphere(root, 0.15 - tail * 0.03, Vector3(-0.35 - tail * 0.27, 0.07, 0), CelMaterials.beam(color, 0.3))
	return root


## A round from its buster, flying toward +X.
static func bolt(color: Color) -> Node3D:
	var root := Node3D.new()
	Shapes.sphere(root, 0.36, Vector3.ZERO, CelMaterials.beam(color, 0.2))
	Shapes.sphere(root, 0.17, Vector3.ZERO, CelMaterials.glow(color.lerp(Color.WHITE, 0.35), 2.6))
	for tail in 3:
		Shapes.sphere(root, 0.2 - tail * 0.045, Vector3(-0.3 - tail * 0.26, 0, 0), CelMaterials.beam(color, 0.3))
	return root


## A beam one metre long and one of radius, to be laid with `lay`.
static func tube(parent: Node3D, color: Color, core: float) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.top_radius = 1.0
	mesh.bottom_radius = 1.0
	mesh.height = 1.0
	var result := Shapes.add(parent, mesh, Vector3.ZERO, CelMaterials.beam(color, core))
	result.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return result


## Runs a `tube` from `a` to `b`, in its parent's space.
static func lay(mesh: MeshInstance3D, a: Vector3, b: Vector3, radius: float) -> void:
	var along := b - a
	var basis := Basis(Quaternion(Vector3.UP, along.normalized())) * Basis.from_scale(Vector3(radius, along.length(), radius))
	mesh.transform = Transform3D(basis, a + along / 2.0)
