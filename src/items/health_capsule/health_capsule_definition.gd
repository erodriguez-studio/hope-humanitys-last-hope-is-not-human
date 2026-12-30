class_name HealthCapsuleDefinition
extends RefCounted
## One size of capsule, from gamedata/items/health_capsule/.

var id: String
var heal_percent: float
var height: float
var color: Color
## 1 to 4: how much armor the capsule wears.
var tier: int
## How much darker than the energy the metal of caps and fins is, 0 to 1.
var metal_shade: float
## Collars and bands.
var ring_color: Color


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.id("id"), ColumnSpec.number("heal_percent", 1.0), ColumnSpec.number("height", 0.1),
		ColumnSpec.text("color"), ColumnSpec.number("tier", 1.0),
		ColumnSpec.number("metal_shade"), ColumnSpec.text("ring_color"),
	]


static func from_row(row: Dictionary) -> HealthCapsuleDefinition:
	var result := HealthCapsuleDefinition.new()
	result.id = row["id"]
	result.heal_percent = row["heal_percent"]
	result.height = row["height"]
	result.color = Color.html(row["color"])
	result.tier = int(row["tier"])
	result.metal_shade = row["metal_shade"]
	result.ring_color = Color.html(row["ring_color"])
	return result


## Health segments restored out of `max_health`, rounded up.
func amount(max_health: int) -> int:
	return ceili(max_health * heal_percent / 100.0)
