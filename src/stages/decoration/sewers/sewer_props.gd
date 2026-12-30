class_name SewerProps
## Sewers: what is built on the brick wall behind the route. Outfalls, pipes, a ladder, a valve, an
## overflow, lamps, a sign and the rail of the climb out. Everything is fixed to the wall or pours from
## it; a prop's origin is on the wall, at the height it is measured from. No collision.

const WATER_SHADER := preload("res://src/stages/decoration/sewers/falling_water.gdshader")
const WATER := Color(0.24, 0.42, 0.66)
const LAMP := Color(0.62, 0.84, 1.0)
const STONE := Color(0.17, 0.22, 0.38)
const DARK := Color(0.006, 0.009, 0.02)
const IRON := Color(0.12, 0.15, 0.27)
const RUST := Color(0.25, 0.11, 0.08)
const SLIME := Color(0.12, 0.27, 0.36)
const PRINT := Color(0.84, 0.88, 0.96)


## A round mouth of cut stone, barred, with the water falling from it into the channel. `diameter`
## across, its middle `height` above the floor.
static func outfall(root: Node3D, diameter: float, height: float, random: RandomNumberGenerator) -> void:
	var radius := diameter / 2.0
	var mouth := Vector3(0, height, 0)
	var piece := Sculpt.new(0.8)
	piece.disc(DARK, radius * 0.76, 0.06, mouth + Vector3(0, 0, 0.02), 24)
	for index in 14:
		var angle := TAU * (index + 0.5) / 14.0
		var at := mouth + Vector3(cos(angle), sin(angle), 0) * radius * 0.86
		var deep := 0.24 + random.randf() * 0.08
		piece.box(STONE.darkened(random.randf() * 0.3), Vector3(radius * 0.28, TAU * radius * 0.86 / 14.0 - 0.02, deep),
			at + Vector3(0, 0, deep / 2.0), Vector3(0, 0, angle))
	piece.rust = 0.55
	for bar in 4:
		var x := radius * (-0.45 + bar * 0.3)
		var half := sqrt(pow(radius * 0.76, 2.0) - x * x)
		if bar == 2:
			# One has been bent out of the way.
			piece.path(IRON, PackedVector3Array([mouth + Vector3(x, half, 0.14), mouth + Vector3(x, 0, 0.14), mouth + Vector3(x + radius * 0.24, -half * 0.6, 0.34)]), 0.032)
		else:
			piece.rod(IRON, mouth + Vector3(x, half, 0.14), mouth + Vector3(x, -half, 0.14), 0.032)
	piece.rust = 0.0
	# The lip the water runs over, and the slime it has left on both sides.
	var lip := mouth + Vector3(0, -radius * 0.74, 0.24)
	piece.box(STONE.lightened(0.12), Vector3(radius * 1.05, 0.12, 0.34), lip)
	for side: float in [-0.66, -0.52, 0.55]:
		var length := 0.4 + random.randf() * 0.7
		piece.box(SLIME, Vector3(0.07, length, 0.02), Vector3(radius * side, height - radius - length / 2.0 + 0.06, 0.01))
	piece.commit(root, root.position.y)
	_fall(root, Vector2(radius * 0.8, lip.y), Vector3(0, lip.y / 2.0, 0.38))
	# Foam where it lands.
	for index in 9:
		var at := Vector3(radius * random.randf_range(-0.55, 0.55), 0.03, random.randf_range(0.28, 0.6))
		Shapes.box(root, Vector3(random.randf_range(0.08, 0.2), 0.05, 0.06), at, Paint.glow(WATER.lightened(0.35)))


## A water sheet `size` big, hung in front of the wall.
static func _fall(root: Node3D, size: Vector2, at: Vector3) -> void:
	var sheet := QuadMesh.new()
	sheet.size = size
	var material := ShaderMaterial.new()
	material.shader = WATER_SHADER
	material.set_shader_parameter("color", WATER)
	Shapes.add(root, sheet, at, material)


