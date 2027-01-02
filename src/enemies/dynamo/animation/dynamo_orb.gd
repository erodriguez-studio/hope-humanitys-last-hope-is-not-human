class_name DynamoOrb
extends Node3D
## The ball of electricity: it grows while the Dynamo charges and drifts away once thrown.

const RADIUS := 0.26
const ARCS := 7

var _arcs: Array[Node3D] = []
var _light := OmniLight3D.new()


func _init() -> void:
	var color: Color = ConfigService.enemy_palette["dynamo_energy"]
	Shapes.sphere(self, RADIUS * 0.55, Vector3.ZERO, CelMaterials.glow(color.lerp(Color.WHITE, 0.6), 2.6))
	Shapes.sphere(self, RADIUS * 1.5, Vector3.ZERO, CelMaterials.beam(color, 0.2))
	var material := CelMaterials.glow(color.lerp(Color.WHITE, 0.3), 2.2)
	var b := MeshBuilder.new()
	for index in ARCS:
		var arc := Node3D.new()
		add_child(arc)
		# A crooked bolt from the heart to the surface.
		b.box(material, Vector3(0.018, 0.018, RADIUS * 0.8), MeshBuilder.place(0.02, 0, RADIUS * 0.45, 0.25), 0.003)
		b.box(material, Vector3(0.014, 0.014, RADIUS * 0.6), MeshBuilder.place(0, 0.02, RADIUS * 1.0, -0.4, 0.3), 0.003)
		b.build(arc)
		_arcs.append(arc)
	_light.light_color = color
	_light.omni_range = 2.2
	add_child(_light)
	visible = false


## `size` 0 hides it. The arcs jump about twenty times a second.
func update(size: float, time: float) -> void:
	visible = size > 0.01
	scale = Vector3.ONE * maxf(size, 0.01)
	_light.light_energy = size * 1.6
	var tick := floorf(time * 20.0)
	for index in _arcs.size():
		var seed := tick * 1.7 + index * 2.4
		_arcs[index].rotation = Vector3(sin(seed * 3.1) * PI, seed, cos(seed * 1.3) * PI)
