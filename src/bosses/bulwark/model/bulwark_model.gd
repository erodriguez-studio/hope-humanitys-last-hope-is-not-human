class_name BulwarkModel
## Geometry of BULWARK on a BulwarkRig: an olive siege mech with a crested head between stacked
## pauldrons, a winged tower shield, a long mortar over its back and heavy clawed legs.

## Mouth of the tube, from the mortar's joint.
const MORTAR_MOUTH := Vector3(0, 0.66, -0.16)


static func build(rig: BulwarkRig, palette: EnemyPalette) -> void:
	var b := MeshBuilder.new()
	BulwarkBody.build(b, rig, palette)
	BulwarkShield.build(b, rig, palette)
	BulwarkWeapons.build(b, rig, palette)
	for index in 2:
		BulwarkLeg.build(b, rig, palette, index)