## A steel ladder up to a hatch in the roof, `height` above the floor, in front of the pipe runs.
static func ladder(root: Node3D, width: float, height: float) -> void:
	var piece := Sculpt.new(0.7)
	piece.rust = 0.3
	var front := 0.46
	for side: float in [-0.5, 0.5]:
		piece.rod(IRON.lightened(0.15), Vector3(side * width, 0, front), Vector3(side * width, height, front), 0.04)
		# Stand-offs to the wall.
		var y := 0.5
		while y < height:
			piece.box(IRON, Vector3(0.06, 0.06, front), Vector3(side * width, y, front / 2.0))
			y += 1.45
	var rung := 0.3
	var count := 0
	while rung < height - 0.25:
		# One rung has rusted through.
		if count == 6:
			piece.rod(IRON, Vector3(-width / 2.0, rung, front), Vector3(-width * 0.1, rung - 0.14, front + 0.05), 0.025)
		else:
			piece.rod(IRON.lightened(0.15), Vector3(-width / 2.0, rung, front), Vector3(width / 2.0, rung, front), 0.025)
		rung += 0.34
		count += 1
	# Safety hoops over the upper part.
	for level: float in [height - 1.7, height - 1.05]:
		var hoop := PackedVector3Array()
		for step in 9:
			var angle := PI * step / 8.0
			hoop.append(Vector3(-cos(angle) * width * 0.75, level, front + sin(angle) * width * 0.6))
		piece.path(IRON, hoop, 0.024)
	# The hatch's collar, against the roof.
	piece.rust = 0.1
	piece.box(STONE, Vector3(width + 0.56, 0.24, 0.66), Vector3(0, height - 0.12, 0.33))
	piece.box(DARK, Vector3(width + 0.16, 0.06, 0.5), Vector3(0, height - 0.26, 0.36))
	piece.commit(root, root.position.y)


## An arched recess with the valve of a water main in it. `width` by `height` over the floor.
static func valve(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.7)
	var half := width / 2.0
	var spring := height - half
	var hollow := PackedVector2Array([Vector2(-half, 0), Vector2(half, 0)])
	for step in 13:
		var angle := PI * step / 12.0
		hollow.append(Vector2(cos(angle) * half, spring + sin(angle) * half))
	piece.slab(DARK.lightened(0.03), hollow, 0.04, Vector3(0, 0, 0.01), Vector3.ZERO, 0.002)
	for index in 11:
		var angle := PI * (index + 0.5) / 11.0
		var at := Vector3(cos(angle) * (half + 0.11), spring + sin(angle) * (half + 0.11), 0.1)
		piece.box(STONE.darkened(random.randf() * 0.3), Vector3(0.26, PI * (half + 0.11) / 11.0 - 0.02, 0.2), at, Vector3(0, 0, angle))
	for side: float in [-1.0, 1.0]:
		var y := 0.0
		while y < spring - 0.05:
			piece.box(STONE.darkened(random.randf() * 0.3), Vector3(0.26, minf(0.34, spring - y) - 0.02, 0.2), Vector3(side * (half + 0.11), y + minf(0.34, spring - y) / 2.0, 0.1))
			y += 0.34
	piece.rust = 0.35
	# The main, its flanges and a thin branch with a gauge.
	piece.rod(IRON.lightened(0.1), Vector3(-half, 0.62, 0.22), Vector3(half, 0.62, 0.22), 0.17, 10)
	for x: float in [-half + 0.12, -0.3, 0.3, half - 0.12]:
		piece.cylinder(IRON, 0.23, 0.09, Vector3(x, 0.62, 0.22), Vector3(0, 0, PI / 2.0), 12)
	piece.path(IRON, PackedVector3Array([Vector3(half * 0.55, 0.7, 0.2), Vector3(half * 0.55, spring + 0.1, 0.2), Vector3(half, spring + 0.1, 0.2)]), 0.055)
	var gauge := Vector3(half * 0.55, spring - 0.1, 0.3)
	piece.disc(IRON, 0.19, 0.08, gauge, 16)
	piece.disc(PRINT.darkened(0.15), 0.14, 0.09, gauge + Vector3(0, 0, 0.005), 16)
	piece.rod(DARK, gauge + Vector3(0, 0, 0.055), gauge + Vector3(0.09, 0.07, 0.055), 0.012, 4)
	# The wheel on its stem.
	var hub := Vector3(-0.12, 1.14, 0.46)
	piece.rod(IRON, Vector3(hub.x, 0.7, 0.3), hub, 0.06, 8)
	var rim := PackedVector3Array()
	for step in 15:
		var angle := TAU * step / 14.0
		rim.append(hub + Vector3(cos(angle), sin(angle), 0) * 0.38)
	piece.path(RUST.lightened(0.15), rim, 0.045)
	for spoke in 3:
		var angle := TAU * spoke / 3.0 + 0.4
		piece.rod(RUST, hub, hub + Vector3(cos(angle), sin(angle), 0) * 0.38, 0.03)
	piece.disc(RUST.lightened(0.2), 0.08, 0.09, hub + Vector3(0, 0, 0.02), 10)
	piece.commit(root, root.position.y)


