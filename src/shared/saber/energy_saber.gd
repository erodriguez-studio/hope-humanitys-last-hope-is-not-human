class_name EnergySaber
## A saber of light: a straight round beam, white at its heart and colored around it, with a rounded tip.
## It runs down the -Y of its root from the root's origin.

## Radius of the white heart, of the solid color around it and of the glow round both.
const HEART := 0.028
const EDGE := 0.048
const GLOW := 0.12


## Returns its root, under `parent` at `at`: scaling it along Y draws the saber out, and along X and Z
## makes it swell.
static func build(parent: Node3D, color: Color, length: float, at := Vector3.ZERO) -> Node3D:
	var root := Node3D.new()
	root.position = at
	parent.add_child(root)
	var middle := Vector3(0, -length / 2.0, 0)
	Shapes.add(root, _capsule(HEART, length), middle, CelMaterials.glow(color.lerp(Color.WHITE, 0.85), 2.4))
	var edge := StandardMaterial3D.new()
	edge.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	edge.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	edge.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	edge.albedo_color = Color(color, 0.75)
	Shapes.add(root, _capsule(EDGE, length + EDGE - HEART), middle, edge)
	Shapes.add(root, _capsule(GLOW, length + GLOW), middle, CelMaterials.beam(color, 0.05))
	# The flare where it leaves its emitter.
	Shapes.sphere(root, 0.09, Vector3(0, -0.02, 0), CelMaterials.beam(color, 0.25))
	return root


static func _capsule(radius: float, height: float) -> CapsuleMesh:
	var result := CapsuleMesh.new()
	result.radius = radius
	result.height = height
	result.radial_segments = 16
	result.rings = 4
	return result
