class_name StageMood
extends Node
## The light of a stage: its sky settings from gamedata/stages/dressing/mood/, and the ambient and sun
## easing from one zone to the next with the camera.

var camera: Camera3D
var zones: Array[DressingZone] = []

var _environment := Environment.new()
var _sun := DirectionalLight3D.new()
var _sun_energy: float
var _air := {}


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.text("sun_color"), ColumnSpec.number("sun_energy"), ColumnSpec.number("sun_pitch", -90.0),
		ColumnSpec.number("sun_yaw", -180.0), ColumnSpec.text("haze_color"), ColumnSpec.number("haze"),
		ColumnSpec.text("key_color"), ColumnSpec.number("key_strength"), ColumnSpec.number("contrast"),
		ColumnSpec.number("grime"), ColumnSpec.number("streaks"),
	]


## What the painted scenery takes from the stage's light.
static func paint(values: Dictionary, id: String) -> Dictionary:
	var key := Color.html(values["key_color"])
	return {
		"id": id, "haze_color": Color.html(values["haze_color"]), "haze": values["haze"],
		# Above 1 the tint brightens: the file holds half of it.
		"key_color": Vector3(key.r, key.g, key.b) * 2.0, "key_mix": values["key_strength"],
		"contrast": values["contrast"], "grime": values["grime"], "streaks": values["streaks"],
	}


func setup(values: Dictionary, stage_zones: Array[DressingZone]) -> void:
	zones = stage_zones
	_environment.background_mode = Environment.BG_CANVAS
	_environment.background_canvas_max_layer = -1
	_environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	_environment.ambient_light_color = zones[0].ambient
	_environment.glow_enabled = true
	var world := WorldEnvironment.new()
	world.environment = _environment
	add_child(world)
	_sun.rotation = Vector3(deg_to_rad(values["sun_pitch"]), deg_to_rad(values["sun_yaw"]), 0)
	_sun.light_color = Color.html(values["sun_color"])
	_sun_energy = values["sun_energy"]
	_sun.light_energy = _sun_energy * zones[0].sun
	_sun.shadow_enabled = true
	add_child(_sun)


## `share` of its light, sky and lamps alike; what glows on its own hardly loses any.
func dim(share: float) -> void:
	_environment.tonemap_exposure = share


## The particles of every kind of air the zones ask for, following `eye`.
func follow(eye: Camera3D) -> void:
	camera = eye
	for zone in zones:
		if zone.air != "none" and not _air.has(zone.air):
			var air := AmbientAir.new(zone.air)
			air.camera = camera
			air.emitting = DressingZone.at(zones, camera.position.x).air == zone.air
			_air[zone.air] = air
			add_child(air)


func _process(delta: float) -> void:
	if camera == null:
		return
	var zone := DressingZone.at(zones, camera.position.x)
	var weight := 1.0 - exp(-3.0 * delta)
	_environment.ambient_light_color = _environment.ambient_light_color.lerp(zone.ambient, weight)
	_sun.light_energy = lerpf(_sun.light_energy, _sun_energy * zone.sun, weight)
	for kind: String in _air:
		(_air[kind] as AmbientAir).emitting = kind == zone.air
