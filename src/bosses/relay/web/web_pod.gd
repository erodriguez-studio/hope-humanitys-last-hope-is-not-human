extends Node3D
## The ball of web RELAY spits: a charge of light inside eight armour plates, caught in a net of steel
## cable clamped at its knots, with fine lit web across every mesh of it. Threads stream behind it. Broken,
## the plates fly apart. Looks only.

const MeshMold := preload("res://src/shared/rendering/mesh_mold.gd")
const THREAD := preload("thread.gdshader")
## Everything below is in shares of its radius.
const CORE := 0.56
const PLATE := Vector2(0.62, 0.78)
const CABLE := 0.046
const WEB := 0.016
## How far out the middle of each cable sits; its ends are at 1.
const SAG := 0.9
## Half of the gap between plates, in radians.
const GAP := 0.09
const THREADS := 4
const THREAD_STEPS := 18
## Metres the loose threads reach back.
const TAIL := 1.5
## Turns around each axis, in radians a second.
const TUMBLE := Vector3(2.0, 5.0, 0.0)
## The plates as it breaks: metres a second, and the pull on them.
const SPEED := 5.5
const GRAVITY := 14.0
## Seconds the net takes to tear open, and how wide.
const TEAR := 0.12
const WIDE := 1.5

## Every ball after the first takes its meshes from here.
static var _shapes: Array[Mesh] = []

var radius: float
var _ball := Node3D.new()
var _net := Node3D.new()
var _plates: Array[Node3D] = []
var _core: MeshInstance3D
var _halo: MeshInstance3D
var _tail := Node3D.new()
var _threads := ShaderMaterial.new()
var _light := OmniLight3D.new()


func _init(boss: RelayVisual, reach: float) -> void:
	radius = reach
	var color := boss.tone("energy")
	add_child(_ball)
	_ball.add_child(_net)
	# Worn as its mother is, finer for its size.
	var armor := BossPlate.make(boss, "armor", 5.0, {"metal": 0.35, "rough": 0.45, "grime": 0.45, "chips": 0.35})
	var dark := BossPlate.make(boss, "frame", 5.0, {"metal": 0.45, "rough": 0.45, "grime": 0.4, "chips": 0.2})
	var mark := BossPlate.make(boss, "accent", 5.0, {"metal": 0.2, "rough": 0.4, "grime": 0.3, "chips": 0.3})
	var steel := BossPlate.make(boss, "metal", 5.0, {"metal": 0.7, "rough": 0.3, "grime": 0.35, "chips": 0.1})
	var b: MeshBuilder = MeshMold.new(_shapes)
	for index in 8:
		_plate(b, index, armor if index % 2 == 0 else dark, mark, steel)
	_cables(b, steel, dark, mark, boss.shine("energy", 2.2), boss.shine("energy", 1.5))
	_core = Shapes.sphere(_ball, CORE * radius, Vector3.ZERO, CelMaterials.glow(color.lerp(Color.WHITE, 0.3), 2.2))
	_halo = Shapes.sphere(self, radius * 1.5, Vector3.ZERO, CelMaterials.beam(color, 0.01))
	_strands(color)
	for light: MeshInstance3D in [_core, _halo]:
		light.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_light.light_color = color
	_light.light_energy = 1.2
	_light.omni_range = 2.4
	_light.position.z = radius * 1.4
	add_child(_light)


## In flight toward `way` for `age` seconds, `grown` from 0 to 1.
func fly(way: Vector3, age: float, grown: float) -> void:
	_ball.rotation = Vector3(0.5, 0, 0.3) + TUMBLE * age
	_ball.scale = Vector3.ONE * grown
	_core.scale = Vector3.ONE * (1.0 + 0.07 * sin(age * 31.0))
	_glow(grown * (0.45 + 0.08 * sin(age * 23.0)))
	_light.light_energy = 1.2 * grown
	_tail.rotation.z = atan2(way.y, way.x)
	_threads.set_shader_parameter("growth", clampf(age * 4.0, 0.0, 1.0))


## Broken for `since` seconds, of the `lasting` it takes to be gone.
func shatter(since: float, lasting: float) -> void:
	_tail.visible = false
	_net.visible = since < TEAR
	_net.scale = Vector3.ONE * lerpf(1.0, WIDE, since / TEAR)
	var flash := clampf(1.0 - since / (lasting * 0.45), 0.0, 1.0)
	_core.visible = flash > 0.5
	_core.scale = Vector3.ONE * (1.0 + since * 5.0)
	_halo.scale = Vector3.ONE * (1.0 + 1.2 * (1.0 - flash * flash))
	_glow(flash * flash * 1.8)
	_light.light_energy = 4.0 * flash * flash
	var left := 1.0 - smoothstep(0.55, 1.0, since / lasting)
	# The plates fall in the world, however the ball was turned.
	var down := _ball.global_basis.inverse() * Vector3.DOWN
	for index in _plates.size():
		var out := _middle(index)
		var plate := _plates[index]
		plate.position = out * SPEED * since * (1.0 - 0.5 * since / lasting) + down * GRAVITY * 0.5 * since * since
		plate.basis = Basis(out.cross(Vector3(0.3, 1.0, 0.2)).normalized(), since * (9.0 + index * 1.7)).scaled(
			Vector3.ONE * maxf(left, 0.001))


func _glow(energy: float) -> void:
	(_halo.material_override as ShaderMaterial).set_shader_parameter("energy", energy)


## The way out through the middle of plate `index`.
static func _middle(index: int) -> Vector3:
	var yaw := (index % 4 + 0.5) * PI / 2.0
	var lat := PI / 5.0 * (1.0 if index < 4 else -1.0)
	return Vector3(sin(yaw) * cos(lat), sin(lat), cos(yaw) * cos(lat))


