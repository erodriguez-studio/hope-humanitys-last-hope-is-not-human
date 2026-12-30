class_name LandcrusherPalette
extends EnemyPalette
## The enemy materials plus the hazard paint and the worn steel of LANDCRUSHER.

var hazard: ShaderMaterial
var steel: ShaderMaterial

## Less than the other enemies: it is scuffed site paint.
const SHEEN := 0.3


func _init() -> void:
	super("landcrusher")
	var outline := CelMaterials.outline(ConfigService.enemy_palette["ink"])
	hazard = _cel("hazard", outline, 0.02)
	steel = _cel("steel", outline, 0.06)
	for material: ShaderMaterial in [armor, accent, frame, metal, hazard, steel]:
		material.set_shader_parameter("metallic", SHEEN)
	armor.set_shader_parameter("wear", 0.045)
