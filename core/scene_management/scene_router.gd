extends Node
## Autoload. Switches between the top level scenes.

const TITLE := "res://scenes/menus/title/title.tscn"
const MODEL_VIEWER := "res://scenes/menus/model_viewer/model_viewer.tscn"
const STAGE_00 := "res://scenes/stages/stage_00/stage_00.tscn"
const MISSION_SELECT := "res://scenes/menus/mission_select/mission_select.tscn"
const CHIP_AWARD := "res://scenes/menus/chip_award/chip_award.tscn"
const LAB := "res://scenes/stages/lab/lab.tscn"


func go_to_title() -> void:
	_change_to(TITLE)


func show_models() -> void:
	_change_to(MODEL_VIEWER)


func new_game() -> void:
	_change_to(STAGE_00)


func show_mission_select() -> void:
	_change_to(MISSION_SELECT)


## What a destroyed boss left, before the stage select.
func show_chip_award(chip_id: String) -> void:
	preload("res://scenes/menus/chip_award/chip_award.gd").chip_id = chip_id
	_change_to(CHIP_AWARD)


func show_lab() -> void:
	_change_to(LAB)


func go_to(scene_path: String) -> void:
	_change_to(scene_path)


func quit() -> void:
	get_tree().quit()


func _change_to(scene_path: String) -> void:
	get_tree().change_scene_to_file.call_deferred(scene_path)
