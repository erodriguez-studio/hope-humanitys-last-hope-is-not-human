extends RefCounted
## Values read from gamedata/player/hit/thrown/thrown.csv.

const NUMBERS: PackedStringArray = ["slide_time", "kneel_time", "rise_time"]

## Seconds she slides back on a knee and a hand until she stops, without input.
var slide_time: float
## Seconds she stays down after that, and that getting up takes. Any input cuts both short.
var kneel_time: float
var rise_time: float


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = []
	for column in NUMBERS:
		columns.append(ColumnSpec.number(column, 0.01))
	return columns


func read(row: Dictionary) -> void:
	for column in NUMBERS:
		set(column, row[column])


## From the floor to standing again.
func total() -> float:
	return slide_time + kneel_time + rise_time
