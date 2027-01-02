class_name ArenaDefinition
extends RefCounted
## The room at the end of a stage, from gamedata/stages/arena/.

const ArenaDecor := preload("decor/arena_decor.gd")
## What its openings hold: glazing, a grille, a grille at each end of a solid wall, or one window across the
## whole room.
const VIEWS: Array[String] = ["windows", "bars", "flanks", "panorama"]
## What ends it: the blast door, or nothing but the wall.
const FAR_WALLS: Array[String] = ["door", "solid"]

var view: String
## Pattern of its walls, one of the back wall patterns of the dressing.
var wall: String
## Height of the roof over its floor.
var height: float
## What fills it, one of the sets of `ArenaDecor`.
var decor: String
var far_wall: String
## Share of its light it has until a boss that waits in it asleep wakes up and gives it current; 1 is all.
var asleep_light: float


static func schema() -> Array[ColumnSpec]:
	return [
		ColumnSpec.choice("view", VIEWS), ColumnSpec.choice("wall", DressingZone.WALLS.slice(1)),
		# The raised gate hides in the wall over it, and the roof stays over the gate's frame.
		ColumnSpec.number("height", 5.4), ColumnSpec.choice("decor", ArenaDecor.KINDS),
		ColumnSpec.choice("far_wall", FAR_WALLS), ColumnSpec.number("asleep_light", 0.05),
	]


static func from_values(values: Dictionary) -> ArenaDefinition:
	var definition := ArenaDefinition.new()
	for key: String in ["view", "wall", "height", "decor", "far_wall", "asleep_light"]:
		definition.set(key, values[key])
	return definition
