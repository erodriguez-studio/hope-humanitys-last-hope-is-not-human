class_name ArenaDefinition
extends RefCounted
## The room at the end of a stage, from gamedata/stages/arena/.

const ArenaDecor := preload("decor/arena_decor.gd")
## What its openings hold: glazing, a grille, or one window across the whole room.
const VIEWS: Array[String] = ["windows", "bars", "panorama"]

var view: String
## Pattern of its walls, one of the back wall patterns of the dressing.
var wall: String
## Height of the roof over its floor.
var height: float
## What fills it, one of the sets of `ArenaDecor`.
var decor: String


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.choice("view", VIEWS), ColumnSpec.choice("wall", DressingZone.WALLS.slice(1)),
		# The raised gate hides in the wall over it, and the roof stays over the gate's frame.
		ColumnSpec.number("height", 5.4), ColumnSpec.choice("decor", ArenaDecor.KINDS),
	]


static func from_values(values: Dictionary) -> ArenaDefinition:
	var definition := ArenaDefinition.new()
	for key: String in ["view", "wall", "height", "decor"]:
		definition.set(key, values[key])
	return definition
