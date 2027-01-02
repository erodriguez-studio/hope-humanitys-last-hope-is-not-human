class_name SentinelTeleport
extends Node3D
## How the Sentinel arrives, out of another time: arcs crackle round an empty spot, a faint sphere swells
## among them, and with a small flash the drone is inside. It stays where it began while the drone leaves.

## The share of the arrival at which the drone is there.
const FLASH := 0.55
const RADIUS := 0.4

var _arcs := ShortCircuit.new()
var _bubble: MeshInstance3D
var _material := ShaderMaterial.new()
var _light := OmniLight3D.new()
var _crackling := false


func _ready() -> void:
	top_level = true
	var color: Color = ConfigService.palette["light"]
	add_child(_arcs)
	_material.shader = preload("bubble.gdshader")
	_material.set_shader_parameter("tint", color)
	var sphere := SphereMesh.new()
	sphere.radius = RADIUS
	sphere.height = RADIUS * 2.0
	_bubble = Shapes.add(self, sphere, Vector3.ZERO, _material)
	_bubble.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_light.light_color = color
	_light.omni_range = 2.0
	_light.position.z = 0.4
	add_child(_light)
	visible = false


## Sets the spot it happens at.
func start(at: Vector3) -> void:
	global_position = at
	reset_physics_interpolation()
	_stop_arcs()


## `amount` goes from 0, as it starts, to 1, when it is over. True once the drone is there.
func show_at(amount: float) -> bool:
	visible = amount < 1.0
	# The last arcs die out well before the end.
	if amount < 0.8:
		# They reach further as the charge builds.
		_arcs.reach = Vector2.ONE * RADIUS * lerpf(0.55, 1.05, clampf(amount / FLASH, 0.0, 1.0))
		if not _crackling:
			_crackling = true
			_arcs.configure(2, 0.08)
	else:
		_stop_arcs()
	var after := clampf((amount - FLASH) / (1.0 - FLASH), 0.0, 1.0)
	var flash := maxf(1.0 - absf(amount - FLASH) / 0.14, 0.0)
	_bubble.scale = Vector3.ONE * (lerpf(0.5, 1.0, smoothstep(0.1, FLASH, amount)) + 0.5 * after)
	var strength := 0.35 * smoothstep(0.1, FLASH, amount) * (1.0 - smoothstep(0.0, 0.6, after)) + 0.35 * flash
	_material.set_shader_parameter("strength", strength)
	_light.light_energy = 0.3 * smoothstep(0.0, FLASH, amount) * (1.0 - after) + 1.1 * flash
	return amount >= FLASH


func _stop_arcs() -> void:
	_crackling = false
	_arcs.configure(0, 1.0)
