class_name Shapes
## Builds the primitive meshes used as placeholder art.


static func material(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var result := StandardMaterial3D.new()
	result.albedo_color = color
	result.roughness = 0.55
	result.metallic = 0.25
	if glow > 0.0:
		result.emission_enabled = true
		result.emission = color
		result.emission_energy_multiplier = glow
	return result


static func add(parent: Node3D, mesh: Mesh, position: Vector3, mat: Material) -> MeshInstance3D:
	var instance := MeshInstance3D.new()
	instance.mesh = mesh
	instance.position = position
	instance.material_override = mat
	parent.add_child(instance)
	return instance


static func box(parent: Node3D, size: Vector3, position: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := BoxMesh.new()
	mesh.size = size
	return add(parent, mesh, position, mat)


static func capsule(parent: Node3D, radius: float, height: float, position: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := CapsuleMesh.new()
	mesh.radius = radius
	mesh.height = height
	return add(parent, mesh, position, mat)


static func sphere(parent: Node3D, radius: float, position: Vector3, mat: Material) -> MeshInstance3D:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	return add(parent, mesh, position, mat)


## Cel shaded with a dark outline, like the concept art.
static func toon(color: Color, glow: float = 0.0) -> StandardMaterial3D:
	var result := material(color, glow)
	result.metallic = 0.0
	result.roughness = 0.9
	result.diffuse_mode = BaseMaterial3D.DIFFUSE_TOON
	result.specular_mode = BaseMaterial3D.SPECULAR_DISABLED
	if glow == 0.0:
		var outline := StandardMaterial3D.new()
		outline.albedo_color = Color(0.03, 0.02, 0.03)
		outline.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
		outline.cull_mode = BaseMaterial3D.CULL_FRONT
		outline.grow = true
		outline.grow_amount = 0.008
		result.next_pass = outline
	return result


## Faceted, tapered block: `size` is measured at the bottom, `top` scales the upper face.
static func plate(parent: Node3D, size: Vector3, position: Vector3, mat: Material, top: float = 1.0, sides: int = 6) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = 0.5
	mesh.top_radius = 0.5 * top
	mesh.height = 1.0
	mesh.radial_segments = sides
	mesh.rings = 0
	var tool := SurfaceTool.new()
	tool.create_from(mesh, 0)
	tool.deindex()
	tool.generate_normals()
	# Sizing the vertices instead of the node keeps the outline width even.
	var data := MeshDataTool.new()
	data.create_from_surface(tool.commit(), 0)
	for index in data.get_vertex_count():
		data.set_vertex(index, data.get_vertex(index) * size)
		data.set_vertex_normal(index, (data.get_vertex_normal(index) / size).normalized())
	var result := ArrayMesh.new()
	data.commit_to_surface(result)
	return add(parent, result, position, mat)
