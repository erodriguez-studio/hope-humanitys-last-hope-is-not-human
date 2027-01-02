class_name ChipLoadout
## The Upgrade Chips at work. Each replaces base values with its own, from gamedata/player/chips/overrides.csv.
## A destroyed boss gives its own; the debug menu switches any on. It lasts until the game closes.

static var _active: Dictionary[String, bool] = {}
## Set by the lab: no ability has to wait.
static var no_cooldown := false


static func has(id: String) -> bool:
	return _active.get(id, false)


static func set_active(id: String, on: bool) -> void:
	_active[id] = on


## What is left of a cooldown after `delta`. Every ability counts its own down through this.
static func cool(left: float, delta: float) -> float:
	return 0.0 if no_cooldown else maxf(left - delta, 0.0)


static func schema() -> Array[ColumnSpec]:
	return [ColumnSpec.id("id"), ColumnSpec.text("chip"), ColumnSpec.text("attribute"), ColumnSpec.number("value")]


## `attribute` as the chips that are on leave it: `base` unless one of them replaces it.
static func value(attribute: String, base: float) -> float:
	for row in ConfigService.chip_overrides:
		if row["attribute"] == attribute and has(row["chip"]):
			return row["value"]
	return base


## A value of a row of shots.csv, such as `damage` or `speed`.
static func shot(definition: ShotDefinition, attribute: String) -> float:
	return value("shot.%s.%s" % [definition.id, attribute], definition.get(attribute))


## Segments of health H.O.P.E can have, with the chips that are on.
static func max_health() -> int:
	return int(value("max_health", ConfigService.max_health))


static func color(id: String) -> Color:
	return ConfigService.chip(id).color
