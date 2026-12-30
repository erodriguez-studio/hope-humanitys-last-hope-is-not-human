class_name DividerProps
## The wall and girder between two zones: it hides the hard edge where one backdrop gives way to the
## next, so the change reads as going through a structure.


## Centred on the edge and `height` tall from its base.
static func wall(root: Node3D, width: float, height: float) -> void:
	PropKit.box(root, Vector3(width, height, 0.3), Vector3(0, height / 2.0, 0), PropKit.CONCRETE)
	# Steel girder down both sides.
	for side: float in [-0.5, 0.5]:
		PropKit.box(root, Vector3(0.18, height, 0.36), Vector3(side * width, height / 2.0, 0), PropKit.STEEL)
	for index in int(height / 2.0):
		PropKit.box(root, Vector3(width, 0.14, 0.34), Vector3(0, 1.4 + index * 2.0, 0), PropKit.TRIM)
