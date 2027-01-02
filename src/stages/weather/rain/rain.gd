class_name Rain
extends CanvasLayer
## Rain over the screen, which stops while the camera is indoors.

const FADE_TIME := 0.5

var camera: Camera3D
## Stretches of X with a roof: from, to.
var shelters: Array[Vector2] = []
## Galleries under the route: left, bottom, width, height of where Hope stands in them.
var hollows: Array[Rect2] = []

var _material := ShaderMaterial.new()
var _intensity := 1.0


func _init(values: Dictionary) -> void:
	_material.shader = preload("rain.gdshader")
	_material.set_shader_parameter("color", Color.html(values["color"]))
	for key: String in ["opacity", "speed", "slant"]:
		_material.set_shader_parameter(key, values[key])


static func schema() -> Array[ColumnSpec]:
	return [ColumnSpec.text("color"), ColumnSpec.number("opacity"), ColumnSpec.number("speed"), ColumnSpec.number("slant")]


func _ready() -> void:
	# Under the HUD, over the world.
	layer = 0
	var sheet := ColorRect.new()
	sheet.material = _material
	sheet.mouse_filter = Control.MOUSE_FILTER_IGNORE
	sheet.set_anchors_preset(Control.PRESET_FULL_RECT)
	add_child(sheet)


func _process(delta: float) -> void:
	var x := camera.global_position.x
	var target := 1.0
	for shelter in shelters:
		if x > shelter.x and x < shelter.y:
			target = 0.0
	var hope := Vector2(x, camera.global_position.y - ConfigService.camera.height_offset)
	for hollow in hollows:
		if hollow.has_point(hope):
			target = 0.0
	_intensity = move_toward(_intensity, target, delta / FADE_TIME)
	_material.set_shader_parameter("intensity", _intensity)
	_material.set_shader_parameter("drift", x * 0.02)
