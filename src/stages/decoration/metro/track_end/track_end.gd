class_name TrackEnd
## The end of the metro line under the drop: a derailed car run into the foot of it, in front of the station's open wall. The foot of the drop is faced in concrete. All behind the route
## or flat on the face of the ground. No collision.

const CONCRETE := Color(0.19, 0.2, 0.3)
const JOINT := Color(0.055, 0.065, 0.115)
## The middle of the track, and how the derailed car stands on it.
const TRACK_Z := -2.3
const CAR_HEIGHT := 2.6
const TILT := 0.045
## The drop beside it: how far its face leans back for each unit of height, and its foot from here.
const LEAN := 0.2
const FOOT := -0.1
## Height of the concrete facing on the drop, and how far left of here it reaches.
const FACING := 3.6
const FACING_FROM := -5.7


## Local origin is on the platform just past the drop's foot; the car is `length` long.
static func build(root: Node3D, length: float, random: RandomNumberGenerator) -> void:
	_car(root, length, random)
	_debris(root, random)
	_facing(root, random)


## The last car, the same as the others, knocked askew with its far end against the foot of the drop.
static func _car(root: Node3D, length: float, random: RandomNumberGenerator) -> void:
	var car := Node3D.new()
	car.position = root.position + Vector3(length / 2.0 - 0.3, 0, TRACK_Z - root.position.z)
	car.rotation.z = TILT
	# Lifted by what the tilt drops, so the low wheels stay on the rail.
	car.position.y += sin(TILT) * length * 0.3
	root.get_parent().add_child(car)
	MetroProps.train(car, length, CAR_HEIGHT, random)


## What it brought down where it struck.
static func _debris(root: Node3D, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.9)
	for index in 9:
		var size := Vector3(0.5, 0.3, 0.36) * random.randf_range(0.5, 1.2)
		var at := Vector3(random.randf_range(-0.2, 0.7), 0, random.randf_range(-0.9, -0.1))
		piece.rock(CONCRETE.darkened(random.randf_range(0.15, 0.45)), size, at, random)
	piece.commit(root, root.position.y)


## Poured panels flat on the front of the ground, over the foot of the drop, broken off at the top.
static func _facing(root: Node3D, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.9)
	piece.rust = 0.05
	var front := Floor.FRONT - root.position.z + 0.02
	var outline := PackedVector2Array([Vector2(FACING_FROM, 0), Vector2(FOOT, 0), Vector2(FOOT - LEAN * FACING, FACING)])
	var x := FOOT - LEAN * FACING - 0.5
	while x > FACING_FROM:
		outline.append(Vector2(x, FACING + random.randf_range(-0.55, 0.2)))
		x -= 0.7
	outline.append(Vector2(FACING_FROM, FACING))
	piece.slab(CONCRETE.darkened(0.25), outline, 0.03, Vector3(0, 0, front), Vector3.ZERO, 0.0)
	for y: float in [1.2, 2.4]:
		var right := FOOT - LEAN * y
		piece.box(JOINT, Vector3(right - FACING_FROM, 0.025, 0.01), Vector3((right + FACING_FROM) / 2.0, y, front + 0.022), Vector3.ZERO, 0.0)
	x = FACING_FROM + 1.4
	while x < FOOT - LEAN * FACING:
		piece.box(JOINT, Vector3(0.025, 2.9, 0.01), Vector3(x, 1.45, front + 0.022), Vector3.ZERO, 0.0)
		x += 1.4
	piece.commit(root, root.position.y)
