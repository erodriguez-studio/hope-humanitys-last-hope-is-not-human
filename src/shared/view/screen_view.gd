class_name ScreenView
## What the player can see is all that is in play: nothing shoots or is hit from off screen.


## Whether any of a span `half_width` to each side of `point` is on screen. True without a camera.
static func shows(node: Node3D, point: Vector3, half_width := 0.0) -> bool:
	var camera := node.get_viewport().get_camera_3d()
	if camera == null:
		return true
	for offset: float in [0.0, -half_width, half_width]:
		if camera.is_position_in_frustum(point + Vector3(offset, 0, 0)):
			return true
	return false
