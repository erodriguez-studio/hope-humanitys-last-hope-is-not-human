class_name ColumnSpec
extends RefCounted
## Describes the name, type and constraints of one CSV column.

enum Type { ID, TEXT, INT, FLOAT, RESOURCE_PATH, CHOICE }

var name: String
var type: Type
var minimum: float
var choices: PackedStringArray


func _init(column_name: String, column_type: Type, min_value: float = 0.0, allowed: PackedStringArray = []) -> void:
	name = column_name
	type = column_type
	minimum = min_value
	choices = allowed


static func id(column_name: String) -> ColumnSpec:
	return ColumnSpec.new(column_name, Type.ID)


static func text(column_name: String) -> ColumnSpec:
	return ColumnSpec.new(column_name, Type.TEXT)


static func integer(column_name: String, min_value: int = 0) -> ColumnSpec:
	return ColumnSpec.new(column_name, Type.INT, min_value)


static func number(column_name: String, min_value: float = 0.0) -> ColumnSpec:
	return ColumnSpec.new(column_name, Type.FLOAT, min_value)


static func path(column_name: String) -> ColumnSpec:
	return ColumnSpec.new(column_name, Type.RESOURCE_PATH)


static func choice(column_name: String, allowed: PackedStringArray) -> ColumnSpec:
	return ColumnSpec.new(column_name, Type.CHOICE, 0.0, allowed)
