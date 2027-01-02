class_name CustodianModel
## CUSTODIAN on its joints: a tall keeper with an amber core in its chest, claws for hands and the growth
## it contained climbing over it.

const THIGH := 0.92
const SHIN := 0.72
const SOLE := 0.36
const HIPS := THIGH + SHIN + SOLE + 0.02


static func build(boss: CustodianVisual) -> void:
	var b := MeshBuilder.new()
	var hips := boss.joint(boss.body, Vector3(0, HIPS, 0))
	boss.j["hips"] = hips
	var torso := boss.joint(hips, Vector3(0, 0.12, 0))
	boss.j["torso"] = torso
	CustodianTorso.build(b, boss, hips, torso)
	CustodianGrowth.build(b, boss, torso)
	for index in 2:
		CustodianArm.build(b, boss, torso, index)
		CustodianLeg.build(b, boss, hips, index)
