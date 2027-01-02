class_name DespairFist
## DESPAIR's free hand clenched, for its punch: Hope's has no fist. A karate fist: the fingers rolled into
## the palm, flat knuckles in front and the thumb folded across them. It hides until the punch.


static func build(wrist: Node3D, palette: HopePalette) -> Node3D:
	var b := MeshBuilder.new()
	b.box(palette.suit, Vector3(0.05, 0.066, 0.08), MeshBuilder.place(0.004, -0.036, 0), 0.012)
	# The plate on the back of her hand.
	b.plate(palette.armor, MeshBuilder.outline([-0.034, -0.013, 0.032, -0.004, 0.044, -0.045, 0.012, -0.062, -0.034, -0.05]),
		0.016, MeshBuilder.place(0.03, 0, 0, PI / 2.0), 0.005, 0.004)
	# Each finger: out to the knuckle, across the front and back into the palm.
	for finger in 4:
		var z := 0.0306 - finger * 0.0204
		b.box(palette.frame, Vector3(0.052, 0.026, 0.019), MeshBuilder.place(-0.005, -0.08, z), 0.006)
		b.box(palette.frame, Vector3(0.022, 0.036, 0.019), MeshBuilder.place(-0.031, -0.059, z), 0.006)
		b.box(palette.armor, Vector3(0.022, 0.012, 0.017), MeshBuilder.place(0.012, -0.09, z), 0.003)
	# The thumb, from the heel of the hand over the first two fingers.
	b.box(palette.armor, Vector3(0.028, 0.034, 0.026), MeshBuilder.place(-0.022, -0.03, 0.04), 0.007)
	b.box(palette.frame, Vector3(0.022, 0.022, 0.056), MeshBuilder.place(-0.047, -0.05, 0.018), 0.007)
	var fist := Node3D.new()
	wrist.add_child(fist)
	b.build(fist)
	fist.visible = false
	return fist
