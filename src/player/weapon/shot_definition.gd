class_name ShotDefinition
extends RefCounted
## One row of shots.csv: the plain shot (level 0) or a charge level.

const NUMBERS: PackedStringArray = ["charge_time", "damage", "speed", "radius", "hits", "falloff", "interval"]

var id: String
var level: int
var charge_time: float
## Multiplier over the normal shot.
var damage: float
var speed: float
var radius: float
## Enemies it can strike before it is spent, and what each takes of the one before.
var hits: float
var falloff: float
## Least time after firing this level before the cannon can fire again.
var interval: float
var color: Color
## Shots of this level that can fly at once; 0 means no limit.
var max_alive: int
## Part of its damage that it does: less than all of it for the Sentinel drone's copies.
var share: float = 1.0


## A copy `size` times as wide that does `damage_share` of the damage. It keeps the id, so it is drawn
## and lands like this shot, and the chips act on it as on this one.
func scaled(size: float, damage_share: float) -> ShotDefinition:
	var result := ShotDefinition.new()
	result.id = id
	result.level = level
	result.color = color
	result.max_alive = max_alive
	for column in NUMBERS:
		result.set(column, get(column))
	result.radius *= size
	result.share = damage_share
	return result


static func schema() -> Array[ColumnSpec]:
	var columns: Array[ColumnSpec] = [ColumnSpec.id("id"), ColumnSpec.integer("level")]
	for column in NUMBERS:
		columns.append(ColumnSpec.number(column))
	columns.append(ColumnSpec.text("color"))
	columns.append(ColumnSpec.integer("max_alive"))
	return columns


static func from_row(row: Dictionary) -> ShotDefinition:
	var definition := ShotDefinition.new()
	definition.id = row["id"]
	definition.level = row["level"]
	definition.max_alive = row["max_alive"]
	for column in NUMBERS:
		definition.set(column, row[column])
	definition.color = Color.html(row["color"])
	return definition
