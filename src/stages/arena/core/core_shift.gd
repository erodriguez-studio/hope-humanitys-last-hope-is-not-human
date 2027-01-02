class_name CoreShift
extends CanvasLayer
## The room changing once CHORUS is destroyed: a white flash, behind which its hall gives way to the
## central core, where its final form waits. Freeing it puts the hall back. Values in
## gamedata/stages/arena/core/.

## Behind the flash the hall has changed: what follows can begin.
signal changed

const VALUES := "res://gamedata/stages/arena/core/core.csv"

var _stage: Node3D
var _door: Vector2
var _width: float
var _message: Label
var _values := {}
var _chamber: CoreChamber
## Changes at once, with no flash: the debug menu's way in.
var _instant := false


func _init(stage: Node3D, door: Vector2, width: float, message: Label, instant: bool = false) -> void:
	_instant = instant
	# Over the HUD, under the fade that leaves the stage.
	layer = 7
	_stage = stage
	_door = door
	_width = width
	_message = message
	var errors: PackedStringArray = []
	var schema: Array[ColumnSpec] = [ColumnSpec.number("delay"), ColumnSpec.number("flash_time", 0.05)]
	_values = CsvTableLoader.load_values(VALUES, schema, errors)
	for error in errors:
		push_error("Configuration error: " + error)


func _ready() -> void:
	if _instant:
		_change()
		return
	var white := ColorRect.new()
	white.color = Color(Color.WHITE, 0.0)
	white.set_anchors_and_offsets_preset(Control.PRESET_FULL_RECT)
	white.mouse_filter = Control.MOUSE_FILTER_IGNORE
	add_child(white)
	var tween := create_tween()
	tween.tween_interval(_values["delay"])
	tween.tween_property(white, "color:a", 1.0, _values["flash_time"])
	tween.tween_callback(_change)
	tween.tween_property(white, "color:a", 0.0, _values["flash_time"])


func _change() -> void:
	var hall := _stage.get_node_or_null("ArenaHall") as Node3D
	if hall != null:
		hall.visible = false
	_chamber = CoreChamber.new()
	_chamber.position = Vector3(_door.x, _door.y, 0)
	_chamber.width = _width
	_stage.add_child(_chamber)
	_message.text = "THE CORE AWAKENS"
	changed.emit()


func _exit_tree() -> void:
	if is_instance_valid(_chamber):
		_chamber.queue_free()
	var hall := _stage.get_node_or_null("ArenaHall") as Node3D
	if hall != null:
		hall.visible = true
