class_name DressKit
extends RefCounted
## What a piece of scenery is made with: one painted mesh, plus the lights, lettering and motion
## around it. Local +Z faces the camera.

const DARK := Color(0.022, 0.026, 0.045)
const RUST := Color(0.34, 0.17, 0.11)
const HAZARD := Color(0.76, 0.54, 0.09)
const CONE := preload("res://src/stages/decoration/street/lamp/light_cone.gdshader")
const BEACON := preload("res://src/stages/dressing/kit/beacon.gdshader")

var root: Node3D
var random: RandomNumberGenerator
var zone: DressingZone
var piece: Sculpt
## Small details (bolts, ticks, seams): without the outline, which would drown them.
var fine: Sculpt

static var _puff: QuadMesh


## `ink` scales the outline: far pieces go without.
func _init(parent: Node3D, rng: RandomNumberGenerator, style: DressingZone, ink: float = 1.0) -> void:
	root = parent
	random = rng
	zone = style
	piece = Sculpt.new(ink)
	fine = Sculpt.new(0.0)


func box(color: Color, size: Vector3, at: Vector3, turn := Vector3.ZERO, bevel: float = 0.025) -> void:
	piece.box(color, size, at, turn, bevel)


## Upright unless turned; `top` scales the upper radius.
func cyl(color: Color, radius: float, height: float, at: Vector3, turn := Vector3.ZERO, top: float = 1.0, sides: int = 14) -> void:
	piece.cylinder(color, radius, height, at, turn, sides, top)


func rod(color: Color, from: Vector3, to: Vector3, radius: float, sides: int = 6) -> void:
	piece.rod(color, from, to, radius, sides)


func path(color: Color, points: Array, radius: float) -> void:
	piece.path(color, PackedVector3Array(points), radius, 5)


## A turned shape through cross sections (height, radius x, radius z, z offset).
func loft(color: Color, rings: Array, at: Vector3, turn := Vector3.ZERO, sides: int = 12, smooth := false) -> void:
	piece.loft(color, rings, sides, at, turn, smooth)


## A dish of `radius` and `depth`, open upright unless turned.
func bowl(color: Color, radius: float, depth: float, at: Vector3, turn := Vector3.ZERO) -> void:
	piece.bowl(color, radius, depth, at, turn)


## A cable or hose curving smoothly through `points`.
func hose(color: Color, points: Array, radius: float, steps: int = 6) -> void:
	var curve := PackedVector3Array()
	for index in points.size() - 1:
		var before: Vector3 = points[maxi(index - 1, 0)]
		var from: Vector3 = points[index]
		var to: Vector3 = points[index + 1]
		var after: Vector3 = points[mini(index + 2, points.size() - 1)]
		for step in steps:
			curve.append(from.cubic_interpolate(to, before, after, float(step) / steps))
	curve.append(points[-1])
	piece.path(color, curve, radius, 6)


## Builds what `parts` adds as one group placed at `at` and turned by `turn`.
func group(at: Vector3, turn: Vector3, parts: Callable) -> void:
	var before := piece.frame
	piece.frame = before * Transform3D(Basis.from_euler(turn), at)
	fine.frame = piece.frame
	parts.call()
	piece.frame = before
	fine.frame = before


## A disc facing the camera.
func disc(color: Color, radius: float, at: Vector3, thickness: float = 0.05) -> void:
	piece.disc(color, radius, thickness, at, 18)


func ball(color: Color, radius: float, at: Vector3) -> void:
	var rings := []
	for stack in 8:
		var angle := PI * stack / 7.0
		var width := maxf(sin(angle) * radius, 0.01)
		rings.append(Vector4(-cos(angle) * radius, width, width, 0))
	piece.loft(color, rings, 12, at, Vector3.ZERO, true)


## A rounded cap of `radius` rising `height` from `at`.
func dome(color: Color, radius: float, height: float, at: Vector3, sides: int = 14) -> void:
	var rings := []
	for stack in 6:
		var angle := PI / 2.0 * stack / 5.0
		var width := maxf(cos(angle) * radius, 0.03)
		rings.append(Vector4(sin(angle) * height, width, width, 0))
	piece.loft(color, rings, sides, at, Vector3.ZERO, true)


## A hoop facing the camera.
func ring(color: Color, at: Vector3, radius: float, thickness: float, sides: int = 22) -> void:
	for index in sides:
		var a := TAU * index / sides
		var b := TAU * (index + 1) / sides
		piece.rod(color, at + Vector3(cos(a), sin(a), 0) * radius, at + Vector3(cos(b), sin(b), 0) * radius, thickness, 4)


## A flat outline facing the camera, `depth` thick.
func slab(color: Color, points: Array, depth: float, at := Vector3.ZERO, turn := Vector3.ZERO, bevel: float = 0.02) -> void:
	piece.slab(color, PackedVector2Array(points), depth, at, turn, bevel)


func glow(color: Color, size: Vector3, at: Vector3, energy: float = 1.0, turn := Vector3.ZERO) -> void:
	piece.glow(color, size, at, turn, energy)


## A clear tinted pane facing the camera, for what must be seen through.
func pane(at: Vector3, size: Vector2, color: Color, roll: float = 0.0) -> void:
	var mesh := QuadMesh.new()
	mesh.size = size
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.albedo_color = color
	material.disable_fog = true
	var result := Shapes.add(root, mesh, piece.frame * at, material)
	result.rotation.z = roll
	result.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## A soft ball of light.
func halo(at: Vector3, radius: float, color: Color) -> void:
	var mesh := SphereMesh.new()
	mesh.radius = radius
	mesh.height = radius * 2.0
	Shapes.add(root, mesh, piece.frame * at, CelMaterials.beam(color, 0.14)).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


