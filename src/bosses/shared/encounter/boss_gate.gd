class_name BossGate
extends Node3D
## The metal gate at the way out of the sewers: a deep steel pylon behind the route, a header with the
## winch that meets the roof, and a blast door that drops to shut Hope in. Nothing of the frame stands
## in front of the route.

const HEIGHT := 4.3
## How far up the door waits, hidden in the roof above the frame.
const RAISED := 4.5
## Half the depth of the door, inside the face of the roof that hides it when raised.
const HALF := 1.48
## The pylon's face toward the camera, and where the header's face stands over the route.
const PYLON_FRONT := -1.56
const PYLON_BACK := -2.9
const HEADER_FRONT := 1.62

const STEEL := Color(0.17, 0.22, 0.36)
const PLATE := Color(0.12, 0.15, 0.27)
const CONCRETE := Color(0.17, 0.18, 0.27)
const DARK := Color(0.02, 0.025, 0.05)
const HAZARD := Color(0.66, 0.45, 0.06)

## Its finish; Stage 00 keeps the navy steel of the sewers.
var steel := STEEL
var plate := PLATE
var concrete := CONCRETE

var _door := AnimatableBody3D.new()


func _ready() -> void:
	_frame()
	_door.position.y = RAISED
	_door.sync_to_physics = false
	add_child(_door)
	var shape := BoxShape3D.new()
	shape.size = Vector3(0.5, HEIGHT, 3.0)
	var collision := CollisionShape3D.new()
	collision.shape = shape
	collision.position.y = HEIGHT / 2.0
	_door.add_child(collision)
	_leaf()


## 0 is open, 1 is shut.
func close(amount: float) -> void:
	_door.position.y = RAISED * (1.0 - clampf(amount, 0.0, 1.0))


func _frame() -> void:
	var piece := Sculpt.new(0.9)
	piece.rust = 0.1
	var deep := PYLON_FRONT - PYLON_BACK
	var middle := (PYLON_FRONT + PYLON_BACK) / 2.0
	# The pylon: a concrete body with a steel face and the channel the door runs in.
	piece.box(concrete, Vector3(1.2, HEIGHT, deep), Vector3(-0.15, HEIGHT / 2.0, middle))
	piece.box(concrete.lightened(0.08), Vector3(1.42, 0.34, deep + 0.16), Vector3(-0.15, 0.17, middle + 0.08))
	piece.box(plate, Vector3(0.78, HEIGHT - 0.6, 0.07), Vector3(-0.3, HEIGHT / 2.0 + 0.1, PYLON_FRONT + 0.03))
	for x: float in [-0.33, 0.33]:
		piece.box(steel.lightened(0.14), Vector3(0.1, HEIGHT, 0.2), Vector3(x + 0.05, HEIGHT / 2.0, PYLON_FRONT + 0.02))
	_chevrons(piece, Vector3(-0.3, 0.75, PYLON_FRONT + 0.1), 0.72, 0.56)
	for level in 6:
		for x: float in [-0.62, 0.02]:
			piece.disc(steel.lightened(0.28), 0.035, 0.05, Vector3(x, 1.35 + level * 0.44, PYLON_FRONT + 0.07), 8)
	# The header: a box beam from behind the pylon to over the route, with the winch drum on top.
	var span := HEADER_FRONT - PYLON_BACK
	var at := (HEADER_FRONT + PYLON_BACK) / 2.0
	piece.box(steel, Vector3(1.1, 0.72, span), Vector3(-0.25, HEIGHT + 0.36, at))
	piece.box(plate, Vector3(1.24, 0.14, span + 0.08), Vector3(-0.27, HEIGHT + 0.07, at))
	piece.box(concrete, Vector3(1.28, 0.24, span + 0.1), Vector3(-0.28, HEIGHT + 0.84, at))
	_chevrons(piece, Vector3(-0.25, HEIGHT + 0.42, HEADER_FRONT + 0.01), 1.04, 0.4)
	for x: float in [-0.66, 0.2]:
		piece.disc(steel.lightened(0.28), 0.04, 0.05, Vector3(x, HEIGHT + 0.64, HEADER_FRONT + 0.02), 8)
	piece.rust = 0.3
	piece.cylinder(plate, 0.3, 1.3, Vector3(-0.25, HEIGHT + 0.42, PYLON_BACK - 0.1), Vector3(0, 0, PI / 2.0), 14)
	piece.path(DARK, PackedVector3Array([Vector3(-0.7, HEIGHT + 0.3, PYLON_FRONT + 0.05), Vector3(-0.74, 2.9, PYLON_FRONT + 0.07), Vector3(-0.66, 1.5, PYLON_FRONT + 0.07)]), 0.035)
	piece.box(plate, Vector3(0.3, 0.4, 0.14), Vector3(-0.66, 1.35, PYLON_FRONT + 0.08))
	piece.glow(Color(0.5, 0.95, 0.65), Vector3(0.07, 0.07, 0.02), Vector3(-0.66, 1.45, PYLON_FRONT + 0.16), Vector3.ZERO, 0.9)
	# The hood of the lamp.
	piece.box(plate, Vector3(0.34, 0.1, 0.3), Vector3(0.26, HEIGHT - 0.22, PYLON_FRONT + 0.16))
	piece.box(plate, Vector3(0.24, 0.3, 0.08), Vector3(0.26, HEIGHT - 0.4, PYLON_FRONT + 0.05))
	piece.commit(self, global_position.y)
	var lamp := WarningLamp.new()
	lamp.position = Vector3(0.26, HEIGHT - 0.4, PYLON_FRONT + 0.16)
	lamp.color = PropKit.RED
	add_child(lamp)


## A hazard band painted flat on a face that looks at the camera.
func _chevrons(piece: Sculpt, at: Vector3, width: float, height: float) -> void:
	piece.box(HAZARD, Vector3(width, height, 0.04), at, Vector3.ZERO, 0.006)
	var x := -width / 2.0 + 0.1
	while x < width / 2.0 - height * 0.35:
		var lean := height * 0.34
		piece.slab(DARK, PackedVector2Array([Vector2(x - lean / 2.0, -height / 2.0), Vector2(x - lean / 2.0 + 0.11, -height / 2.0),
			Vector2(x + lean / 2.0 + 0.11, height / 2.0), Vector2(x + lean / 2.0, height / 2.0)]), 0.02, at + Vector3(0, 0, 0.025), Vector3.ZERO, 0.002)
		x += 0.28


## Ribbed steel plate, with a hazard band along the foot of its near edge.
func _leaf() -> void:
	var piece := Sculpt.new(0.8)
	piece.rust = 0.14
	piece.box(plate, Vector3(0.36, HEIGHT, HALF * 2.0), Vector3(0, HEIGHT / 2.0, 0))
	for rib in 5:
		piece.box(steel.lightened(0.06), Vector3(0.48, 0.16, HALF * 2.0), Vector3(0, 0.75 + rib * 0.75, 0))
	piece.box(steel, Vector3(0.44, HEIGHT, 0.14), Vector3(0, HEIGHT / 2.0, HALF - 0.08))
	_chevrons(piece, Vector3(0, 0.34, HALF + 0.001), 0.46, 0.6)
	piece.box(HAZARD, Vector3(0.46, 0.14, HALF * 2.0), Vector3(0, 0.07, 0))
	piece.box(DARK, Vector3(0.5, 0.7, 0.7), Vector3(0, 2.0, 0))
	piece.glow(PropKit.RED, Vector3(0.52, 0.12, 0.2), Vector3(0, 2.0, 0), Vector3.ZERO, 0.8)
	piece.commit(_door)
