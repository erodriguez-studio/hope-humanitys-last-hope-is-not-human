class_name Blockade
## The face of a wall across the route, in the manner of its zone: what fell, was stacked or was shut
## there. It fills its collision block and nothing sticks out past the play depth.

const STYLES: Array[String] = ["rubble", "containers", "machine", "crates", "scrap", "bulkhead", "racks", "sandbags", "roots", "core"]
const FRONT := 1.42
const BACK := -4.4


## Local X is 0 at the left side and Y is 0 on the ground.
static func build(root: Node3D, width: float, height: float, style: String, zone: DressingZone, random: RandomNumberGenerator) -> void:
	var kit := DressKit.new(root, random, zone)
	var deep := FRONT - BACK
	var middle := (FRONT + BACK) / 2.0
	kit.box(zone.base.darkened(0.35), Vector3(width - 0.06, height - 0.04, deep - 0.3), Vector3(width / 2.0, height / 2.0 - 0.02, middle - 0.15))
	match style:
		"rubble":
			RubbleWall.build(kit, width, height)
		"containers":
			ContainerWall.build(kit, width, height)
		"machine":
			MachineWall.build(kit, width, height)
		"crates":
			CrateWall.build(kit, width, height)
		"scrap":
			ScrapWall.build(kit, width, height)
		"bulkhead":
			BulkheadWall.build(kit, width, height)
		"racks":
			RackWall.build(kit, width, height)
		"sandbags":
			SandbagWall.build(kit, width, height)
		"roots":
			RootWall.build(kit, width, height)
		"core":
			CoreWall.build(kit, width, height)
	_ends(kit, width, height)
	# The walkable top, flat, with a lit edge so it reads as ground.
	kit.box(zone.trim.lightened(0.18), Vector3(width + 0.02, 0.14, deep), Vector3(width / 2.0, height - 0.07, middle))
	kit.commit(root.position.y)


## The sides are seen on the way up to it: ledges running into the depth.
static func _ends(kit: DressKit, width: float, height: float) -> void:
	var zone := kit.zone
	for x: float in [0.03, width - 0.03]:
		for z: float in [FRONT - 0.34, -1.5, BACK + 0.15]:
			kit.box(zone.trim.darkened(0.2), Vector3(0.09, height - 0.14, 0.2), Vector3(x, (height - 0.14) / 2.0, z))
		for part: float in [0.22, 0.56]:
			kit.box(zone.base.lightened(0.08), Vector3(0.07, 0.12, FRONT - BACK - 0.6), Vector3(x, height * part, (FRONT + BACK) / 2.0 - 0.15))


## The width cut into equal bays of about `ideal`, each as (left, width).
static func bays(width: float, ideal: float) -> Array[Vector2]:
	var count := maxi(1, roundi(width / ideal))
	var result: Array[Vector2] = []
	for index in count:
		result.append(Vector2(index * width / count, width / count))
	return result
