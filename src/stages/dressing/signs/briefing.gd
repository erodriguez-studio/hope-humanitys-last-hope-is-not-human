class_name StageBriefing
extends RefCounted
## What a stage says of itself as it opens, from gamedata/stages/dressing/briefing/.

var code: String
var title: String
var location: String
## The name over the door Hope comes from.
var origin: String


static func schema() -> Array[ColumnSpec]:
	return [ColumnSpec.text("code"), ColumnSpec.text("title"), ColumnSpec.text("location"), ColumnSpec.text("origin")]


static func from_row(row: Dictionary) -> StageBriefing:
	var briefing := StageBriefing.new()
	for key: String in ["code", "title", "location", "origin"]:
		briefing.set(key, row[key])
	return briefing
