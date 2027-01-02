class_name DynamoArcs
extends Node3D
## The stray lightning that jumps from the Dynamo's core out through the gaps of its shell.

const BOLTS := 6
const REACH := 0.62

var _bolts: Array[Node3D] = []


func _init() -> void:
	var color: Color = ConfigService.enemy_palette["dynamo_energy"]
	var material := CelMaterials.glow(color.lerp(Color.WHITE, 0.45), 2.0)
	var b := MeshBuilder.new()
	for index in BOLTS:
		var bolt := Node3D.new()
		add_child(bolt)
		b.hose(material, [Vector3(0, 0, 0.22), Vector3(0.07, -0.03, REACH * 0.62), Vector3(-0.04, 0.05, REACH * 0.8),
			Vector3(0.02, 0.01, REACH)], 0.012, 4)
		b.build(bolt)
		_bolts.append(bolt)


## `amount` 0 to 1 is how many are alive; they jump to a new place many times a second.
func crackle(amount: float, time: float) -> void:
	var tick := floorf(time * 16.0)
	for index in _bolts.size():
		var seed := tick * 2.3 + index * 4.1
		_bolts[index].visible = fposmod(sin(seed * 12.9898) * 43758.5453, 1.0) < 0.3 + amount * 0.7
		_bolts[index].rotation = Vector3(sin(seed * 3.7) * 1.1, TAU * index / BOLTS + sin(seed) * 0.8, seed)
