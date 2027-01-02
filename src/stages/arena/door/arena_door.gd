class_name ArenaDoor
extends Node3D
## The blast door in the far wall of a boss's room, sealed until something comes through it: it rises into
## the wall and shows a dark passage. Its origin is on the floor, at the face of the wall.

const Z := -0.8
const WIDE := 3.24
const TALL := 3.4
## How far the passage runs into the wall.
const DEEP := 3.0
const ALERT := Color(1.0, 0.18, 0.14)

var _zone: DressingZone
var _leaf := Node3D.new()


func _init(zone: DressingZone) -> void:
	name = "ArenaDoor"
	_zone = zone


func _ready() -> void:
	add_child(_leaf)
	var random := RandomNumberGenerator.new()
	_frame(DressKit.new(self, random, _zone, 0.7))
	_panels(DressKit.new(_leaf, random, _zone, 0.7))


## 0 is sealed, 1 is fully up.
func open(amount: float) -> void:
	_leaf.position.y = TALL * smoothstep(0.0, 1.0, amount)


## The passage, the steel round the opening and its warning light.
func _frame(kit: DressKit) -> void:
	var steel := _zone.trim
	var dark := _zone.base.darkened(0.78)
	kit.box(dark, Vector3(DEEP, 0.06, WIDE), Vector3(DEEP / 2.0 + 0.02, -0.02, Z), Vector3.ZERO, 0.0)
	kit.box(dark, Vector3(DEEP, TALL, 0.04), Vector3(DEEP / 2.0 + 0.25, TALL / 2.0, Z - WIDE / 2.0 + 0.03), Vector3.ZERO, 0.0)
	kit.box(dark, Vector3(0.04, TALL, WIDE), Vector3(DEEP, TALL / 2.0, Z), Vector3.ZERO, 0.0)
	for side: float in [-1.0, 1.0]:
		kit.box(steel.darkened(0.3), Vector3(0.14, TALL + 0.1, 0.12), Vector3(-0.01, TALL / 2.0, Z + side * (WIDE / 2.0 + 0.04)))
	kit.box(steel.darkened(0.3), Vector3(0.14, 0.14, WIDE + 0.2), Vector3(-0.01, TALL + 0.06, Z))
	kit.glow(ALERT, Vector3(0.05, 0.1, 1.2), Vector3(-0.08, TALL + 0.26, Z), 1.2)
	kit.beacon(Vector3(-0.17, 4.2, Z), ALERT)
	kit.commit(global_position.y)


## Two ribbed plates that rise together, hazard stripes along their foot.
func _panels(kit: DressKit) -> void:
	var steel := _zone.trim
	for side: float in [-1.0, 1.0]:
		var z := Z + side * WIDE / 4.0
		kit.box(steel.lightened(0.05), Vector3(0.12, TALL - 0.02, WIDE / 2.0 - 0.03), Vector3(0.13, TALL / 2.0, z))
		for y: float in [0.9, 1.8, 2.7]:
			kit.box(steel.darkened(0.2), Vector3(0.04, 0.12, 1.3), Vector3(0.06, y, z))
	for stripe in 8:
		kit.box(DressKit.HAZARD if stripe % 2 == 0 else DressKit.DARK, Vector3(0.04, 0.26, WIDE / 8.0), Vector3(0.06, 0.15, Z - WIDE / 2.0 + (stripe + 0.5) * WIDE / 8.0))
	kit.commit(global_position.y)
