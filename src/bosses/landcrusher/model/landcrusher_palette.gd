class_name LandcrusherPalette
extends EnemyPalette
## The enemy materials plus the hazard paint and the worn steel of LANDCRUSHER.

var hazard: ShaderMaterial
var steel: ShaderMaterial



func _init() -> void:
	super("landcrusher", "boss")
	hazard = surface("hazard", "paint")
	steel = surface("steel", "steel")
