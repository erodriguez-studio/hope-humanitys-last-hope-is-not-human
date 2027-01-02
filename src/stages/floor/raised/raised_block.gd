class_name RaisedBlock
## The look of a solid piece that stands on the ground or hangs over it: drawn only as big as it is,
## in the colors of its zone. No collision.


## `block` is left edge, top edge, width, height.
static func build(parent: Node3D, block: Rect2, zone: FloorDefinition) -> void:
	var material := Floor.zone_material(zone.as_kind("raised"), block.position.y)
	material.set_shader_parameter("from_x", block.position.x)
	material.set_shader_parameter("wide", block.size.x)
	material.set_shader_parameter("tall", block.size.y)
	Shapes.box(parent, Vector3(block.size.x, block.size.y, Floor.FRONT - Floor.BACK),
			Vector3(block.position.x + block.size.x / 2.0, block.position.y - block.size.y / 2.0, (Floor.FRONT + Floor.BACK) / 2.0), material)
