class_name HopePalette
extends RefCounted
## Materials of Hope's model, colored from palette.csv. One instance per model, so its lights can
## brighten on their own.

const IDS: PackedStringArray = ["armor", "frame", "suit", "orange", "cloth", "light", "ink", "shadow", "rim"]
const LIGHT_ENERGY := 1.25

var armor: ShaderMaterial
var frame: ShaderMaterial
var suit: ShaderMaterial
var orange: ShaderMaterial
var cloth: ShaderMaterial
var ink: ShaderMaterial
var light: ShaderMaterial
var core_light: ShaderMaterial
var cannon_light: ShaderMaterial


## With a `family` the materials are the lit ones of `Finish`, for the items and bosses that borrow her
## parts.
func _init(family: String = "") -> void:
	if family.is_empty():
		var outline := CelMaterials.outline(ConfigService.palette["ink"])
		armor = _cel("armor", outline, 0.014)
		frame = _cel("frame", outline, 0.008)
		suit = _cel("suit", outline)
		orange = _cel("orange", outline)
		cloth = _cel("cloth", outline, 0.004)
		ink = _cel("ink", null)
	else:
		armor = _lit(family, "armor", "paint")
		frame = _lit(family, "frame", "frame")
		suit = _lit(family, "suit", "plastic")
		orange = _lit(family, "orange", "paint")
		cloth = _lit(family, "cloth", "organic")
		ink = _lit(family, "ink", "rubber")
	light = _glow()
	core_light = _glow()
	cannon_light = _glow()


## 0 is the normal brightness of the core and cannon lights.
func set_charge_glow(amount: float) -> void:
	for material: ShaderMaterial in [core_light, cannon_light]:
		material.set_shader_parameter("energy", LIGHT_ENERGY + amount * 0.8)


## Lights the body from the point `at` of the world; `amount` 0 turns it off.
func set_cast_light(color: Color, at: Vector3, amount: float) -> void:
	for material: ShaderMaterial in [armor, frame, suit, orange, cloth, ink]:
		material.set_shader_parameter("cast_color", color)
		material.set_shader_parameter("cast_at", at)
		material.set_shader_parameter("cast_light", amount)


func _cel(id: String, outline: Material, wear: float = 0.0) -> ShaderMaterial:
	return CelMaterials.cel(ConfigService.palette[id], ConfigService.palette["shadow"],
		ConfigService.palette["rim"], outline, wear)


func _lit(family: String, id: String, material_kind: String) -> ShaderMaterial:
	return Finish.make(ConfigService.palette[id], family, material_kind, ConfigService.palette["light"])


func _glow() -> ShaderMaterial:
	return CelMaterials.glow(ConfigService.palette["light"], LIGHT_ENERGY)
