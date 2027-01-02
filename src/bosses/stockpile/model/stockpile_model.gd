class_name StockpileModel
## STOCKPILE on its joints: a forklift stood up into a heavy mecha, its tyres on the shoulders, its
## tines on the forearms and the mast and load on its back.

const THIGH := 0.5
const SHIN := 0.6
const SOLE := 0.22
const HIPS := THIGH + SHIN + SOLE + 0.02


static func build(boss: StockpileVisual) -> void:
	var b := MeshBuilder.new()
	var hips := boss.joint(boss.body, Vector3(0, HIPS, 0))
	boss.j["hips"] = hips
	var torso := boss.joint(hips, Vector3(0, 0.14, 0))
	boss.j["torso"] = torso
	StockpileTorso.build(b, boss, hips, torso)
	StockpileLoad.build(b, boss, torso)
	for index in 2:
		StockpileArm.build(b, boss, torso, index)
		StockpileLeg.build(b, boss, hips, index)
