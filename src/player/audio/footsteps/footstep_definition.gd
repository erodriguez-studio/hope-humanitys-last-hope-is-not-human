class_name FootstepDefinition
extends RefCounted
## Values read from footsteps.csv.

var volume_db: float
## How far the pitch of each step may stray from the recording, as a fraction.
var pitch_variation: float


static func schema() -> Array[ColumnSpec]:
	return [ColumnSpec.number("volume_db", -80.0), ColumnSpec.number("pitch_variation")]


static func from_row(row: Dictionary) -> FootstepDefinition:
	var definition := FootstepDefinition.new()
	definition.volume_db = row["volume_db"]
	definition.pitch_variation = row["pitch_variation"]
	return definition
