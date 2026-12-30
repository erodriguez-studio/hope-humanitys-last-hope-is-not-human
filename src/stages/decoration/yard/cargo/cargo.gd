class_name Cargo
## Freight nobody collected: crates on a pallet and steel drums, one of them tipped over.

const WOOD := Color(0.23, 0.16, 0.12)
const WOOD_EDGE := Color(0.29, 0.21, 0.15)
const DRUMS: Array[Color] = [Color(0.13, 0.2, 0.34), Color(0.27, 0.13, 0.1), Color(0.14, 0.23, 0.2)]
const BAND := Color(0.08, 0.1, 0.18)
const TARP := Color(0.11, 0.17, 0.2)


static func build(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	ContactShadow.add(root, Vector2(width * 1.2, 1.5), Vector3.ZERO)
	var stack := Sculpt.new()
	var side := height * 0.55
	var x := -width / 2.0 + side / 2.0
	_pallet(stack, Vector3(x + side * 0.45, 0, 0), side * 2.1)
	_crate(stack, Vector3(x, 0.14, 0), side, random.randf_range(-0.12, 0.12))
	_crate(stack, Vector3(x + side * 0.98, 0.14, 0.05), side * 0.82, random.randf_range(-0.2, 0.2))
	_crate(stack, Vector3(x + side * 0.3, 0.14 + side, -0.04), side * 0.68, random.randf_range(-0.3, 0.3))
	var drum := height * 0.24
	var tall := height * 0.62
	var at := width / 2.0 - drum * 3.0
	for index in 2:
		_drum(stack, Vector3(at + index * drum * 2.15, tall / 2.0, -0.1 + index * 0.2), drum, tall, DRUMS[random.randi_range(0, 2)], Vector3.ZERO)
	# One on its side, with what leaked from it.
	_drum(stack, Vector3(at + drum * 0.8, drum, 0.62), drum, tall, DRUMS[random.randi_range(0, 2)], Vector3(0, 0, PI / 2.0))
	stack.commit(root, root.position.y)


static func _pallet(stack: Sculpt, at: Vector3, width: float) -> void:
	for level: float in [0.025, 0.115]:
		stack.box(WOOD_EDGE, Vector3(width, 0.04, 0.9), at + Vector3(0, level, 0))
	for x: float in [-0.45, 0.0, 0.45]:
		stack.box(WOOD.darkened(0.2), Vector3(width * 0.09, 0.07, 0.86), at + Vector3(x * width, 0.07, 0))


## A plank box with its corner frame and a diagonal brace.
static func _crate(stack: Sculpt, at: Vector3, side: float, yaw: float) -> void:
	var basis := Basis.from_euler(Vector3(0, yaw, 0))
	var middle := at + Vector3(0, side / 2.0, 0)
	stack.box(WOOD, Vector3(side, side, side * 0.85), middle, Vector3(0, yaw, 0), 0.02)
	var face := side * 0.425 + 0.015
	var rail := side * 0.11
	for edge: float in [-1.0, 1.0]:
		stack.box(WOOD_EDGE, Vector3(side, rail, 0.03), middle + basis * Vector3(0, edge * (side - rail) / 2.0, face), Vector3(0, yaw, 0), 0.008)
		stack.box(WOOD_EDGE, Vector3(rail, side - rail * 2.0, 0.03), middle + basis * Vector3(edge * (side - rail) / 2.0, 0, face), Vector3(0, yaw, 0), 0.008)
	stack.box(WOOD_EDGE, Vector3(side * 1.05, rail * 0.8, 0.02), middle + basis * Vector3(0, 0, face - 0.006), Vector3(0, yaw, PI / 4.0), 0.006)


static func _drum(stack: Sculpt, at: Vector3, radius: float, tall: float, color: Color, turn: Vector3) -> void:
	var basis := Basis.from_euler(turn)
	stack.rust = 0.3
	stack.cylinder(color, radius, tall, at, turn, 14)
	stack.rust = 0.0
	for level: float in [-0.48, -0.17, 0.17, 0.48]:
		stack.cylinder(BAND, radius * 1.05, tall * 0.045, at + basis * Vector3(0, level * tall, 0), turn, 14)
