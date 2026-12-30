class_name PortalProps
## The mouth of the metro or the way out of it: a deep concrete jamb that runs from the station wall
## to just behind the route, under a header that meets the roof, with its sign flat to the camera.
## Nothing stands in front of Hope. No collision.

## The jamb stops short of the play plane; the header reaches over it, above any jump.
const JAMB_FRONT := -1.7
const HEADER_FRONT := 1.6
const HEADER := 0.55
const WIDTH := 0.62
const SIGN := Vector2(2.5, 0.72)

const CONCRETE := Color(0.155, 0.165, 0.25)
const COPING := Color(0.19, 0.2, 0.3)
const JOINT := Color(0.06, 0.07, 0.12)
const STEEL := Color(0.14, 0.17, 0.29)
const HAZARD := Color(0.62, 0.42, 0.05)
const METRO_RED := Color(0.42, 0.06, 0.09)
const EXIT_GREEN := Color(0.03, 0.27, 0.17)
const PAPER := Color(0.82, 0.86, 0.95)


## `height` is the clearance over the floor to the header, whose top is in the roof.
static func entrance(root: Node3D, height: float) -> void:
	_frame(root, height)
	_sign(root, height, height - 0.58, 1.0, METRO_RED, "METRO", true)


## The same seen from inside, with the retaining face of the street the stairs come out on.
static func way_out(root: Node3D, height: float) -> void:
	_frame(root, height)
	# Low enough to clear the stair roof, which comes down toward the station.
	_sign(root, height, 3.6, -1.0, EXIT_GREEN, "EXIT  →", false)
	_retaining_face(root)
	_pier(root)


## The stairs out are only as deep as the platform, so the jamb comes down to the track behind them.
static func _pier(root: Node3D) -> void:
	var drop := 0.0
	for wall in ConfigService.stage_00_walls:
		if wall.kind == "metro" and root.position.x >= wall.from_x and root.position.x <= wall.to_x:
			drop = root.position.y - wall.floor_y
	if drop <= 0.0:
		return
	var piece := Sculpt.new(0.9)
	piece.rust = 0.06
	var deep := JAMB_FRONT - BackWall.Z
	var middle := (JAMB_FRONT + BackWall.Z) / 2.0
	piece.box(CONCRETE, Vector3(WIDTH, drop, deep), Vector3(0, -drop / 2.0, middle))
	piece.box(COPING, Vector3(WIDTH + 0.2, 0.26, deep + 0.1), Vector3(0, -drop + 0.13, middle + 0.05))
	var y := -drop + 0.85
	while y < -0.3:
		piece.box(JOINT, Vector3(WIDTH + 0.01, 0.03, 0.02), Vector3(0, y, JAMB_FRONT + 0.005))
		y += 0.55
	piece.commit(root, root.position.y - drop)


