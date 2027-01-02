class_name ChorusFinalModel
## The joints of CHORUS's final form and everything built on them. Index 0 of a pair is its right side
## (-X), which carries the buster; index 1 its left (+X), which carries the saber.

const HIPS := Vector3(0, 1.98, 0)
## Where the gem of its chest rests.
const CORE := Vector3(0, 2.6, 0.17)
const UPPER_ARM := 0.45
const FOREARM := 0.42
const THIGH := 0.74
const SHIN := 1.02
## How far over its sole the ankle stands.
const ANKLE := 0.2


static func side(index: int) -> float:
	return -1.0 if index == 0 else 1.0


static func build(boss: ChorusFinalVisual) -> void:
	_joints(boss)
	var b := MeshBuilder.new()
	ChorusFinalHead.build(b, boss)
	ChorusFinalTorso.build(b, boss)
	for index in 2:
		ChorusFinalArms.build(b, boss, index)
		ChorusFinalLegs.build(b, boss, index)
	ChorusFinalArms.saber(b, boss)
	ChorusFinalBuster.build(b, boss)
	ChorusFinalSkirt.build(b, boss)
	ChorusFinalOrbs.build(b, boss)


## A jagged split in a plate, lit from inside, through `points`.
static func crack(b: MeshBuilder, material: Material, points: Array, radius: float = 0.006) -> void:
	for index in points.size() - 1:
		# It thins out to its ends.
		var thick := radius * (1.0 if index > 0 and index < points.size() - 2 else 0.65)
		b.rod(material, points[index], points[index + 1], thick, 4)


static func _joints(boss: ChorusFinalVisual) -> void:
	var j := boss.j
	j["root"] = boss.joint(boss.body, Vector3.ZERO)
	j["hips"] = boss.joint(j["root"], HIPS)
	j["spine"] = boss.joint(j["hips"], Vector3(0, 0.14, -0.01))
	j["chest"] = boss.joint(j["spine"], Vector3(0, 0.26, 0.01))
	j["neck"] = boss.joint(j["chest"], Vector3(0, 0.36, -0.02))
	j["head"] = boss.joint(j["neck"], Vector3(0, 0.13, 0.02))
	for index in 2:
		var x := side(index)
		var shoulder := Vector3(x * 0.31, 0.24, -0.02)
		j["pauldron%d" % index] = boss.joint(j["chest"], shoulder)
		j["shoulder%d" % index] = boss.joint(j["chest"], shoulder)
		j["elbow%d" % index] = boss.joint(j["shoulder%d" % index], Vector3(0, -UPPER_ARM, 0))
		j["wrist%d" % index] = boss.joint(j["elbow%d" % index], Vector3(0, -FOREARM, 0))
		j["thigh%d" % index] = boss.joint(j["hips"], Vector3(x * 0.15, -0.02, 0))
		j["knee%d" % index] = boss.joint(j["thigh%d" % index], Vector3(0, -THIGH, 0))
		j["ankle%d" % index] = boss.joint(j["knee%d" % index], Vector3(0, -SHIN, 0))