func beacon(at: Vector3, color: Color) -> void:
	var material := ShaderMaterial.new()
	material.shader = BEACON
	material.set_shader_parameter("color", color)
	var lens := Shapes.sphere(root, 0.09, piece.frame * at, material)
	lens.set_instance_shader_parameter("phase", random.randf())


func lamp(at: Vector3, color: Color, energy: float = 3.0, reach: float = 6.0) -> void:
	var light := OmniLight3D.new()
	light.position = piece.frame * at
	light.light_color = color
	light.light_energy = energy
	light.omni_range = reach
	light.omni_attenuation = 1.2
	# Only the lamps near the camera are worth lighting.
	light.distance_fade_enabled = true
	light.distance_fade_begin = 26.0
	light.distance_fade_length = 8.0
	root.add_child(light)


## The visible shaft of light under a lamp.
func cone(at: Vector3, height: float, top: float, bottom: float, color: Color, strength: float) -> void:
	var mesh := CylinderMesh.new()
	mesh.top_radius = top
	mesh.bottom_radius = bottom
	mesh.height = height
	mesh.cap_top = false
	mesh.cap_bottom = false
	var material := ShaderMaterial.new()
	material.shader = CONE
	material.set_shader_parameter("color", color)
	material.set_shader_parameter("strength", strength)
	material.set_shader_parameter("height", height)
	Shapes.add(root, mesh, piece.frame * at - Vector3(0, height / 2.0, 0), material).cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF


## Lettering fitted inside `wide` by `tall`.
func label(text: String, at: Vector3, tall: float, wide: float, color: Color) -> Label3D:
	var result := Label3D.new()
	result.text = text
	result.font_size = 96
	result.outline_size = 0
	result.modulate = color
	var size := ThemeDB.fallback_font.get_string_size(text, HORIZONTAL_ALIGNMENT_LEFT, -1, 96)
	result.pixel_size = minf(wide / maxf(size.x, 1.0), tall / 92.0)
	result.transform = piece.frame * Transform3D(Basis.IDENTITY, at)
	root.add_child(result)
	return result


## Steam or smoke rising from `at`.
func vapor(at: Vector3, color: Color, size: float = 0.6, rise: float = 0.7, amount: int = 10) -> void:
	if _puff == null:
		_puff = CloudMesh.create()
	var puffs := CPUParticles3D.new()
	puffs.mesh = _puff
	puffs.position = piece.frame * at
	puffs.amount = amount
	puffs.lifetime = 3.2
	puffs.preprocess = 3.0
	puffs.direction = Vector3.UP
	puffs.spread = 16.0
	puffs.gravity = Vector3(0.12, 0.05, 0)
	puffs.initial_velocity_min = rise * 0.6
	puffs.initial_velocity_max = rise
	puffs.scale_amount_min = size * 0.6
	puffs.scale_amount_max = size * 1.4
	puffs.color_ramp = _fade(color)
	puffs.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(puffs)


## Sparks spat by a torn cable.
func sparks(at: Vector3, color: Color) -> CPUParticles3D:
	var mesh := QuadMesh.new()
	mesh.size = Vector2(0.035, 0.035)
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.albedo_color = Color(color.r * 2.0, color.g * 2.0, color.b * 2.0)
	material.billboard_mode = BaseMaterial3D.BILLBOARD_PARTICLES
	material.billboard_keep_scale = true
	mesh.material = material
	var spray := CPUParticles3D.new()
	spray.mesh = mesh
	spray.position = piece.frame * at
	spray.amount = 14
	spray.lifetime = 0.7
	spray.explosiveness = 0.85
	spray.randomness = 0.8
	spray.direction = Vector3(0.4, 0.6, 0.2)
	spray.spread = 60.0
	spray.gravity = Vector3(0, -7.0, 0)
	spray.initial_velocity_min = 0.8
	spray.initial_velocity_max = 2.6
	spray.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	root.add_child(spray)
	return spray


func shadow(width: float, depth: float, x: float = 0.0, z: float = 0.0) -> void:
	ContactShadow.add(root, Vector2(width, depth), Vector3(x, 0, z))


func pool(at: Vector3, size: Vector2, color: Color, strength: float = 0.14) -> void:
	LightPool.add(root, size, at, color, strength)


func commit(ground: float = 0.0) -> void:
	piece.commit(root, ground)
	if not fine.is_empty():
		fine.commit(root, ground)


## A plank or steel crate standing on `at`.
func crate(at: Vector3, size: Vector3) -> void:
	CargoParts.crate(self, at, size)


## A server or switch cabinet standing on `at`, its lights on.
func rack(at: Vector3, width: float, height: float) -> void:
	ServerParts.rack(self, at, width, height)


## A band of hazard stripes facing the camera.
func hazard(at: Vector3, width: float, height: float) -> void:
	box(HAZARD, Vector3(width, height, 0.03), at)
	var x := -width / 2.0 + height * 0.5
	while x < width / 2.0 - height * 0.5:
		box(DARK, Vector3(height * 0.34, height * 1.12, 0.012), at + Vector3(x, 0, 0.022), Vector3(0, 0, -0.55), 0.004)
		x += height * 0.85


## A creeper hanging from `top`.
func vine(top: Vector3, length: float, radius: float = 0.03) -> void:
	LeafParts.vine(self, top, length, radius)


static func _fade(color: Color) -> Gradient:
	var ramp := Gradient.new()
	ramp.offsets = PackedFloat32Array([0.0, 0.25, 1.0])
	ramp.colors = PackedColorArray([Color(color, 0.0), color, Color(color, 0.0)])
	return ramp
