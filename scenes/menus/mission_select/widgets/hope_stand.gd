class_name HopeStand
extends SubViewportContainer
## The game's own model of Hope inside a menu: beside the map, in the pause scanner or with a new chip.

var state := HopeVisual.State.IDLE
var facing := 0.3

var _hope := HopeVisual.new()
var _camera := Camera3D.new()


func _init() -> void:
	stretch = true
	mouse_filter = Control.MOUSE_FILTER_IGNORE
	var view := SubViewport.new()
	view.own_world_3d = true
	view.transparent_bg = true
	view.msaa_3d = Viewport.MSAA_4X
	add_child(view)
	var environment := Environment.new()
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color(0.45, 0.5, 0.65)
	var world := WorldEnvironment.new()
	world.environment = environment
	view.add_child(world)
	var key := DirectionalLight3D.new()
	key.rotation = Vector3(-0.5, 0.6, 0)
	view.add_child(key)
	var rim := DirectionalLight3D.new()
	rim.rotation = Vector3(-0.3, -2.5, 0)
	rim.light_color = Color(0.3, 1.0, 0.55)
	view.add_child(rim)
	# Turned a little toward the map.
	_hope.rotation.y = 0.45
	# Animated every rendered frame, so it must not be interpolated between physics ticks.
	_hope.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
	view.add_child(_hope)
	_camera.fov = 30.0
	frame(0.95, 4.2)
	view.add_child(_camera)


## How high the camera looks from and how far it stands.
func frame(height: float, distance: float) -> void:
	_camera.position = Vector3(0, height, distance)


func _process(delta: float) -> void:
	_hope.animate(state, facing, delta)
