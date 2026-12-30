class_name ExtraLifeDefinition
extends RefCounted
## Size of the extra life, from gamedata/items/extra_life/.

var head_scale: float
var halo_radius: float


static func schema() -> Array[ColumnSpec]:
	return [ColumnSpec.number("head_scale", 0.1), ColumnSpec.number("halo_radius", 0.05)]


static func from_row(row: Dictionary) -> ExtraLifeDefinition:
	var result := ExtraLifeDefinition.new()
	result.head_scale = row["head_scale"]
	result.halo_radius = row["halo_radius"]
	return result