## A barred culvert in a stone frame, `width` wide, its middle `height` above the floor.
static func overflow(root: Node3D, width: float, height: float, random: RandomNumberGenerator) -> void:
	var piece := Sculpt.new(0.7)
	var tall := width * 0.68
	var at := Vector3(0, height, 0)
	piece.box(DARK, Vector3(width, tall, 0.06), at + Vector3(0, 0, 0.01), Vector3.ZERO, 0.004)
	piece.box(STONE.lightened(0.1), Vector3(width + 0.5, 0.24, 0.24), at + Vector3(0, tall / 2.0 + 0.12, 0.12))
	piece.box(STONE, Vector3(width + 0.36, 0.18, 0.32), at + Vector3(0, -tall / 2.0 - 0.09, 0.16))
	for side: float in [-1.0, 1.0]:
		piece.box(STONE.darkened(0.15), Vector3(0.22, tall, 0.18), at + Vector3(side * (width / 2.0 + 0.11), 0, 0.09))
	piece.rust = 0.5
	var bars := int(width / 0.2)
	for index in bars:
		var x := -width / 2.0 + (index + 0.5) * width / bars
		var bent := 0.2 if index == bars - 2 else 0.0
		piece.path(IRON, PackedVector3Array([at + Vector3(x, tall / 2.0, 0.12), at + Vector3(x + bent, -tall * 0.1, 0.14 + bent), at + Vector3(x, -tall / 2.0, 0.12)]), 0.028)
	piece.rust = 0.0
	for index in 3:
		var length := 0.3 + random.randf() * 0.6
		piece.box(SLIME, Vector3(0.09, length, 0.02), Vector3(random.randf_range(-0.4, 0.4) * width, height - tall / 2.0 - 0.18 - length / 2.0, 0.01))
	# Bricks that have come down into the channel.
	for index in 6:
		piece.rock(STONE.darkened(random.randf() * 0.4), Vector3(0.24, 0.16, 0.2), Vector3(random.randf_range(-0.8, 0.8), 0, random.randf_range(0.14, 0.4)), random)
	piece.commit(root, root.position.y)


## A caged lamp on a bracket, `height` above the floor, and the patch it throws `pool` wide on it. A
## `pool` under 1 leaves no patch, for the lamps over the climb.
static func lamp(root: Node3D, pool: float, height: float) -> void:
	var piece := Sculpt.new(0.7)
	var at := Vector3(0, height, 0.2)
	piece.box(IRON, Vector3(0.42, 0.66, 0.08), Vector3(0, height, 0.04))
	piece.box(IRON, Vector3(0.14, 0.14, 0.2), Vector3(0, height, 0.14))
	piece.box(IRON.lightened(0.15), Vector3(0.4, 0.12, 0.26), at + Vector3(0, 0.27, 0.04))
	piece.box(IRON, Vector3(0.3, 0.07, 0.22), at + Vector3(0, -0.25, 0.04))
	piece.glow(LAMP, Vector3(0.18, 0.38, 0.14), at + Vector3(0, 0, 0.06), Vector3.ZERO, 1.15)
	for x: float in [-0.13, 0.0, 0.13]:
		piece.rod(IRON, at + Vector3(x, 0.24, 0.16), at + Vector3(x, -0.24, 0.16), 0.014, 4)
	piece.commit(root, root.position.y - 20.0)
	var light := OmniLight3D.new()
	light.position = at + Vector3(0, 0, 0.7)
	light.light_color = LAMP
	light.light_energy = 1.4
	light.omni_range = 4.5
	root.add_child(light)
	if pool >= 1.0:
		LightPool.add(root, Vector2(pool, 2.6), Vector3(0, 0, 1.3), LAMP, ConfigService.stage_00_scenery.pool_strength)


