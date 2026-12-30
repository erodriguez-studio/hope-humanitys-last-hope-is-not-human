## Animation only. The damage thresholds and discharge cadence stay in damage_smoke.csv.
static var _values := {}


static func read() -> Dictionary:
	if _values.is_empty():
		_values = CsvTableLoader.load_values("res://gamedata/shared/damage/effects.csv", [
			ColumnSpec.number("smoke_lifetime", 0.01), ColumnSpec.number("smoke_opacity"),
			ColumnSpec.number("smoke_speed"), ColumnSpec.number("smoke_lift"),
			ColumnSpec.number("smoke_drift", -INF), ColumnSpec.number("smoke_spread"),
			ColumnSpec.integer("smoke_samples", 1), ColumnSpec.text("arc_color"),
			ColumnSpec.number("arc_opacity"), ColumnSpec.number("arc_width", 0.001),
			ColumnSpec.number("arc_duration", 0.01)
		], ConfigService.errors)
	return _values
