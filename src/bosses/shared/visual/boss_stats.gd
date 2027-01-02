class_name BossStats
extends EnemyDefinition
## A boss's `key,value` file in gamedata/bosses/<kind>/: the common enemy values as fields, and every
## key, its own included, in `values`.

var values := {}


static func load_for(kind: String) -> BossStats:
	var stats := BossStats.new()
	stats.override("res://gamedata/bosses/%s/%s.csv" % [kind, kind])
	return stats


## Takes the values in `path` over the ones it has.
func override(path: String) -> void:
	var schema: Array[ColumnSpec] = [ColumnSpec.id("key"), ColumnSpec.number("value", -1000.0)]
	var errors: PackedStringArray = []
	for row in CsvTableLoader.load_table(path, schema, errors):
		values[row["key"]] = row["value"]
	for message in errors:
		push_error("Configuration error: " + message)
	for key in EnemyDefinition.COMMON:
		set(key, values[key])
