class_name HopeCloth
## Torn cloth hanging from the belt on the right, one strip per joint of the chain.

const STRIPS: Array = [
	[-0.018, 0.012, 0.02, 0.012, 0.042, -0.152, -0.034, -0.152],
	[-0.034, 0.012, 0.042, 0.012, 0.07, -0.152, -0.05, -0.146],
	[-0.05, 0.012, 0.07, 0.012, 0.08, -0.095, 0.064, -0.152, 0.03, -0.13, -0.068, -0.16],
	[-0.068, 0.012, 0.064, 0.012, 0.062, -0.16, 0.038, -0.12, 0.03, -0.22, 0.009, -0.14, -0.003, -0.165, -0.021, -0.052, -0.04, -0.13, -0.06, -0.11, -0.085, -0.192, -0.064, -0.06],
]


static func build(rig: HopeRig, palette: HopePalette) -> void:
	var b := MeshBuilder.new()
	for index in rig.cloth.size():
		b.plate(palette.cloth, MeshBuilder.outline(STRIPS[index]), 0.009, MeshBuilder.place(0, 0, 0, -0.45), 0.002)
		var crease := MeshBuilder.outline([-0.012, 0.0, 0.002, -0.02, -0.006, -0.13])
		b.plate(palette.frame, crease, 0.003, MeshBuilder.place(-0.008, 0, 0.004, -0.45), 0.001)
		b.build(rig.cloth[index])
