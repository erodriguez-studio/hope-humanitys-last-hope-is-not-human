extends Node2D
## Dust in the painted skyline layer, behind the live character and menu.
## Each mote fades out before restarting its path at a different time in the cycle.

var _seeds := PackedVector4Array()
var _texture := GradientTexture2D.new()
var _phase := 0.0
var _period: float
var _wind: Vector2
var _swirl: float
var _radii: Vector2
var _opacity: float


func _init(period: float) -> void:
	_period = period


func _ready() -> void:
	var values := CsvTableLoader.load_values("res://gamedata/menus/title/background/dust/motes.csv", [
		ColumnSpec.integer("count"), ColumnSpec.number("radius_min"), ColumnSpec.number("radius_max"),
		ColumnSpec.number("opacity"), ColumnSpec.number("drift_x", -INF),
		ColumnSpec.number("drift_y", -INF), ColumnSpec.number("swirl")
	], ConfigService.errors)
	if values.is_empty():
		set_process(false)
		return
	_wind = Vector2(values["drift_x"], values["drift_y"])
	_swirl = values["swirl"]
	_radii = Vector2(values["radius_min"], values["radius_max"])
	_opacity = values["opacity"]
	var gradient := Gradient.new()
	gradient.offsets = PackedFloat32Array([0.0, 0.25, 0.55, 1.0])
	gradient.colors = PackedColorArray([Color.WHITE, Color(1, 1, 1, 0.85), Color(1, 1, 1, 0.22), Color.TRANSPARENT])
	_texture.gradient = gradient
	_texture.fill = GradientTexture2D.FILL_RADIAL
	_texture.fill_from = Vector2(0.5, 0.5)
	_texture.fill_to = Vector2(1, 0.5)
	var rng := RandomNumberGenerator.new()
	rng.seed = hash(get_script().resource_path)
	for index in values["count"]:
		_seeds.append(Vector4(rng.randf(), rng.randf(), rng.randf(), rng.randf()))


func _process(delta: float) -> void:
	_phase = fposmod(_phase + delta / _period, 1.0)
	queue_redraw()


func _draw() -> void:
	var view := get_viewport_rect().size
	for mote in _seeds:
		var age := fposmod(_phase + mote.z, 1.0)
		var depth := mote.w * mote.w
		var angle := TAU * (age + mote.x)
		var eddy := Vector2(sin(angle + mote.y), cos(angle * 2.0 + mote.y))
		var pos := Vector2(mote.x, mote.y) * view
		pos += (_wind * (age - 0.5) + eddy * _swirl) * lerpf(0.4, 1.3, depth)
		var uv := pos / view
		var light := 1.0 - smoothstep(0.1, 0.65, uv.distance_to(Vector2(0.7, 0.23)))
		var alpha := smoothstep(0.0, 0.18, age) * smoothstep(0.0, 0.22, 1.0 - age)
		alpha *= smoothstep(0.0, 0.22, 1.0 - uv.y) * lerpf(0.35, 1.0, smoothstep(0.32, 0.5, uv.x))
		var tint := Color(1.0, 0.88, 0.68, alpha * _opacity * lerpf(0.6, 1.0, light))
		var radius := Vector2.ONE * lerpf(_radii.x, _radii.y, depth)
		draw_texture_rect(_texture, Rect2(pos - radius, radius * 2.0), false, tint)