static func _frame(root: Node3D, height: float) -> void:
	var piece := Sculpt.new(0.9)
	piece.rust = 0.06
	var deep := JAMB_FRONT - BackWall.Z
	var middle := (JAMB_FRONT + BackWall.Z) / 2.0
	piece.box(CONCRETE, Vector3(WIDTH, height, deep), Vector3(0, height / 2.0, middle))
	piece.box(COPING, Vector3(WIDTH + 0.2, 0.26, deep + 0.1), Vector3(0, 0.13, middle + 0.05))
	piece.box(COPING, Vector3(WIDTH + 0.16, 0.18, deep + 0.08), Vector3(0, height - 0.09, middle + 0.04))
	# Stone courses on the face that looks at the camera, and the guard at its foot.
	var y := 0.85
	while y < height - 0.3:
		piece.box(JOINT, Vector3(WIDTH + 0.01, 0.03, 0.02), Vector3(0, y, JAMB_FRONT + 0.005))
		y += 0.55
	piece.box(HAZARD, Vector3(WIDTH + 0.04, 0.5, 0.06), Vector3(0, 0.52, JAMB_FRONT + 0.02))
	for stripe in 3:
		piece.box(JOINT, Vector3(0.1, 0.56, 0.02), Vector3(-0.2 + stripe * 0.2, 0.52, JAMB_FRONT + 0.055), Vector3(0, 0, -0.6))
	# A conduit up the corner, pulled from its box.
	piece.path(JOINT, PackedVector3Array([Vector3(-0.2, 1.3, JAMB_FRONT + 0.06), Vector3(-0.2, height - 0.2, JAMB_FRONT + 0.06)]), 0.035)
	piece.box(STEEL, Vector3(0.24, 0.3, 0.1), Vector3(-0.2, 1.3, JAMB_FRONT + 0.05))
	# The header, from the wall out over the route, tied into the roof.
	var span := HEADER_FRONT - BackWall.Z
	var at := (HEADER_FRONT + BackWall.Z) / 2.0
	piece.box(CONCRETE, Vector3(WIDTH + 0.3, HEADER, span), Vector3(0, height + HEADER / 2.0, at))
	piece.box(COPING, Vector3(WIDTH + 0.4, 0.12, span + 0.06), Vector3(0, height + 0.06, at))
	for bolt: float in [-0.3, 0.0, 0.3]:
		piece.disc(STEEL.lightened(0.25), 0.04, 0.04, Vector3(bolt, height + 0.34, HEADER_FRONT + 0.01), 8)
	piece.commit(root, root.position.y)


## A board at height `level` hung from the header beside the jamb, toward the station (`side`).
static func _sign(root: Node3D, height: float, level: float, side: float, color: Color, text: String, roundel: bool) -> void:
	var piece := Sculpt.new(0.8)
	var at := Vector3(side * (SIGN.x / 2.0 - 0.1), level, JAMB_FRONT + 0.1)
	for edge: float in [-SIGN.x * 0.32, SIGN.x * 0.32]:
		piece.rod(STEEL, at + Vector3(edge, SIGN.y / 2.0, 0), Vector3(at.x + edge, height, at.z), 0.02)
	piece.box(STEEL.lightened(0.1), Vector3(SIGN.x + 0.12, SIGN.y + 0.12, 0.08), at)
	piece.box(color, Vector3(SIGN.x, SIGN.y, 0.1), at + Vector3(0, 0, 0.01))
	piece.box(PAPER, Vector3(SIGN.x - 0.16, 0.035, 0.11), at + Vector3(0, -SIGN.y / 2.0 + 0.09, 0.012))
	if roundel:
		piece.disc(PAPER, 0.25, 0.12, at + Vector3(-SIGN.x / 2.0 + 0.4, 0.03, 0.02), 18)
		piece.disc(color, 0.2, 0.13, at + Vector3(-SIGN.x / 2.0 + 0.4, 0.03, 0.022), 18)
	piece.commit(root, root.position.y)
	var shift := 0.3 if roundel else 0.0
	_label(root, text, at + Vector3(shift, 0.03, 0.07), 112, PAPER)
	if roundel:
		_label(root, "M", at + Vector3(-SIGN.x / 2.0 + 0.4, 0.03, 0.095), 84, PAPER)


## The side of the raised street, faced in concrete down to the foot of the stairs.
static func _retaining_face(root: Node3D) -> void:
	var rise := -root.position.y
	if rise <= 0.0:
		return
	var piece := Sculpt.new(0.0)
	var deep := Floor.FRONT - 0.02 - Floor.BACK
	var middle := (Floor.FRONT - 0.02 + Floor.BACK) / 2.0
	var edge := WIDTH / 2.0 - 0.02
	piece.box(CONCRETE, Vector3(0.05, rise - 0.02, deep), Vector3(edge, rise / 2.0, middle))
	piece.box(COPING, Vector3(0.08, 0.14, deep), Vector3(edge - 0.01, rise - 0.09, middle))
	piece.commit(root, root.position.y)


static func _label(root: Node3D, text: String, at: Vector3, size: int, color: Color) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = size
	label.pixel_size = 0.004
	label.outline_size = 0
	label.modulate = color
	label.position = at
	root.add_child(label)
