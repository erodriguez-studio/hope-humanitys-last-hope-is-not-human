class_name ArclightModel
## ARCLIGHT on its joints: a slim maintenance mecha with two Tesla coils and three fingered hands.

const THIGH := 0.84
const SHIN := 1.08
## Height of the ankle over the sole.
const SOLE := 0.45
const HIPS := THIGH + SHIN + SOLE + 0.02
## How far each leg stands out from the hips, in radians.
const SPLAY := 0.13
const HOVER_ARC := Vector3(0, 0.5, 0.7)


static func build(boss: ArclightVisual) -> void:
	var b := MeshBuilder.new()
	var hips := boss.joint(boss.body, Vector3(0, HIPS, 0))
	boss.j["hips"] = hips
	var torso := boss.joint(hips, Vector3(0, 0.17, 0))
	boss.j["torso"] = torso
	ArclightTorso.build(b, boss, hips, torso)
	for index in 2:
		ArclightCoil.build(b, boss, torso, index)
		ArclightArm.build(b, boss, torso, index)
		ArclightLeg.build(b, boss, hips, index)
	boss.beam("arc", torso, HOVER_ARC, 3.4, 0.07, boss.tone("energy"))
	for index in 3:
		boss.beam("floor%d" % index, boss.body, Vector3(0, 0.06, 1.0 + index * 1.3), 0.7, 0.09, boss.tone("energy"))
