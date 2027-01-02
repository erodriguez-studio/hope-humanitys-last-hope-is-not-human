class_name ForemanModel
## FOREMAN on its joints: an assembly mecha with a bay in its chest, a press for one arm, a welder for
## the other and two cranes spread from its back.

const THIGH := 0.7
const SHIN := 0.85
## Height of the ankle over the sole.
const SOLE := 0.32
const HIPS := THIGH + SHIN + SOLE + 0.02


static func build(boss: ForemanVisual) -> void:
	var b := MeshBuilder.new()
	var hips := boss.joint(boss.body, Vector3(0, HIPS, 0))
	boss.j["hips"] = hips
	var torso := boss.joint(hips, Vector3(0, 0.14, 0))
	boss.j["torso"] = torso
	ForemanTorso.build(b, boss, hips, torso)
	ForemanBay.build(b, boss, torso)
	ForemanPress.build(b, boss, torso)
	ForemanWelder.build(b, boss, torso)
	for index in 2:
		ForemanCrane.build(b, boss, torso, index)
		ForemanLeg.build(b, boss, hips, index)
		ForemanDrone.build(b, boss, index)
