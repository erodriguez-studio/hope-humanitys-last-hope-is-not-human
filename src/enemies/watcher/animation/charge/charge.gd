extends Node3D
## The energy at the watcher's eye: a plasma core in a turning shell, sparks rushing in, a light on
## the drone and a flare as the charge starts and as it lets go. Looks only.

const Sparks := preload("sparks.gd")
## Length of the flash that opens the charge.
const OPENING := 0.22
const CORE_RADIUS := 0.1
const FLARE_SIZE := 2.2

var _color: Color
var _core: MeshInstance3D
var _shell: MeshInstance3D
var _flare := ShaderMaterial.new()
var _light := OmniLight3D.new()
var _sparks := Sparks.new()


func _init(color: Color = ConfigService.enemy_palette["eye"]) -> void:
	_color = color


func _ready() -> void:
	physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	_core = _ball(CORE_RADIUS, false)
	_shell = _ball(CORE_RADIUS * 1.7, true)
	add_child(_sparks)
	var quad := QuadMesh.new()
	quad.size = Vector2.ONE * FLARE_SIZE
	_flare.shader = preload("flare.gdshader")
	_flare.set_shader_parameter("tint", _color)
	var plane := Shapes.add(self, quad, Vector3.BACK * 0.05, _flare)
	plane.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	_light.light_color = _color
	_light.omni_range = 2.6
	# In front of the eye, so it spills over the hull and the arms.
	_light.position = Vector3.BACK * 0.3
	add_child(_light)
	visible = false


## `charge` goes up to 1 just before the shot, `time` runs from the start of the windup and `burst`
## falls from 1 to 0 as the beam starts.
func animate(charge: float, time: float, firing: bool, burst: float) -> void:
	visible = charge > 0.05
	if not visible:
		return
	var opening := 0.0 if firing else clampf(1.0 - time / OPENING, 0.0, 1.0)
	var flash := maxf(opening * opening * 0.9, burst)
	# It flickers harder the fuller it is.
	var flicker := 1.0 + (sin(time * 47.0) + 0.6 * sin(time * 83.0)) * 0.08 * charge
	var size := (0.35 + 0.65 * charge * charge) * flicker + opening * 0.35 + burst * 0.8
	_core.scale = Vector3.ONE * size
	_shell.scale = Vector3.ONE * size * (1.0 + 0.08 * sin(time * 29.0))
	_shell.rotation = Vector3(time * 3.1, time * 4.3, time * 2.2)
	for ball in [_core, _shell]:
		var material := ball.material_override as ShaderMaterial
		material.set_shader_parameter("energy", 0.6 + 0.7 * charge + burst)
		material.set_shader_parameter("flow", time * (1.0 + charge))
	# One ring bursts outward as it opens; then rings close in on the eye, faster as it fills.
	var closing := fposmod(time * time * 4.5, 1.0)
	var radius := lerpf(0.1, 0.8, 1.0 - opening) if opening > 0.0 else 0.45 * (1.0 - closing)
	var ring := opening * 1.2 if opening > 0.0 else closing * charge * 0.45
	if firing:
		radius = 1.0 - burst * 0.85
		ring = burst * 1.4
	_flare.set_shader_parameter("halo", (0.25 + 0.6 * charge) * flicker)
	_flare.set_shader_parameter("flash", flash)
	_flare.set_shader_parameter("ring_radius", radius)
	_flare.set_shader_parameter("ring", ring)
	_flare.set_shader_parameter("spin", time * 2.5)
	_light.light_energy = (0.3 + 2.2 * charge * charge) * flicker + flash * 3.0
	_sparks.visible = not firing
	if not firing:
		_sparks.animate(charge, time, _color)


func _ball(radius: float, shell: bool) -> MeshInstance3D:
	var material := ShaderMaterial.new()
	material.shader = preload("core.gdshader")
	material.set_shader_parameter("tint", _color)
	material.set_shader_parameter("shell", shell)
	var ball := Shapes.sphere(self, radius, Vector3.ZERO, material)
	ball.cast_shadow = GeometryInstance3D.SHADOW_CASTING_SETTING_OFF
	return ball
