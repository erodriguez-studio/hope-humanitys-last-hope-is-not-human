class_name Sculpt
extends RefCounted
## One piece of scenery made of painted parts, merged into a single outlined mesh. Local +Z faces the
## camera. `turn` is always pitch, yaw and roll in radians.

## Rust on the parts added from now on.
var rust := 0.0
## Where the parts added from now on go, so a group can be turned or tilted as one.
var frame := Transform3D.IDENTITY

var _builder := MeshBuilder.new()
var _ink: float


## `ink` scales the outline width of the stage's look; 0 leaves it off.
func _init(ink: float = 1.0) -> void:
	_ink = ConfigService.stage_00_scenery.outline_width * ink


func box(color: Color, size: Vector3, at: Vector3, turn := Vector3.ZERO, bevel: float = 0.03) -> void:
	var chamfer := minf(bevel, minf(size.x, minf(size.y, size.z)) * 0.3)
	_builder.box(_paint(color), size, _place(at, turn), chamfer)


## A front outline pushed back `depth`, centred on `at`.
func slab(color: Color, points: PackedVector2Array, depth: float, at := Vector3.ZERO, turn := Vector3.ZERO, bevel: float = 0.02) -> void:
	_builder.plate(_paint(color), points, depth, _place(at, turn), minf(bevel, depth * 0.3))


## Upright unless turned; `top` scales the upper radius.
func cylinder(color: Color, radius: float, height: float, at: Vector3, turn := Vector3.ZERO, sides: int = 10, top: float = 1.0) -> void:
	var rings := [Vector4(-height / 2.0, radius, radius, 0), Vector4(height / 2.0, radius * top, radius * top, 0)]
	_builder.loft(_paint(color), rings, sides, _place(at, turn))


## A turned shape through cross sections (height, radius x, radius z, z offset): bowls and domes.
## `smooth` rounds its shading.
func loft(color: Color, rings: Array, sides: int, at: Vector3, turn := Vector3.ZERO, smooth := false) -> void:
	_builder.loft(_paint(color), rings, sides, _place(at, turn), smooth)


## A dish of `radius` and `depth`, open upright unless turned.
func bowl(color: Color, radius: float, depth: float, at: Vector3, turn := Vector3.ZERO, sides: int = 22) -> void:
	_builder.bowl(_paint(color), radius, depth, _place(at, turn), sides)


## A wheel, cap or bolt facing the camera.
func disc(color: Color, radius: float, thickness: float, at: Vector3, sides: int = 14) -> void:
	cylinder(color, radius, thickness, at, Vector3(PI / 2.0, 0, 0), sides)


## A straight bar from one point to another.
func rod(color: Color, from: Vector3, to: Vector3, radius: float, sides: int = 6) -> void:
	var span := to - from
	if span.length_squared() < 1e-6:
		return
	var basis := Basis(Quaternion(Vector3.UP, span.normalized()))
	var rings := [Vector4(-span.length() / 2.0, radius, radius, 0), Vector4(span.length() / 2.0, radius, radius, 0)]
	_builder.loft(_paint(color), rings, sides, frame * Transform3D(basis, (from + to) / 2.0))


## Bars joined end to end: cables, rebar and bent pipes.
func path(color: Color, points: PackedVector3Array, radius: float, sides: int = 5) -> void:
	for index in points.size() - 1:
		rod(color, points[index], points[index + 1], radius, sides)


## A broken chunk of masonry, resting flat on its base at `at`.
func rock(color: Color, size: Vector3, at: Vector3, random: RandomNumberGenerator) -> void:
	var rings := []
	for level: float in [0.0, 0.45, 1.0]:
		var spread := 1.0 if level < 0.9 else random.randf_range(0.35, 0.75)
		rings.append(Vector4(level * size.y, size.x / 2.0 * spread * random.randf_range(0.8, 1.15),
			size.z / 2.0 * spread * random.randf_range(0.8, 1.15), random.randf_range(-0.12, 0.12) * size.z))
	var turn := Vector3(random.randf_range(-0.12, 0.12), random.randf() * TAU, random.randf_range(-0.18, 0.18))
	_builder.loft(_paint(color), rings, random.randi_range(5, 7), _place(at, turn))


## A lit part, without paint or outline.
func glow(color: Color, size: Vector3, at: Vector3, turn := Vector3.ZERO, energy: float = 1.0) -> void:
	_builder.box(Paint.glow(color, energy), size, _place(at, turn), 0.002)


func is_empty() -> bool:
	return _builder.is_empty()


## Adds what was built as one child of `parent`; `ground` is the world height it stands on.
func commit(parent: Node3D, ground: float = -1000.0) -> MeshInstance3D:
	var result := _builder.build(parent)
	result.set_instance_shader_parameter("ground_y", ground)
	return result


func _paint(color: Color) -> Material:
	_builder.tint = Color(color, 1.0)
	return Paint.surface(rust, _ink)


func _place(at: Vector3, turn: Vector3) -> Transform3D:
	return frame * Transform3D(Basis.from_euler(turn), at)
