extends Node
## Autoload. Switches between the top level scenes.

const TITLE := "res://scenes/menus/title/title.tscn"
const MODEL_VIEWER := "res://scenes/menus/model_viewer/model_viewer.tscn"
const STAGE_00 := "res://scenes/stages/stage_00/stage_00.tscn"


func go_to_title() -> void:
	_change_to(TITLE)


func show_models() -> void:
	_change_to(MODEL_VIEWER)


func new_game() -> void:
	_change_to(STAGE_00)


func quit() -> void:
	get_tree().quit()


func _change_to(scene_path: String) -> void:
	get_tree().change_scene_to_file.call_deferred(scene_path)
