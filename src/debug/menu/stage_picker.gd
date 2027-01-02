class_name StagePicker
extends GridContainer
## Debug tab that switches scenes: every stage, listed in gamedata/debug/menu/stages.csv, and the
## stage select. Stages not built yet are shown disabled.

signal picked(scene: String)

const ROW := Vector2(277, 36)

## The first one that can be picked.
var first: Button


func _init(entries: Array[Dictionary]) -> void:
	columns = 2
	add_theme_constant_override("h_separation", 6)
	add_theme_constant_override("v_separation", 6)
	for entry in entries:
		var button := Button.new()
		button.text = entry["name"]
		button.custom_minimum_size = ROW
		button.alignment = HORIZONTAL_ALIGNMENT_LEFT
		var scene: String = entry["scene"]
		button.disabled = scene == MissionDefinition.NOT_BUILT
		if button.disabled:
			button.tooltip_text = "Not built yet"
			button.focus_mode = Control.FOCUS_NONE
		else:
			button.pressed.connect(picked.emit.bind(scene))
			if first == null:
				first = button
		add_child(button)


## Adds this tab to a debug menu; picking a scene closes the menu and goes there.
static func add_to(menu: DebugMenu) -> void:
	var picker := StagePicker.new(ConfigService.debug_stages)
	picker.picked.connect(func(scene: String) -> void:
		menu.close()
		SceneRouter.go_to(scene))
	menu.add_tab("Stage", picker, picker.first)