## One plate of the eight, with a raised slab, its stripe and two bolts.
func _plate(b: MeshBuilder, index: int, paint: Material, mark: Material, steel: Material) -> void:
	var holder := Node3D.new()
	_ball.add_child(holder)
	_plates.append(holder)
	var start := index % 4 * PI / 2.0
	var yaw := Vector2(start + GAP, start + PI / 2.0 - GAP)
	var lat := Vector2(GAP, 1.36) if index < 4 else Vector2(-1.36, -GAP)
	b.shell(paint, PLATE.x * radius, PLATE.y * radius, yaw, lat, Transform3D.IDENTITY, 2, 2)
	var inset := Vector2(0.28, -0.28)
	var low := Vector2(0.3, 0.72) if index < 4 else Vector2(-0.72, -0.3)
	b.shell(paint, PLATE.y * radius * 0.98, (PLATE.y + 0.05) * radius, yaw + inset, low, Transform3D.IDENTITY, 2, 1)
	var line := Vector2(0.8, 0.9) if index < 4 else Vector2(-0.9, -0.8)
	b.shell(mark, PLATE.y * radius * 0.98, (PLATE.y + 0.02) * radius, yaw + inset, line, Transform3D.IDENTITY, 2, 1)
	for side: float in [0.16, 0.84]:
		var turn := lerpf(yaw.x, yaw.y, side)
		var tilt := 0.22 if index < 4 else -0.22
		var out := Vector3(sin(turn) * cos(tilt), sin(tilt), cos(turn) * cos(tilt))
		b.cylinder(steel, 0.045 * radius, 0.05 * radius, _facing(out, PLATE.y * 0.97), 6)
	b.build(holder)


## The net: the edges of an icosahedron, clamped where they meet and tied at their middles by the web.
func _cables(b: MeshBuilder, steel: Material, dark: Material, mark: Material, stud: Material, web: Material) -> void:
	var knots: Array[Vector3] = []
	var long := (1.0 + sqrt(5.0)) / 2.0
	for a: float in [-1.0, 1.0]:
		for c: float in [-long, long]:
			for knot: Vector3 in [Vector3(0, a, c), Vector3(a, c, 0), Vector3(c, 0, a)]:
				knots.append(knot.normalized())
	# Neighbours are this close on a ball of radius 1.
	var near := 1.1
	for index in knots.size():
		var out := knots[index]
		b.cylinder(dark, 0.15 * radius, 0.1 * radius, _facing(out, 0.97), 6)
		b.cylinder(mark, 0.11 * radius, 0.05 * radius, _facing(out, 1.03), 6)
		b.cylinder(stud, 0.065 * radius, 0.04 * radius, _facing(out, 1.06), 6)
		for other in range(index + 1, knots.size()):
			if out.distance_to(knots[other]) > near:
				continue
			var middle := _between(out, knots[other])
			b.rod(steel, out * radius, middle, CABLE * radius, 6)
			b.rod(steel, middle, knots[other] * radius, CABLE * radius, 6)
			b.cylinder(dark, 0.075 * radius, 0.1 * radius, _facing(middle.normalized(), SAG), 6)
			for third in range(other + 1, knots.size()):
				if out.distance_to(knots[third]) > near or knots[other].distance_to(knots[third]) > near:
					continue
				_mesh_web(b, web, [out, knots[other], knots[third]])
	b.build(_net)


## The web across one triangle of the net: two turns around its middle and the spokes that hold them.
func _mesh_web(b: MeshBuilder, web: Material, corners: Array[Vector3]) -> void:
	var middle := (corners[0] + corners[1] + corners[2]).normalized() * 0.86 * radius
	var ties: Array[Vector3] = []
	for index in 3:
		ties.append(_between(corners[index], corners[(index + 1) % 3]))
	for index in 3:
		var tie := ties[index]
		var next := ties[(index + 1) % 3]
		b.rod(web, tie, next, WEB * radius, 3)
		b.rod(web, tie.lerp(middle, 0.5), next.lerp(middle, 0.5), WEB * radius, 3)
		b.rod(web, tie, middle, WEB * radius, 3)


func _between(a: Vector3, c: Vector3) -> Vector3:
	return (a + c).normalized() * SAG * radius


## Standing on the ball with +Y out through `out`, `height` radii from its middle.
func _facing(out: Vector3, height: float) -> Transform3D:
	# A quaternion cannot turn +Y straight onto -Y.
	var turn := Basis(Vector3.RIGHT, PI) if out.y < -0.999 else Basis(Quaternion(Vector3.UP, out))
	return Transform3D(turn, out * height * radius)


## The loose threads, a strip each; the shader flutters them back along -X.
func _strands(color: Color) -> void:
	add_child(_tail)
	_threads.shader = THREAD
	_threads.set_shader_parameter("tint", color)
	_threads.set_shader_parameter("radius", radius)
	_threads.set_shader_parameter("tail", TAIL)
	for index in THREADS:
		var tool := SurfaceTool.new()
		tool.begin(Mesh.PRIMITIVE_TRIANGLE_STRIP)
		for step in THREAD_STEPS + 1:
			for side: float in [0.0, 1.0]:
				tool.set_uv(Vector2(float(step) / THREAD_STEPS, side))
				tool.add_vertex(Vector3(TAU * index / THREADS, 0, 0))
		var strand := Shapes.add(_tail, tool.commit(), Vector3.ZERO, _threads)
		strand.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
		# The shader gives it its size.
		strand.custom_aabb = AABB(Vector3(-TAIL, -radius * 2.0, -radius * 2.0), Vector3(TAIL, radius * 4.0, radius * 4.0))
