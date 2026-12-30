class_name EnemyDefinition
extends RefCounted
## Values every enemy has. Each enemy extends it with the keys of its own CSV.

const COMMON: PackedStringArray = ["health", "contact_damage", "detection_range", "hurt_time", "death_time", "smoke_time"]

var health: float
var contact_damage: float
var detection_range: float
var hurt_time: float
var death_time: float
## Time the smoke lingers after `death_time`, before the enemy is removed.
var smoke_time: float


## One number per key of the `key,value` file, common ones first.
static func columns(own: PackedStringArray) -> Array[ColumnSpec]:
	var result: Array[ColumnSpec] = []
	for column in COMMON + own:
		result.append(ColumnSpec.number(column))
	return result


## Copies a row into `definition` and returns it.
static func fill(definition: EnemyDefinition, row: Dictionary, own: PackedStringArray) -> EnemyDefinition:
	for column in COMMON + own:
		definition.set(column, row[column])
	return definition
