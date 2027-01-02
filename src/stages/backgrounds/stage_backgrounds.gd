class_name StageBackgrounds
extends CanvasLayer
## The painted backdrops of a stage, one per zone, each covering the previous one from its edge in
## the world onwards. Each pans across its own zone.

## Extra width the image has over the screen, to pan through.
const MARGIN := 1.15

var camera: Camera3D
var zones: Array[BackgroundDefinition] = []
var folder: String
## Camera X at the end of the last zone.
var end_x: float
## Drawn over every backdrop, if the stage has one.
var effect: ShaderMaterial

var _sprites: Array[Sprite2D] = []


func _ready() -> void:
	layer = -1
	for zone in zones:
		var sprite := Sprite2D.new()
		sprite.texture = load(folder.path_join(zone.file))
		sprite.centered = false
		sprite.material = effect
		sprite.physics_interpolation_mode = Node.PHYSICS_INTERPOLATION_MODE_OFF
		add_child(sprite)
		_sprites.append(sprite)


func _process(_delta: float) -> void:
	var view := get_viewport().get_visible_rect().size
	var eye := camera.get_global_transform_interpolated().origin
	var x := eye.x
	# Pixels per world unit at distance 1, to find where an edge falls on screen.
	var focal := view.y / 2.0 / tan(deg_to_rad(camera.fov) / 2.0)
	for index in zones.size():
		var zone := zones[index]
		var sprite := _sprites[index]
		var edge := 0.0 if index == 0 else maxf(view.x / 2.0 + (zone.from_x - x) * focal / (eye.z - zone.edge_z), 0.0)
		sprite.visible = edge < view.x
		if not sprite.visible:
			continue
		var size := sprite.texture.get_size()
		var zoom := maxf(view.x * MARGIN / size.x, view.y * 1.006 / size.y)
		sprite.scale = Vector2.ONE * zoom
		var to := zones[index + 1].from_x if index + 1 < zones.size() else end_x
		var travel := clampf(inverse_lerp(maxf(zone.from_x, -5.0), to, x), 0.0, 1.0)
		var left := -(size.x * zoom - view.x) * travel
		# Only the part right of the edge is drawn.
		var cut := (edge - left) / zoom
		sprite.region_enabled = true
		sprite.region_rect = Rect2(cut, 0.0, size.x - cut, size.y)
		sprite.position = Vector2(edge, 0.0)
