class_name PropKit
## Shared pieces and colors of the zone decorations.

const WALL := Color(0.075, 0.1, 0.19)
const TRIM := Color(0.14, 0.18, 0.31)
const METAL := Color(0.05, 0.065, 0.12)
const STEEL := Color(0.2, 0.25, 0.38)
const CONCRETE := Color(0.19, 0.2, 0.27)
const RUST := Color(0.36, 0.15, 0.1)
const HAZARD := Color(0.85, 0.58, 0.08)
const AMBER := Color(1.0, 0.66, 0.25)
const GREEN := Color(0.6, 0.95, 0.68)
const RED := Color(1.0, 0.15, 0.2)


const FACET := preload("res://src/shared/rendering/facet.gdshader")


## Unlit and without the warm fog, to sit against the painted backdrop, shaded per face.
static func flat(color: Color) -> ShaderMaterial:
	var result := ShaderMaterial.new()
	result.shader = FACET
	result.set_shader_parameter("color", color)
	return result


## `roll` tilts the box on the screen plane.
static func box(root: Node3D, size: Vector3, at: Vector3, color: Color, roll: float = 0.0) -> MeshInstance3D:
	var result := Shapes.box(root, size, at, flat(color))
	result.rotation.z = roll
	return result


## Upright cylinder; `top` scales the upper radius.
static func tube(root: Node3D, radius: float, height: float, at: Vector3, color: Color, top: float = 1.0) -> MeshInstance3D:
	var mesh := CylinderMesh.new()
	mesh.bottom_radius = radius
	mesh.top_radius = radius * top
	mesh.height = height
	mesh.radial_segments = 12
	return Shapes.add(root, mesh, at, flat(color))


## A wheel or disc facing the camera.
static func disc(root: Node3D, radius: float, at: Vector3, color: Color) -> MeshInstance3D:
	var result := tube(root, radius, 0.16, at, color)
	result.rotation.x = PI / 2.0
	return result
