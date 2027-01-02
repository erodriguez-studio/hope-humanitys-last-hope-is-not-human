class_name PortcullisModel
## PORTCULLIS on its joints: the perimeter's fortress mech, with a barred gate over its chest cannon,
## missile batteries on its shoulders and boosters and wings on its back.

const THIGH := 1.05
const SHIN := 0.9
## Height of the ankle: its feet are tall.
const SOLE := 0.7
const HIPS := THIGH + SHIN + SOLE + 0.02
## Height of the cannon above the torso joint.
const CORE := 1.1


static func build(boss: PortcullisVisual) -> void:
	var b := MeshBuilder.new()
	var hips := boss.joint(boss.body, Vector3(0, HIPS, 0))
	boss.j["hips"] = hips
	var torso := boss.joint(hips, Vector3(0, 0.24, 0))
	boss.j["torso"] = torso
	PortcullisTorso.build(b, boss, hips, torso)
	PortcullisBack.build(b, boss, torso)
	for index in 2:
		PortcullisArm.build(b, boss, torso, index)
		PortcullisLeg.build(b, boss, hips, index)
	for index in 3:
		PortcullisMissile.build(b, boss, index)
	boss.beam("cannon", torso, Vector3(0, CORE, 1.2), 5.5, 0.3, boss.tone("energy"))
