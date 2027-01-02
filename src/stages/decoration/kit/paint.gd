class_name Paint
## The materials of the stage scenery, shared by every piece that uses the same one.

const PAINTED := preload("res://src/stages/decoration/kit/painted.gdshader")
const INK := preload("res://src/stages/decoration/kit/scenery_ink.gdshader")

## Weak references, so a material goes with the last piece that uses it.
static var _cache := {}

## The light of the stage being played, over the night of Stage 00: `id` and any uniform of the painted
## shader. Whoever sets it clears it on leaving.
static var mood := {}


## Painted surface in the colours of the mesh's vertices; `rust` is how much of it has rusted and `ink`
## the width of its outline.
static func surface(rust: float = 0.0, ink: float = 0.0) -> ShaderMaterial:
	var key := "surface %s %.2f %.3f" % [mood.get("id", ""), rust, ink]
	var result := _cached(key) as ShaderMaterial
	if result != null:
		return result
	var look := ConfigService.stage_00_scenery
	result = ShaderMaterial.new()
	result.shader = PAINTED
	result.set_shader_parameter("rust", rust)
	result.set_shader_parameter("grime", look.grime)
	result.set_shader_parameter("streaks", look.streaks)
	result.set_shader_parameter("haze_color", look.haze_color)
	result.set_shader_parameter("haze", look.haze)
	for uniform: String in mood:
		if uniform != "id":
			result.set_shader_parameter(uniform, mood[uniform])
	if ink > 0.0:
		result.next_pass = _outline(ink)
	_cache[key] = weakref(result)
	return result


## A lens or lit pane; energies above 1 bloom.
static func glow(color: Color, energy: float = 1.0) -> StandardMaterial3D:
	var key := "glow %s %.2f" % [color.to_html(), energy]
	var result := _cached(key) as StandardMaterial3D
	if result != null:
		return result
	result = StandardMaterial3D.new()
	result.shading_mode = BaseMaterial3D.SHADING_MODE_UNSHADED
	result.albedo_color = Color(color.r * energy, color.g * energy, color.b * energy)
	result.disable_fog = true
	_cache[key] = weakref(result)
	return result


static func _outline(width: float) -> ShaderMaterial:
	var key := "ink %.3f" % width
	var result := _cached(key) as ShaderMaterial
	if result != null:
		return result
	result = ShaderMaterial.new()
	result.shader = INK
	result.set_shader_parameter("width", width)
	_cache[key] = weakref(result)
	return result


static func _cached(key: String) -> Material:
	var reference: WeakRef = _cache.get(key)
	return reference.get_ref() as Material if reference != null else null
