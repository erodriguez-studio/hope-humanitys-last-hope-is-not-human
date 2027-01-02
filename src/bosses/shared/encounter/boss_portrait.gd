class_name BossPortrait
extends SubViewport
## Renders a boss's head once, for its health panel.

const SIZE := 256
const BACKGROUND := Color("#2a1018")

## Which boss, as in BossCatalog.
var unit: String


func _ready() -> void:
	size = Vector2i(SIZE, SIZE)
	own_world_3d = true
	msaa_3d = Viewport.MSAA_4X
	render_target_update_mode = SubViewport.UPDATE_ONCE
	var environment := Environment.new()
	environment.background_mode = Environment.BG_COLOR
	environment.background_color = BACKGROUND
	environment.ambient_light_source = Environment.AMBIENT_SOURCE_COLOR
	environment.ambient_light_color = Color("#8a9bb0")
	var world := WorldEnvironment.new()
	world.environment = environment
	add_child(world)
	var light := DirectionalLight3D.new()
	light.rotation_degrees = Vector3(-35, -30, 0)
	add_child(light)
	var boss := BossCatalog.visual(unit)
	add_child(boss)
	var camera := Camera3D.new()
	camera.projection = Camera3D.PROJECTION_ORTHOGONAL
	camera.size = boss.call(&"portrait_framing")
	camera.position = (boss.call(&"portrait_point") as Vector3) + Vector3(0, 0, 3.0)
	add_child(camera)