## An enamelled board bolted to the wall, `width` by `height`, its middle at the prop.
static func sign(root: Node3D, width: float, height: float, poster: PosterDefinition) -> void:
	var piece := Sculpt.new(0.8)
	piece.box(IRON.lightened(0.2), Vector3(width + 0.14, height + 0.14, 0.08), Vector3(0, 0, 0.05))
	piece.rust = 0.14
	piece.box(poster.paper, Vector3(width, height, 0.1), Vector3(0, 0, 0.07))
	piece.box(PRINT.darkened(0.1), Vector3(width - 0.16, 0.035, 0.11), Vector3(0, -0.02, 0.072))
	for x: float in [-1.0, 1.0]:
		for y: float in [-1.0, 1.0]:
			piece.disc(IRON, 0.04, 0.05, Vector3(x * (width / 2.0 - 0.08), y * (height / 2.0 - 0.08), 0.13), 6)
	piece.commit(root, root.position.y - 20.0)
	_label(root, poster.headline, Vector3(0, height * 0.22, 0.13), Vector2(width - 0.28, height * 0.36))
	_label(root, poster.line, Vector3(0, -height * 0.25, 0.13), Vector2(width - 0.28, height * 0.3))


static func _label(root: Node3D, text: String, at: Vector3, room: Vector2) -> void:
	var label := Label3D.new()
	label.text = text
	label.font_size = 96
	var measured := ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 96)
	label.pixel_size = minf(room.x / measured.x, room.y / measured.y * 1.3)
	label.outline_size = 0
	label.modulate = PRINT
	label.position = at
	root.add_child(label)


## Two runs of pipe `length` long, the thick one `height` above the floor, that turn up into the roof
## at their far end. `roof` is the roof's height above the floor.
static func pipes(root: Node3D, length: float, height: float, roof: float = 5.0) -> void:
	var piece := Sculpt.new(0.7)
	piece.rust = 0.3
	var runs := [[height, 0.16, IRON.lightened(0.1), 0.0], [height + 0.42, 0.09, RUST, 0.46]]
	for run: Array in runs:
		var y: float = run[0]
		var radius: float = run[1]
		var color: Color = run[2]
		var end: float = length + run[3]
		var z := radius + 0.04
		piece.rod(color, Vector3(0, y, z), Vector3(end - 0.3, y, z), radius, 10)
		# An elbow, then up into the roof.
		piece.path(color, PackedVector3Array([Vector3(end - 0.3, y, z), Vector3(end - 0.09, y + 0.09, z), Vector3(end, y + 0.3, z), Vector3(end, roof + 0.05, z)]), radius, 10)
		piece.cylinder(IRON, radius * 1.45, 0.14, Vector3(end, roof - 0.07, z), Vector3.ZERO, 10)
		var x := 1.2
		while x < end - 0.5:
			piece.cylinder(IRON, radius * 1.4, 0.13, Vector3(x, y, z), Vector3(0, 0, PI / 2.0), 10)
			piece.box(IRON, Vector3(0.09, radius * 2.0 + 0.12, 0.05), Vector3(x + 0.5, y, 0.03))
			x += 3.0
	piece.commit(root, root.position.y)


## The handrail bolted to the wall beside the climb: from the prop at the foot of the slope, `run`
## along and `rise` up.
static func handrail(root: Node3D, run: float, rise: float) -> void:
	var piece := Sculpt.new(0.7)
	piece.rust = 0.4
	var lift := Vector3(0, 1.0, 0)
	var foot := Vector3(0, 0, 0.14)
	var head := Vector3(run, rise, 0.14)
	piece.rod(IRON.lightened(0.2), foot + lift, head + lift, 0.045, 8)
	piece.rod(IRON, foot + lift * 0.55, head + lift * 0.55, 0.025)
	var posts := int(run / 1.3)
	for index in posts + 1:
		var at := foot.lerp(head, float(index) / posts)
		piece.rod(IRON, at, at + lift, 0.035)
		piece.box(IRON, Vector3(0.16, 0.08, 0.12), at + Vector3(0, 0.04, 0))
	piece.commit(root, -1000.0)
