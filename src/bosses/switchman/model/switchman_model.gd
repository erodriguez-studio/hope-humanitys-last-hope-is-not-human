class_name SwitchmanModel
## SWITCHMAN on its joints: a shunting locomotive stood up as a mecha.

const THIGH := 0.55
const SHIN := 1.0
## Height of the ankle over the sole.
const SOLE := 0.32
const HIPS := THIGH + SHIN + SOLE + 0.02


static func build(boss: SwitchmanVisual) -> void:
	var b := MeshBuilder.new()
	var hips := boss.joint(boss.body, Vector3(0, HIPS, 0))
	boss.j["hips"] = hips
	var torso := boss.joint(hips, Vector3(0, 0.14, 0))
	boss.j["torso"] = torso
	SwitchmanTorso.build(b, boss, hips, torso)
	for index in 2:
		SwitchmanArm.build(b, boss, torso, index)
		SwitchmanLeg.build(b, boss, hips, index)
