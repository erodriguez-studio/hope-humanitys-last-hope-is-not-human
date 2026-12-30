class_name PosterDefinition
extends RefCounted
## What a billboard of the decoration list still shows, from gamedata/stages/decoration/posters/.

var headline: String
var line: String
var paper: Color


static func schema() -> Array[ColumnSpec]:
	return [ColumnSpec.id("id"), ColumnSpec.text("headline"), ColumnSpec.text("line"), ColumnSpec.text("paper")]


static func from_row(row: Dictionary) -> PosterDefinition:
	var poster := PosterDefinition.new()
	poster.headline = row["headline"]
	poster.line = row["line"]
	poster.paper = Color.html(row["paper"])
	return poster
