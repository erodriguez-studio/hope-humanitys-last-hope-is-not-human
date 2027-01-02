class_name LandcrusherModel
## Geometry of LANDCRUSHER on its rig, after reference/landcrusher_concept.png.


static func build(rig: LandcrusherRig, palette: LandcrusherPalette) -> void:
	var b := MeshBuilder.new()
	LandcrusherBody.build(b, rig, palette)
	LandcrusherClawArm.build(b, rig, palette)
	LandcrusherHammerArm.build(b, rig, palette)
	for index in 2:
		LandcrusherLeg.build(b, rig, palette, index)
