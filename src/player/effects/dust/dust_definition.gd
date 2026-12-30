class_name DustDefinition
extends RefCounted
## Values read from dust.csv.

const NUMBERS: PackedStringArray = [
	"step_amount", "step_lifetime", "step_size", "dash_amount", "dash_lifetime", "dash_size", "opacity", "grit_amount",
]

var step_amount: float
var step_lifetime: float
var step_size: float
var dash_amount: float
var dash_lifetime: float
var dash_size: float
var opacity: float
var grit_amount: float


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = []
	for column in NUMBERS:
		columns.append(ColumnSpec.number(column, 0.01))
	return columns


static func from_row(row: Dictionary) -> DustDefinition:
	var definition := DustDefinition.new()
	for column in NUMBERS:
		definition.set(column, row[column])
	return definition
