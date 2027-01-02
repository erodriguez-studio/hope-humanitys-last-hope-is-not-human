class_name ThrusterEffect
extends RefCounted
## A small flame under each of Hope's heels: up a jump to its highest point, through a dash and while the
## Hyperbeam holds her in the air.

## Under the heel, from the ankle.
const NOZZLE := Vector3(0, -0.17, -0.05)
const SIDES := 8
## The white heart of a flame, as a share of the whole.
const HEART := 0.55
## The foot the dash pose throws back, its heel already facing behind her.
const REAR_FOOT := 1
## Turns the front foot's flame back as well, in radians, for a dash in the air.
const FRONT_DASH_TILT := 0.7

var _flames: Array[Node3D] = []
var _values: ThrusterDefinition
## Lit by a jump.
var _lit := false
## Of each foot: 1 at full flame, 0 when out.
var _burns: Array[float] = [0.0, 0.0]
var _time := 0.0


## Hangs a flame from each of `feet`, so it follows the legs. A `tint` colors them otherwise, for a copy
## of her.
func attach(feet: Array[Node3D], tint := Color(0, 0, 0, 0)) -> void:
	_values = ConfigService.thrusters
	var color: Color = tint if tint.a > 0.0 else ConfigService.palette["light"]
	var meshes: Array[ArrayMesh] = [
		_cone(_values.radius, _values.length, color),
		_cone(_values.radius * HEART, _values.length * HEART, Color.WHITE),
	]
	var material := _material()
	for foot in feet:
		var flame := Node3D.new()
		flame.position = NOZZLE
		flame.visible = false
		foot.add_child(flame)
		for mesh in meshes:
			var instance := MeshInstance3D.new()
			instance.mesh = mesh
			instance.material_override = material
			instance.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
			flame.add_child(instance)
		_flames.append(flame)


func ignite() -> void:
	_lit = true


## `rising` keeps a jump's flame burning. A dash on the ground fires the rear foot only, one in the air
## both, and so does `hovering`.
func update(rising: bool, dashing: bool, grounded: bool, hovering: bool, delta: float) -> void:
	_lit = _lit and rising
	_time += delta
	for index in _flames.size():
		var flame := _flames[index]
		var on := _lit or hovering or (dashing and (not grounded or index == REAR_FOOT))
		_burns[index] = 1.0 if on else move_toward(_burns[index], 0.0, delta / _values.fade_time)
		# A flame dying out keeps the way it pointed.
		if on:
			flame.rotation.x = FRONT_DASH_TILT if dashing and index != REAR_FOOT else 0.0
		var burn := _burns[index]
		flame.visible = burn > 0.0
		if flame.visible:
			# Out of step, so the two do not pulse as one.
			var flicker := 1.0 + sin(_time * 53.0 + index * 2.1) * _values.flicker
			flame.scale = Vector3(burn, burn * flicker, burn)


## Out at once, for when something else moves her.
func stop() -> void:
	_lit = false
	_burns.fill(0.0)
	for flame in _flames:
		flame.visible = false


static func _material() -> StandardMaterial3D:
	var material := StandardMaterial3D.new()
	material.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	material.transparency = BaseMaterial3D.TRANSPARENCY_ALPHA
	material.blend_mode = BaseMaterial3D.BLEND_MODE_ADD
	material.cull_mode = BaseMaterial3D.CULL_DISABLED
	material.vertex_color_use_as_albedo = true
	material.vertex_color_is_srgb = true
	material.disable_fog = true
	return material


## A cone pointing down from the origin, solid at the nozzle and gone at the tip.
static func _cone(radius: float, length: float, color: Color) -> ArrayMesh:
	var tool := SurfaceTool.new()
	tool.begin(Mesh.PRIMITIVE_TRIANGLES)
	for side in SIDES:
		for corner: int in [side, side + 1]:
			var angle := TAU * corner / SIDES
			tool.set_color(color)
			tool.add_vertex(Vector3(cos(angle) * radius, 0.0, sin(angle) * radius))
		tool.set_color(Color(color, 0.0))
		tool.add_vertex(Vector3(0.0, -length, 0.0))
	return tool.commit()
