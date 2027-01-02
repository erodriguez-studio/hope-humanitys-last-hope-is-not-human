## The boss arena of a stage as the lab copies it, read from the stage itself, so a change there shows
## here. Everything is measured from the gate and its floor.

const Blockout := preload("res://src/stages/blockout/blockout_stage.gd")
const Opening := preload("res://scenes/stages/stage_00/stage_00.gd")


## `stage` in two digits, `unit` the boss fought or "" for none. Keys: width; lid, how high Hope can
## climb; roofed, whether the lid is a roof in sight; start_x and boss_x; camera_rise and
## camera_distance, what the boss asks of the camera.
static func measure(stage: String, unit: String) -> Dictionary:
	if stage == "00":
		var boss := ConfigService.stage_00_boss
		return {
			"width": boss.arena_right - boss.door_x,
			"lid": Opening.ARENA_ROOF.position.y - Opening.ARENA_ROOF.size.y,
			"roofed": false,
			"start_x": boss.stop_x - boss.door_x,
			"boss_x": boss.boss_x - boss.door_x,
			"camera_rise": 0.0,
			"camera_distance": 0.0,
		}
	var errors: PackedStringArray = []
	var end := 0.0
	for row in CsvTableLoader.load_table(_path("blocks", stage), Blockout.block_schema(), errors):
		end = maxf(end, row["x"] + row["width"])
	var gate := 0.0
	for row in CsvTableLoader.load_table(_path("scenery", stage), Blockout.scenery_schema(), errors):
		if row["kind"] == "gate":
			gate = row["from_x"]
	var room := ArenaDefinition.from_values(CsvTableLoader.load_values(_path("arena", stage), ArenaDefinition.schema(), errors))
	for message in errors:
		push_error("Configuration error: " + message)
	var values := {} if unit.is_empty() else BossStats.load_for(unit).values
	return {
		"width": end - gate,
		"lid": room.height,
		"roofed": true,
		"start_x": Blockout.STOP,
		"boss_x": end - gate - Blockout.BOSS_INSET,
		"camera_rise": values.get("arena_camera_rise", 0.0),
		"camera_distance": values.get("arena_camera_distance", 0.0),
	}


static func _path(folder: String, stage: String) -> String:
	return "res://gamedata/stages/%s/stage_%s.csv" % [folder, stage]
